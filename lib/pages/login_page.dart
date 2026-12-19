import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:messenger/components/my_button.dart';
import 'package:messenger/components/my_textfield.dart';
import 'package:messenger/pages/home_page.dart';
import 'package:messenger/pages/register_page.dart';
import 'package:messenger/services/auth_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _authService = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _resetPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool isLoggingIn = false;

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

  Future<void> login() async {
    if (isLoggingIn) return;
    if (_emailController.text.trim().isNotEmpty && _passwordController.text.trim().isNotEmpty) {
      try {
        setState(() {
          isLoggingIn = true;
        });
        await _authService.signInWithEmailAndPassword(
          _emailController.text.trim(), 
          _passwordController.text, 
        );
        if(!mounted) return;
        Navigator.pushReplacement(
          context, MaterialPageRoute(
            builder: (context) => HomePage()
          )
        );
      } on FirebaseAuthException catch (e) {
        if (e.code == "invalid-credential") {
          _showError("Wrong password or email");
        } else if (e.code == "invalid-email") {
          _showError("Please enter a valid email.");
        } else {
          _showError("Something went wrong.");
        }
      } finally {
        if (mounted) {
          setState(() {
            isLoggingIn = false;
          });
        }
      }
    } else {
      _showError("Please fill in all fields.");
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _resetPasswordController.dispose();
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
                "Welcome back, you've been missed!", 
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
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => showDialog(
                      context: context, 
                      builder: (context) => _forgotPasswordDialog(),
                    ), 
                    child: Text(
                      "Forgot password?",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      )
                    ),
                  ),
                  SizedBox(width: 35)
                ],
              ),
              isLoggingIn 
                ? CircularProgressIndicator() 
                : MyButton(onPressed: login, text: "Login"),
              const SizedBox(height: 15),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Don't have an account?"),
                  TextButton(
                    onPressed: () => Navigator.pushReplacement(
                      context, MaterialPageRoute(
                        builder: (context) => RegisterPage()
                      )
                    ), 
                    child: Text(
                      "Register now!", 
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      )
                    )
                  )
                ],
              ),
              const SizedBox(height: 25)
            ],
          ),
        )
      ),
    );
  }

  Widget _forgotPasswordDialog() {
    return AlertDialog(
      title: Text("Forgot Password?"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("Enter your email address and we'll send you a password reset link."),
          SizedBox(height: 25),
          MyTextfield(
            controller: _resetPasswordController, 
            obscureText: false, 
            hintText: "Email",
          )
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context), 
          child: Text(
            "Cancel",
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary
            ),
          ),
        ),
        TextButton(
          onPressed: () async {
            if (_resetPasswordController.text.trim().isEmpty) return;
            Navigator.pop(context);
            await _authService.resetPassword(
              _resetPasswordController.text.trim()
            );
            _resetPasswordController.clear();
          }, 
          child: Text(
            "Send",
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary
            ),
          ),
        ),
      ],
    );
  }
}