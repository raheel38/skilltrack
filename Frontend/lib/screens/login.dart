import 'package:flutter/material.dart';
import 'package:skilltrack/services/auth_service.dart';
import 'package:skilltrack/screens/register.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final authService = AuthService();
  bool _isTapped = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  void login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    try {
      await authService.signInWithEmailPassword(email, password);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SkillTrack'),
      ),
      body: Center(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 50),
          children: [
            // Added PNG image at the top
            Center(
                child: Image.asset(
              'lib/assets/images/icon.png',
              height: 220,
            )),
            const SizedBox(height: 25),

            // email text field
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),

            // password text field
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(labelText: 'Password'),
              obscureText: true,
            ),
            const SizedBox(height: 40),

            // login button
            ElevatedButton(
              onPressed: login,
              child: const Text('Login'),
            ),
            const SizedBox(height: 12),

            // Register link
            // Add this at the top of your State class

            GestureDetector(
              onTapDown: (_) {
                setState(() {
                  _isTapped = true; // When pressed, turn red
                });
              },
              onTapUp: (_) {
                setState(() {
                  _isTapped = false; // Back to default after release
                });
              },
              onTapCancel: () {
                setState(() {
                  _isTapped = false; // Reset if tap is canceled
                });
              },
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const RegisterScreen(),
                  ),
                );
              },
              child: Center(
                child: Text(
                  "Don't have an account? Sign up",
                  style: TextStyle(
                    color: _isTapped
                        ? Colors.red
                        : Colors.black, // Changes color on press
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
