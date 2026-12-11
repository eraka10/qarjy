import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/settings_service.dart';
import '../utils/validators.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = AuthService();
  final _settings = SettingsService();

  bool _obscure = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadLastEmail();
  }

  /// Соңғы кірген email-ді жергілікті жадтан қалпына келтіру
  Future<void> _loadLastEmail() async {
    final email = await _settings.loadLastEmail();
    if (!mounted || email == null) return;
    setState(() => _emailController.text = email);
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _auth.signIn(_emailController.text, _passwordController.text);
      await _settings.saveLastEmail(_emailController.text);
      // Кіру сәтті болса, AuthGate өзі басты экранды ашады
    } on FirebaseAuthException catch (e) {
      _showMessage(AuthService.messageFor(e));
    } catch (e) {
      _showMessage('Кіру мүмкін болмады: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    final error = Validators.email(_emailController.text);
    if (error != null) {
      _showMessage('Құпиясөзді қалпына келтіру үшін email енгізіңіз');
      return;
    }
    try {
      await _auth.resetPassword(_emailController.text);
      _showMessage('Құпиясөзді қалпына келтіру хаты жіберілді');
    } on FirebaseAuthException catch (e) {
      _showMessage(AuthService.messageFor(e));
    } catch (e) {
      _showMessage('Хат жіберу мүмкін болмады: $e');
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.account_balance_wallet,
                      size: 72, color: colors.primary),
                  const SizedBox(height: 12),
                  Text('Qarjy',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const Text('Жеке қаржыңызды басқарыңыз',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: Validators.email,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscure,
                    decoration: InputDecoration(
                      labelText: 'Құпиясөз',
                      prefixIcon: const Icon(Icons.lock_outline),
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        tooltip: _obscure ? 'Көрсету' : 'Жасыру',
                        icon: Icon(_obscure
                            ? Icons.visibility
                            : Icons.visibility_off),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                    validator: Validators.password,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _loading ? null : _resetPassword,
                      child: const Text('Құпиясөзді ұмыттыңыз ба?'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: _loading ? null : _login,
                    child: _loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Кіру'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _loading
                        ? null
                        : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const RegisterScreen()),
                            ),
                    child: const Text('Тіркелу'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
