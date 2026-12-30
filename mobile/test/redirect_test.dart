import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/features/auth/data/user.dart';
import 'package:our_money/router.dart';

const _withRole = User(
  id: 'u-1',
  username: 'ana',
  email: '',
  firstName: '',
  lastName: '',
  role: 'user',
  household: Household(id: 'h-1', name: 'Acasă'),
);

const _withoutRole = User(
  id: 'u-2',
  username: 'test',
  email: '',
  firstName: '',
  lastName: '',
);

void main() {
  group('sesiunea se verifică sau a eșuat → /splash', () {
    test('se încarcă', () {
      expect(
        resolveRedirect(const AsyncLoading(), Routes.login),
        Routes.splash,
      );
      expect(resolveRedirect(const AsyncLoading(), Routes.splash), isNull);
    });

    test('server indisponibil (eroare) → splash cu „Reîncearcă”', () {
      final auth = AsyncError<User?>(Exception('rețea'), StackTrace.empty);
      expect(resolveRedirect(auth, Routes.home), Routes.splash);
    });
  });

  group('fără token (sau token respins și șters) → /login', () {
    test('de pe splash și de pe Acasă', () {
      expect(
        resolveRedirect(const AsyncData(null), Routes.splash),
        Routes.login,
      );
      expect(resolveRedirect(const AsyncData(null), Routes.home), Routes.login);
    });

    test('deja pe login → rămâne', () {
      expect(resolveRedirect(const AsyncData(null), Routes.login), isNull);
    });
  });

  group('user fără rol → /finish-on-web', () {
    test('de oriunde', () {
      for (final location in [Routes.splash, Routes.login, Routes.home]) {
        expect(
          resolveRedirect(const AsyncData(_withoutRole), location),
          Routes.finishOnWeb,
        );
      }
    });

    test('deja acolo → rămâne', () {
      expect(
        resolveRedirect(const AsyncData(_withoutRole), Routes.finishOnWeb),
        isNull,
      );
    });
  });

  group('user cu rol → /home', () {
    test('de pe ecranele de intrare', () {
      for (final location in [
        Routes.splash,
        Routes.login,
        Routes.finishOnWeb,
      ]) {
        expect(
          resolveRedirect(const AsyncData(_withRole), location),
          Routes.home,
        );
      }
    });

    test('pe Cheltuieli, Venituri și formulare → rămâne', () {
      for (final location in [
        Routes.expenses,
        Routes.expenseNew,
        Routes.expenseEdit,
        Routes.incomes,
        Routes.incomeNew,
        Routes.incomeEdit,
        Routes.debts,
        Routes.more,
        Routes.changePassword,
      ]) {
        expect(resolveRedirect(const AsyncData(_withRole), location), isNull);
      }
    });

    test('nelogat pe un formular → login', () {
      expect(
        resolveRedirect(const AsyncData(null), Routes.expenseNew),
        Routes.login,
      );
    });

    test('deja pe Acasă → rămâne', () {
      expect(resolveRedirect(const AsyncData(_withRole), Routes.home), isNull);
    });
  });

  group('economiile sunt doar pentru admin', () {
    const admin = User(
      id: 'u-3',
      username: 'ana',
      email: '',
      firstName: '',
      lastName: '',
      role: 'admin',
    );

    test('adminul rămâne pe rutele economiilor', () {
      for (final location in [
        Routes.savings,
        Routes.savingsEntryNew,
        Routes.savingsEntryEdit,
      ]) {
        expect(savingsRedirect(admin, location), isNull);
      }
    });

    test('userul simplu e trimis la Venituri', () {
      expect(savingsRedirect(_withRole, Routes.savings), Routes.incomes);
      expect(savingsRedirect(null, Routes.savingsEntryNew), Routes.incomes);
    });

    test('celelalte rute nu sunt atinse', () {
      expect(savingsRedirect(_withRole, Routes.incomes), isNull);
    });
  });
}
