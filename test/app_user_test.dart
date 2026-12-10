import 'package:flutter_test/flutter_test.dart';
import 'package:hiring_screener/core/models/app_user.dart';

void main() {
  test('fromMap reads every field', () {
    final user = AppUser.fromMap('uid123', {
      'name': 'Acme Corp',
      'email': 'hr@acme.com',
      'accountType': 'company',
    });

    expect(user.id, 'uid123');
    expect(user.name, 'Acme Corp');
    expect(user.email, 'hr@acme.com');
    expect(user.accountType, AccountType.company);
  });

  test('toMap leaves out the id and uses the enum name', () {
    const user = AppUser(
      id: 'uid123',
      name: 'Asha',
      email: 'asha@mail.com',
      accountType: AccountType.candidate,
    );

    expect(user.toMap(), {
      'name': 'Asha',
      'email': 'asha@mail.com',
      'accountType': 'candidate',
    });
  });

  test('an unknown accountType throws', () {
    expect(
      () => AppUser.fromMap('x', {
        'name': 'A',
        'email': 'a@b.com',
        'accountType': 'admin',
      }),
      throwsArgumentError,
    );
  });
}
