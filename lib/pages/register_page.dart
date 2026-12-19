import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:messenger/components/my_button.dart';
import 'package:messenger/components/my_textfield.dart';
import 'package:messenger/pages/home_page.dart';
import 'package:messenger/pages/login_page.dart';
import 'package:messenger/services/auth_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _authService = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool isRegistering = false;

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: TextStyle(
            color: Colors.white, 
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Color(0xFFBD4444),
      )
    );
  }

  Future<void> register() async {
    if (isRegistering) return;
    if (
      _emailController.text.trim().isNotEmpty && 
      _passwordController.text.trim().isNotEmpty && 
      _confirmPasswordController.text.trim().isNotEmpty
    ) {
      if (_passwordController.text == _confirmPasswordController.text) {
        try {
          setState(() {
            isRegistering = true;
          });
          await _authService.signUpWithEmailAndPassword(
            _emailController.text.trim(), 
            _passwordController.text,
          );
          if (!mounted) return;
          Navigator.pushReplacement(
            context, MaterialPageRoute(
              builder: (context) => HomePage()
            )
          );
        } on FirebaseAuthException catch (e) {
          if (!mounted) return;
          if (e.code == "email-already-in-use") {
            _showError("This email is already registered.");
          } else if (e.code == "invalid-email") {
            _showError("Please enter a valid email.");
          } else if (e.code == "weak-password") {
            _showError("Password is too weak.");
          } else {
            _showError("Something went wrong.");
          }
        } finally {
          if (mounted) {
            setState(() {
              isRegistering = false;
            });
          }
        }
      } else {
        _showError("Passwords don't match!");
      }
    } else {
      _showError("Please fill in all fields.");
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.chat, color: Theme.of(context).colorScheme.primary, size: 70),
              const SizedBox(height: 25),
              Text(
                "Welcome, let's create an account for you!", 
                style: TextStyle(color: Theme.of(context).colorScheme.primary)
              ),
              const SizedBox(height: 25),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: MyTextfield(
                  controller: _emailController, 
                  hintText: "Email",
                  obscureText: false,
                ),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: MyTextfield(
                  controller: _passwordController, 
                  hintText: "Password", 
                  obscureText: !_isPasswordVisible,
                  suffixIcon: Padding(
                    padding: const EdgeInsets.only(right: 3),
                    child: IconButton(
                      onPressed: () {
                        setState(() {
                          _isPasswordVisible = !_isPasswordVisible;
                        });
                      }, 
                      icon: Icon(
                        _isPasswordVisible 
                          ? Icons.visibility_off
                          : Icons.visibility,
                      )
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: MyTextfield(
                  controller: _confirmPasswordController, 
                  hintText: "Confirm password", 
                  obscureText: !_isPasswordVisible
                ),
              ),
              const SizedBox(height: 15),
              isRegistering ? CircularProgressIndicator() : MyButton(onPressed: register, text: "Register"),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Already have an account?"),
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(
                      context, MaterialPageRoute(
                        builder: (context) => LoginPage()
                      )
                    ), 
                    child: Text(
                      "Login now!", 
                      style: TextStyle(color: Theme.of(context).colorScheme.primary)
                    )
                  )
                ],
              ),
              const SizedBox(height: 25),
            ],
          ),
        )
      ),
    );
  }
}