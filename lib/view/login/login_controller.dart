import 'package:flutter/material.dart';
import 'package:halamadrid/view/user_data.dart';

class LoginController {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  bool obscure = true;
  bool rememberMe = false;
  bool isLoading = false;
  String emailError = "";
  String passError = "";

  bool validate() {
    emailError = "";
    passError = "";

    String email = emailController.text.trim();
    String pass = passController.text;

    bool valid = true;

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (email.isEmpty) {
      emailError = "Email required";
      valid = false;
    } else if (!emailRegex.hasMatch(email)) {
      emailError = "Enter valid email (example@mail.com)";
      valid = false;
    }

    if (pass.isEmpty) {
      passError = "Password required";
      valid = false;
    } else if (pass.length < 6) {
      passError = "Min 6 characters";
      valid = false;
    }

    return valid;
  }

  Future<LoginResult> attemptLogin() async {
    return await UserData.validateLogin(
      email: emailController.text.trim(),
      password: passController.text,
    );
  }

  void dispose() {
    emailController.dispose();
    passController.dispose();
  }
}