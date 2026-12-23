import 'package:flutter_test/flutter_test.dart';
import 'package:our_money/features/auth/data/user.dart';

Map<String, dynamic> userJson({
  String? role,
  Map<String, dynamic>? household,
  String firstName = '',
}) => {
  'id': 'u-1',
  'username': 'ana',
  'email': 'ana@example.com',
  'first_name': firstName,
  'last_name': '',
  'role': role,
  'household': household,
};

void main() {
  test('cont nou: fără rol și fără gospodărie', () {
    final user = User.fromJson(userJson());

    expect(user.role, isNull);
    expect(user.household, isNull);
    expect(user.hasRole, isFalse);
    expect(user.isAdmin, isFalse);
  });

  test('adminul primește și codul de invitație', () {
    final user = User.fromJson(
      userJson(
        role: 'admin',
        household: {'id': 'h-1', 'name': 'Acasă', 'invite_code': 'ABC123'},
      ),
    );

    expect(user.hasRole, isTrue);
    expect(user.isAdmin, isTrue);
    expect(user.household!.name, 'Acasă');
    expect(user.household!.inviteCode, 'ABC123');
  });

  test('userul simplu nu primește codul de invitație', () {
    final user = User.fromJson(
      userJson(role: 'user', household: {'id': 'h-1', 'name': 'Acasă'}),
    );

    expect(user.hasRole, isTrue);
    expect(user.isAdmin, isFalse);
    expect(user.household!.inviteCode, isNull);
  });

  test('displayName: prenumele dacă există, altfel username-ul', () {
    expect(User.fromJson(userJson()).displayName, 'ana');
    expect(User.fromJson(userJson(firstName: 'Ana')).displayName, 'Ana');
  });
}
