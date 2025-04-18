import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'language_provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<UserCredential?> signIn(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      return null;
    }
  }

  Future<UserCredential?> register(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final AuthService _auth = AuthService();
  bool isLogin = true;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void _handleAuth() async {
    UserCredential? result;
    if (isLogin) {
      result = await _auth.signIn(
        _emailController.text,
        _passwordController.text,
      );
    } else {
      result = await _auth.register(
        _emailController.text,
        _passwordController.text,
      );
    }

    if (result != null && mounted) {
      Navigator.pushReplacementNamed(context, '/bmi');
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)?.authError ?? 'Authentication error',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green,
        title: Text(
          isLogin ? (l10n?.login ?? 'Login') : (l10n?.register ?? 'Register'),
        ),
        actions: [
          // Language toggle button
          IconButton(
            icon: const Icon(Icons.language),
            tooltip: l10n?.switchLanguage ?? "Switch Language",
            onPressed: () {
              final languageProvider = Provider.of<LanguageProvider>(
                context,
                listen: false,
              );
              languageProvider.toggleLanguage();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: l10n?.email ?? 'Email',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: l10n?.password ?? 'Password',
                border: const OutlineInputBorder(),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _handleAuth,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: Text(
                isLogin
                    ? (l10n?.loginButton ?? 'Login')
                    : (l10n?.registerButton ?? 'Register'),
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  isLogin = !isLogin;
                });
              },
              child: Text(
                isLogin
                    ? (l10n?.createAccount ?? 'Create an account')
                    : (l10n?.alreadyHaveAccount ?? 'Already have an account?'),
                style: const TextStyle(color: Colors.green),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
