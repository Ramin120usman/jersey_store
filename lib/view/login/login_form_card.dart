import 'package:flutter/material.dart';
import 'package:halamadrid/view/login/login_text_field.dart';
import 'package:halamadrid/view/forggot_screen.dart';
import 'package:halamadrid/view/signup/signup_screen.dart';

class LoginFormCard extends StatelessWidget {
  final TextEditingController emailController;
  final TextEditingController passController;
  final String emailError;
  final String passError;
  final bool obscure;
  final bool rememberMe;
  final bool isLoading;
  final VoidCallback onLogin;
  final VoidCallback onToggleObscure;
  final ValueChanged<bool?> onRememberMeChanged;

  const LoginFormCard({
    super.key,
    required this.emailController,
    required this.passController,
    required this.emailError,
    required this.passError,
    required this.obscure,
    required this.rememberMe,
    required this.isLoading,
    required this.onLogin,
    required this.onToggleObscure,
    required this.onRememberMeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 30,
            spreadRadius: 2,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        children: [
          LoginTextField(
            controller: emailController,
            labelText: "Email",
            prefixIcon: Icons.email_outlined,
            errorText: emailError,
            keyboardType: TextInputType.emailAddress,
          ),

          const SizedBox(height: 16),

          LoginTextField(
            controller: passController,
            labelText: "Password",
            prefixIcon: Icons.lock_outlined,
            errorText: passError,
            obscureText: obscure,
            suffixIcon: IconButton(
              icon: Icon(obscure ? Icons.visibility : Icons.visibility_off, color: Colors.white70),
              onPressed: onToggleObscure,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Checkbox(
                    value: rememberMe,
                    onChanged: onRememberMeChanged,
                    checkColor: Colors.black,
                    activeColor: Colors.amber,
                  ),
                  const Text("Remember me", style: TextStyle(color: Colors.white)),
                ],
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()));
                },
                child: const Text("Forgot password?", style: TextStyle(color: Colors.white70)),
              ),
            ],
          ),

          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: isLoading ? null : onLogin,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: isLoading
                ? const CircularProgressIndicator(color: Colors.black)
                : const Text("SIGN IN", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
          ),

          const SizedBox(height: 16),

          TextButton(
            onPressed: () {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const SignUpScreen()));
            },
            child: const Text(
              "Don't have an account? Sign Up",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}