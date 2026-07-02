import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:todo_app/services/auth_service.dart';

void main() {
  final auth = AuthService.instance;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> signUpTestUser({String email = 'user@example.com', String password = 'password123'}) {
    return auth.signUp(
      email: email,
      password: password,
      confirmPassword: password,
      securityQuestion: "What city were you born in?",
      securityAnswer: 'Springfield',
    );
  }

  test('sign up then log in succeeds', () async {
    await signUpTestUser();
    await auth.logOut();
    await auth.logIn(email: 'user@example.com', password: 'password123');
    expect(await auth.getCurrentUserEmail(), 'user@example.com');
  });

  test('log in with wrong password is rejected', () async {
    await signUpTestUser();
    await auth.logOut();
    expect(
      () => auth.logIn(email: 'user@example.com', password: 'wrongpassword'),
      throwsA(isA<AuthException>()),
    );
  });

  test('sign up with duplicate email is rejected', () async {
    await signUpTestUser();
    expect(() => signUpTestUser(), throwsA(isA<AuthException>()));
  });

  test('forgot password happy path resets password', () async {
    await signUpTestUser();
    final question = await auth.getSecurityQuestion('user@example.com');
    expect(question, "What city were you born in?");

    final correct = await auth.verifySecurityAnswer(email: 'user@example.com', answer: 'Springfield');
    expect(correct, isTrue);

    await auth.resetPassword(email: 'user@example.com', newPassword: 'newpassword456');
    await auth.logOut();
    await auth.logIn(email: 'user@example.com', password: 'newpassword456');
    expect(await auth.getCurrentUserEmail(), 'user@example.com');
  });

  test('wrong security answer is rejected', () async {
    await signUpTestUser();
    final correct = await auth.verifySecurityAnswer(email: 'user@example.com', answer: 'WrongAnswer');
    expect(correct, isFalse);
  });
}
