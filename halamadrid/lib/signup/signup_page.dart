import 'package:flutter/material.dart';
import 'package:halamadrid/home/home_screen.dart';
import 'package:halamadrid/service/login_screen.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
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

  bool validateEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
        .hasMatch(email);
  }

  String? validatePassword(String password) {
    if (password.length < 6) {
      return "Password must be at least 6 characters";
    }
    return null;
  }

  void signup() {
    setState(() {
      nameError = "";
      emailError = "";
      passError = "";
      confirmError = "";
    });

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

    if (pass.isEmpty) {
      passError = "Password is required";
      hasError = true;
    } else {
      final passValidation = validatePassword(pass);
      if (passValidation != null) {
        passError = passValidation;
        hasError = true;
      }
    }

    if (confirm.isEmpty) {
      confirmError = "Please confirm your password";
      hasError = true;
    } else if (pass != confirm) {
      confirmError = "Passwords do not match";
      hasError = true;
    }

    if (!agreedToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Please agree to terms & conditions")),
      );
      return;
    }

    if (hasError) {
      setState(() {});
      return;
    }

    setState(() {
      loading = true;
    });

    Future.delayed(const Duration(milliseconds: 800), () {
      setState(() {
        loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Account created successfully")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(name: "User"),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF003087),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [

              Container(
                height: 80,
                width: 80,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Text(
                    "RM",
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                "Create Account",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 5),

              const Text(
                "Join the Real Madrid Store today",
                style: TextStyle(color: Colors.white70),
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [

                    // Name
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: "Full Name",
                        errorText:
                            nameError.isEmpty ? null : nameError,
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: "Email",
                        errorText:
                            emailError.isEmpty ? null : emailError,
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: passController,
                      obscureText: !showPassword,
                      decoration: InputDecoration(
                        labelText: "Password",
                        errorText:
                            passError.isEmpty ? null : passError,
                        suffixIcon: IconButton(
                          icon: Icon(showPassword
                              ? Icons.visibility_off
                              : Icons.visibility),
                          onPressed: () {
                            setState(() {
                              showPassword = !showPassword;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: confirmController,
                      obscureText: !showConfirmPassword,
                      decoration: InputDecoration(
                        labelText: "Confirm Password",
                        errorText: confirmError.isEmpty
                            ? null
                            : confirmError,
                        suffixIcon: IconButton(
                          icon: Icon(showConfirmPassword
                              ? Icons.visibility_off
                              : Icons.visibility),
                          onPressed: () {
                            setState(() {
                              showConfirmPassword =
                                  !showConfirmPassword;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Row(
                      children: [
                        Checkbox(
                          value: agreedToTerms,
                          onChanged: (val) {
                            setState(() {
                              agreedToTerms = val!;
                            });
                          },
                        ),
                        const Expanded(
                          child: Text(
                            "I agree to Terms & Privacy Policy",
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    ElevatedButton(
                      onPressed: loading ? null : signup,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        minimumSize:
                            const Size(double.infinity, 50),
                      ),
                      child: loading
                          ? const CircularProgressIndicator(
                              color: Colors.black,
                            )
                          : const Text(
                              "Create Account",
                              style: TextStyle(
                                  color: Colors.black),
                            ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 15),

              
              TextButton(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_)=>LoginScreen()));
                },
                child: const Text(
                  "Already have an account? Sign In",
                  style: TextStyle(color: Colors.white),
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "© 2024 Real Madrid Jersey Store",
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}