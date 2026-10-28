import 'package:flutter/material.dart';
import '../models/procurement_record.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onLogin});
  final ValueChanged<AppUser> onLogin;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final username = TextEditingController();
  final password = TextEditingController();
  String? error;

  @override
  void dispose() {
    username.dispose();
    password.dispose();
    super.dispose();
  }

  void _signIn() {
    if (username.text.trim() == 'ENRO' && password.text == '00') {
      widget.onLogin(const AppUser(username: 'ENRO'));
      return;
    }
    setState(() => error = 'Use username ENRO and password 00.');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Card(
              margin: const EdgeInsets.all(24),
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  const Icon(Icons.account_balance_outlined, size: 48, color: Color(0xff006b68)),
                  const SizedBox(height: 16),
                  Text('ENRO-PRISM', style: Theme.of(context).textTheme.headlineMedium, textAlign: TextAlign.center),
                  const SizedBox(height: 6),
                  const Text('PPMP and Purchase Request Monitoring', textAlign: TextAlign.center),
                  const SizedBox(height: 28),
                  TextField(controller: username, decoration: const InputDecoration(labelText: 'Username'), textInputAction: TextInputAction.next),
                  const SizedBox(height: 16),
                  TextField(controller: password, decoration: const InputDecoration(labelText: 'Password'), obscureText: true, onSubmitted: (_) => _signIn()),
                  if (error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: _signIn, child: const Padding(padding: EdgeInsets.all(12), child: Text('Sign in'))),
                  const SizedBox(height: 10),
                  const Text('Authorized ENRO access only.', style: TextStyle(fontSize: 12), textAlign: TextAlign.center),
                ]),
              ),
            ),
          ),
        ),
      );
}
