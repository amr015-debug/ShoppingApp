import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController userInputController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final FocusNode _userFocus = FocusNode();
  final FocusNode _passFocus = FocusNode();
  bool isLoading = false;
  bool _obscure = true;

  Future<void> login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final accounts = prefs.getStringList("accounts") ?? [];

      final userOrEmail = userInputController.text.trim();
      final pass = passwordController.text;

      bool found = false;
      String? matchedUser;

      final String needleLower = userOrEmail.toLowerCase();

      for (final acc in accounts) {
        try {
          final Map<String, dynamic> user = jsonDecode(acc);
          final String u = (user["username"] ?? "").toString();
          final String e = (user["email"] ?? "").toString();
          final String p = (user["password"] ?? "").toString();

          final bool userMatch =
              u.toLowerCase() == needleLower || e.toLowerCase() == needleLower;
          if (userMatch && p == pass) {
            matchedUser = acc;
            found = true;
            break;
          }
        } catch (_) {
          // Skip malformed account entry
          continue;
        }
      }

      if (found && matchedUser != null) {
        await prefs.setString("currentUser", matchedUser);
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("❌ Username/Email or Password is incorrect")),
        );
        passwordController.clear();
        _passFocus.requestFocus();
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("An unexpected error occurred. Please try again.")),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    userInputController.dispose();
    passwordController.dispose();
    _userFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: userInputController,
                  focusNode: _userFocus,
                  decoration: const InputDecoration(
                    labelText: "Username or Email",
                  ),
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return "Please enter your username or email";
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _passFocus.requestFocus(),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: passwordController,
                  focusNode: _passFocus,
                  decoration: InputDecoration(
                    labelText: "Password",
                    suffixIcon: IconButton(
                      icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => login(),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return "Please enter your password";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                isLoading
                    ? const CircularProgressIndicator()
                    : SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: login,
                          child: const Text("Login"),
                        ),
                      ),
                TextButton(
                  onPressed: () => Navigator.pushReplacementNamed(context, '/register'),
                  child: const Text("Don’t have an account? Register"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}