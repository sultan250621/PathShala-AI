import 'package:flutter/material.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _name = TextEditingController();
  bool _isSignUp = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() { _busy = true; _error = null; });
    final err = _isSignUp
        ? await AuthService.instance.signUp(
            name: _name.text, email: _email.text, password: _password.text)
        : await AuthService.instance.signIn(
            email: _email.text, password: _password.text);
    if (!mounted) return;
    setState(() { _busy = false; _error = err; });
  }

  Future<void> _forgot() async {
    if (_email.text.trim().isEmpty) {
      setState(() => _error = 'Pratham e email likho');
      return;
    }
    final err = await AuthService.instance.resetPassword(_email.text);
    if (!mounted) return;
    setState(() => _error = err ?? 'Password reset email pathano hoyeche');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isSignUp ? 'Account khulo' : 'Login')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ListView(
          children: [
            if (_isSignUp) ...[
              TextField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Nam', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: Text(_busy ? '...' : (_isSignUp ? 'Account toiri koro' : 'Login')),
            ),
            TextButton(
              onPressed: () => setState(() { _isSignUp = !_isSignUp; _error = null; }),
              child: Text(_isSignUp ? 'Age account ache? Login koro' : 'Notun account khulbo'),
            ),
            if (!_isSignUp)
              TextButton(onPressed: _forgot, child: const Text('Password bhule gecho?')),
          ],
        ),
      ),
    );
  }
}