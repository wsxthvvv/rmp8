import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _passwordAgain = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordAgain.dispose();
    super.dispose();
  }

  String _authMessage(Object e) {
    if (e is FirebaseAuthException) {
      switch (e.code) {
        case 'invalid-email':
          return 'Некорректный email';
        case 'user-disabled':
          return 'Учётная запись отключена';
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'Неверный email или пароль';
        case 'email-already-in-use':
          return 'Этот email уже зарегистрирован';
        case 'weak-password':
          return 'Пароль слишком простой';
        case 'operation-not-allowed':
          return 'Включите Email/Password в Firebase Console → Authentication';
        case 'api-key-not-valid.-please-pass-a-valid-api-key.':
        case 'invalid-api-key':
          return 'Неверный API key: выполните flutterfire configure (в т.ч. для Web)';
        default:
          final msg = e.message?.trim();
          if (msg != null && msg.isNotEmpty && msg.toLowerCase() != 'error') {
            return '${e.code}: $msg';
          }
          return '${e.code} (проверьте firebase_options для Web и домен localhost в Authentication)';
      }
    }
    return e.toString();
  }

  Future<void> _submit() async {
    setState(() {
      _error = null;
      _busy = true;
    });
    final email = _email.text.trim();
    final pass = _password.text;
    if (email.isEmpty || pass.length < 6) {
      setState(() {
        _busy = false;
        _error = 'Введите email и пароль не короче 6 символов';
      });
      return;
    }
    if (_register && pass != _passwordAgain.text) {
      setState(() {
        _busy = false;
        _error = 'Пароли не совпадают';
      });
      return;
    }
    try {
      final auth = FirebaseAuth.instance;
      if (_register) {
        await auth.createUserWithEmailAndPassword(email: email, password: pass);
      } else {
        await auth.signInWithEmailAndPassword(email: email, password: pass);
      }
    } catch (e) {
      setState(() => _error = _authMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Кондитерская',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _register ? 'Регистрация' : 'Вход',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autocorrect: false,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Пароль',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (_register) ...[
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordAgain,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Повтор пароля',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_register ? 'Зарегистрироваться' : 'Войти'),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _busy
                        ? null
                        : () {
                            setState(() {
                              _register = !_register;
                              _error = null;
                            });
                          },
                    child: Text(
                      _register
                          ? 'Уже есть аккаунт? Войти'
                          : 'Нет аккаунта? Регистрация',
                    ),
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
