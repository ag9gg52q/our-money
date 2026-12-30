import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logging/logging.dart';
import 'package:material_ui/material_ui.dart';

import 'features/account/presentation/change_password_screen.dart';
import 'features/account/presentation/more_screen.dart';
import 'features/auth/application/auth_controller.dart';
import 'features/auth/data/user.dart';
import 'features/auth/presentation/finish_on_web_screen.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/splash_screen.dart';
import 'features/debts/presentation/open_debts_screen.dart';
import 'features/expenses/data/expense.dart';
import 'features/expenses/presentation/expense_form_screen.dart';
import 'features/expenses/presentation/expenses_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/incomes/data/income.dart';
import 'features/incomes/presentation/income_form_screen.dart';
import 'features/incomes/presentation/incomes_screen.dart';
import 'features/savings/data/savings_entry.dart';
import 'features/savings/presentation/savings_entry_form_screen.dart';
import 'features/savings/presentation/savings_screen.dart';
import 'features/shell/app_shell.dart';
import 'routes.dart';

export 'routes.dart';

final _log = Logger('Router');

const _entryRoutes = {Routes.splash, Routes.login, Routes.finishOnWeb};

String? resolveRedirect(AsyncValue<User?> auth, String location) {
  final String target;
  if (auth.isLoading || auth.hasError) {
    target = Routes.splash;
  } else if (auth.value == null) {
    target = Routes.login;
  } else if (!auth.value!.hasRole) {
    target = Routes.finishOnWeb;
  } else if (_entryRoutes.contains(location)) {
    target = Routes.home;
  } else {
    target = location;
  }
  return target == location ? null : target;
}

const _savingsRoutes = {
  Routes.savings,
  Routes.savingsEntryNew,
  Routes.savingsEntryEdit,
};

/// Economiile sunt doar pentru admin (serverul răspunde 403 altfel): un alt user care ajunge
/// totuși pe o rută a lor e trimis înapoi la Venituri. `null` = rămâne.
String? savingsRedirect(User? user, String location) {
  if (!_savingsRoutes.contains(location)) return null;
  return (user?.isAdmin ?? false) ? null : Routes.incomes;
}

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ValueNotifier<AsyncValue<User?>>(const AsyncLoading());
  ref.listen(
    authControllerProvider,
    (previous, next) => authState.value = next,
    fireImmediately: true,
  );
  ref.onDispose(authState.dispose);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: authState,
    redirect: (context, state) {
      final location = state.matchedLocation;
      final target = resolveRedirect(authState.value, location);
      if (target != null) {
        _log.fine('$location → $target (${_describe(authState.value)})');
      }
      return target;
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: Routes.finishOnWeb,
        builder: (context, state) => const FinishOnWebScreen(),
      ),
      // Fiecare ramură e un tab cu propriul istoric; `indexedStack` păstrează tab-urile
      // construite, deci lista de cheltuieli nu se pierde când treci pe Acasă și înapoi.
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.expenses,
                builder: (context, state) => const ExpensesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.incomes,
                builder: (context, state) => const IncomesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.more,
                builder: (context, state) => const MoreScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.changePassword,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      GoRoute(
        path: Routes.expenseNew,
        builder: (context, state) => const ExpenseFormScreen(),
      ),
      GoRoute(
        path: Routes.expenseEdit,
        // Fără cheltuială (ex. după hot restart, `extra` se pierde) → înapoi la listă.
        redirect: (context, state) {
          if (state.extra is Expense) return null;
          _log.fine(
            '${Routes.expenseEdit} fără cheltuială → ${Routes.expenses}',
          );
          return Routes.expenses;
        },
        builder: (context, state) =>
            ExpenseFormScreen(expense: state.extra! as Expense),
      ),
      GoRoute(
        path: Routes.debts,
        builder: (context, state) => const OpenDebtsScreen(),
      ),
      GoRoute(
        path: Routes.savings,
        redirect: (context, state) => _guardSavings(authState, state),
        builder: (context, state) => const SavingsScreen(),
      ),
      GoRoute(
        path: Routes.savingsEntryNew,
        redirect: (context, state) => _guardSavings(authState, state),
        builder: (context, state) => const SavingsEntryFormScreen(),
      ),
      GoRoute(
        path: Routes.savingsEntryEdit,
        redirect: (context, state) {
          final guard = _guardSavings(authState, state);
          if (guard != null) return guard;
          if (state.extra is SavingsEntry) return null;
          _log.fine(
            '${Routes.savingsEntryEdit} fără operațiune → ${Routes.savings}',
          );
          return Routes.savings;
        },
        builder: (context, state) =>
            SavingsEntryFormScreen(entry: state.extra! as SavingsEntry),
      ),
      GoRoute(
        path: Routes.incomeNew,
        builder: (context, state) => const IncomeFormScreen(),
      ),
      GoRoute(
        path: Routes.incomeEdit,
        redirect: (context, state) {
          if (state.extra is Income) return null;
          _log.fine('${Routes.incomeEdit} fără venit → ${Routes.incomes}');
          return Routes.incomes;
        },
        builder: (context, state) =>
            IncomeFormScreen(income: state.extra! as Income),
      ),
    ],
  );
});

String? _guardSavings(
  ValueNotifier<AsyncValue<User?>> authState,
  GoRouterState state,
) {
  final target = savingsRedirect(authState.value.value, state.matchedLocation);
  if (target != null) {
    _log.fine(
      '${state.matchedLocation} → $target (economiile sunt doar pentru admin)',
    );
  }
  return target;
}

String _describe(AsyncValue<User?> auth) {
  if (auth.isLoading) return 'se verifică sesiunea';
  if (auth.hasError) return 'eroare la verificare';
  final user = auth.value;
  if (user == null) return 'nelogat';
  return user.hasRole
      ? 'user ${user.id}, rol ${user.role}'
      : 'user ${user.id}, fără rol';
}
