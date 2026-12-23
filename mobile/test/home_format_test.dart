import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:our_money/features/auth/data/user.dart';
import 'package:our_money/features/home/presentation/home_format.dart';

User _user(String? role) => User(
  id: 'u-1',
  username: 'ana',
  email: '',
  firstName: '',
  lastName: '',
  role: role,
);

void main() {
  setUpAll(() => initializeDateFormatting('ro'));

  test('data e în română: ziua săptămânii, ziua și luna', () {
    expect(formatHomeDate(DateTime(2026, 12, 23)), 'miercuri, 23 decembrie');
    expect(formatHomeDate(DateTime(2027, 3, 1)), 'luni, 1 martie');
  });

  test('textul introductiv diferă între admin și user', () {
    expect(homeIntro(_user('admin')), startsWith('Ține evidența'));
    expect(
      homeIntro(_user('user')),
      'Ce ai cheltuit sau încasat azi? Adaugă în câteva secunde.',
    );
  });
}
