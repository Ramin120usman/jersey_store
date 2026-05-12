import 'package:flutter/material.dart';
import 'package:halamadrid/view/user_data.dart';
import 'signup_validators.dart';
import 'package:halamadrid/view/home/home_screen.dart';

class SignUpController {
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passController = TextEditingController();
  final confirmController = TextEditingController();

  bool showPassword = false;
  bool showConfirmPassword = false;
  bool loading = false;
  bool agreedToTerms = false;

  String nameError = "";
  String emailError = "";
  String passError = "";
  String confirmError = "";

  void signup(BuildContext context, Function setState) async {
    nameError = "";
    emailError = "";
    passError = "";
    confirmError = "";

    String name = nameController.text.trim();
    String email = emailController.text.trim();
    String pass = passController.text;
    String confirm = confirmController.text;

    bool hasError = false;

    if (name.isEmpty) {
      nameError = "Name is required";
      hasError = true;
    } else if (name.length < 2) {
      nameError = "Name must be at least 2 characters";
      hasError = true;
    }

    if (email.isEmpty) {
      emailError = "Email is required";
      hasError = true;
    } else if (!validateEmail(email)) {
      emailError = "Invalid email format";
      hasError = true;
    }

    final passValidation = validatePassword(pass);
    if (passValidation != null) {
      passError = passValidation;
      hasError = true;
    }

    if (confirm != pass) {
      confirmError = "Passwords do not match";
      hasError = true;
    }

    if (!agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please agree to terms")),
      );
      return;
    }

    if (hasError) {
      setState(() {});
      return;
    }

    final exists = await UserData.accountExists();
    if (exists) {
      final existingData = await UserData.getAllData();
      final existingEmail = existingData["email"] ?? "";

      if (existingEmail.isNotEmpty &&
          existingEmail != email.toLowerCase().trim()) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "An account already exists with $existingEmail. Please sign in instead.",
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
        return;
      }
    }

    loading = true;
    setState(() {});

    await Future.delayed(const Duration(milliseconds: 800));

    await UserData.registerUser(
      name: name,
      email: email,
      password: pass, 
    );

    loading = false;
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Account created successfully! 🎉"),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }
}