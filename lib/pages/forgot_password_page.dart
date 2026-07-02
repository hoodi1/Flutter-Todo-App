import 'package:flutter/material.dart';
import 'package:todo_app/pages/login_page.dart';
import 'package:todo_app/services/auth_service.dart';
import 'package:todo_app/widgets/app_text_field.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  int _step = 0;
  bool _submitting = false;
  String? _securityQuestion;

  final _emailController = TextEditingController();
  final _answerController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _answerController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submitEmail() async {
    final email = _emailController.text;
    if (email.trim().isEmpty) {
      _showError('Email is required');
      return;
    }
    setState(() => _submitting = true);
    final question = await AuthService.instance.getSecurityQuestion(email);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (question == null) {
      _showError('No account found for that email.');
      return;
    }
    setState(() {
      _securityQuestion = question;
      _step = 1;
    });
  }

  Future<void> _submitAnswer() async {
    if (_answerController.text.trim().isEmpty) {
      _showError('Answer is required');
      return;
    }
    setState(() => _submitting = true);
    final correct = await AuthService.instance.verifySecurityAnswer(
      email: _emailController.text,
      answer: _answerController.text,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (!correct) {
      _showError('Incorrect answer.');
      return;
    }
    setState(() => _step = 2);
  }

  Future<void> _submitNewPassword() async {
    if (_newPasswordController.text.length < 6) {
      _showError('Password must be at least 6 characters.');
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      _showError('Passwords do not match.');
      return;
    }
    setState(() => _submitting = true);
    try {
      await AuthService.instance.resetPassword(
        email: _emailController.text,
        newPassword: _newPasswordController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password reset. Please log in.')),
      );
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      _showError(e.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _buildStep() {
    switch (_step) {
      case 0:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _emailController,
              hintText: 'Email',
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitting ? null : _submitEmail,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.deepPurple,
              ),
              child: const Text('Next'),
            ),
          ],
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _securityQuestion ?? '',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            const SizedBox(height: 16),
            AppTextField(controller: _answerController, hintText: 'Your answer'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitting ? null : _submitAnswer,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.deepPurple,
              ),
              child: const Text('Verify'),
            ),
          ],
        );
      default:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppTextField(
              controller: _newPasswordController,
              hintText: 'New password',
              obscureText: true,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: _confirmPasswordController,
              hintText: 'Confirm new password',
              obscureText: true,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitting ? null : _submitNewPassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.deepPurple,
              ),
              child: const Text('Reset Password'),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.deepPurple.shade300,
      appBar: AppBar(
        title: const Text('Forgot Password'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: _buildStep(),
      ),
    );
  }
}
