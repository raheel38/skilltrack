import 'package:flutter/material.dart';
import 'package:skilltrack/services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final authService = AuthService();

  // Text controllers
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Sign up button pressed
  Future<void> signup() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    // Check if passwords match
    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match'),
        ),
      );
      return;
    }

    // Attempt to sign up
    try {
      await authService.signUpWithEmailPassword(email, password);
      Navigator.pop(context); // Go back after successful sign-up
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign up failed: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign up Screen'),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 50),
        children: [
          Center(
              child: Image.asset(
            'lib/assets/images/icon.png',
            height: 220,
          )),
          const SizedBox(height: 25),
          // Email text field
          TextField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: 'Email'),
          ),
          // Password text field
          TextField(
            controller: _passwordController,
            obscureText: true, // Hide password
            decoration: const InputDecoration(labelText: 'Password'),
          ),
          // Confirm Password text field
          TextField(
            controller: _confirmPasswordController,
            obscureText: true, // Hide confirm password
            decoration: const InputDecoration(labelText: 'Confirm Password'),
          ),
          const SizedBox(height: 40),
          // Sign Up button
          ElevatedButton(
            onPressed: signup,
            child: const Text('Sign Up'),
          ),
        ],
      ),
    );
  }
}
