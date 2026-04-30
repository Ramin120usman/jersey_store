import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:halamadrid/view/login/login_screen.dart';
import 'package:halamadrid/view/signup/custom_textfield.dart';
import 'signup_controller.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final controller = SignUpController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/cr.jpeg'),
                fit: BoxFit.cover,
              ),
            ),
          ),

          Container(color: const Color.fromARGB(255, 0, 0, 0).withOpacity(0.45)),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 90,
                      width: 90,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          "RM",
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF003087),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      "REAL MADRID",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "Create Account",
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      "Join the Real Madrid Store today",
                      style: TextStyle(color: Colors.white70),
                    ),

                    const SizedBox(height: 40),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.25),
                              width: 1.5,
                            ),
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
                              CustomTextField(
                                controller: controller.nameController,
                                label: "Full Name",
                                error: controller.nameError,
                              ),

                              const SizedBox(height: 16),

                              CustomTextField(
                                controller: controller.emailController,
                                label: "Email",
                                error: controller.emailError,
                              ),

                              const SizedBox(height: 16),

                              CustomTextField(
                                controller: controller.passController,
                                label: "Password",
                                error: controller.passError,
                                isPassword: true,
                                toggle: () {
                                  setState(() {
                                    controller.showPassword = !controller.showPassword;
                                  });
                                },
                                showPassword: controller.showPassword,
                              ),

                              const SizedBox(height: 16),

                              CustomTextField(
                                controller: controller.confirmController,
                                label: "Confirm Password",
                                error: controller.confirmError,
                                isPassword: true,
                                toggle: () {
                                  setState(() {
                                    controller.showConfirmPassword = !controller.showConfirmPassword;
                                  });
                                },
                                showPassword: controller.showConfirmPassword,
                              ),

                              const SizedBox(height: 12),

                              Row(
                                children: [
                                  Checkbox(
                                    value: controller.agreedToTerms,
                                    onChanged: (val) {
                                      setState(() {
                                        controller.agreedToTerms = val!;
                                      });
                                    },
                                    checkColor: const Color.fromARGB(255, 0, 0, 0),
                                    activeColor: Colors.amber,
                                  ),
                                  const Expanded(
                                    child: Text(
                                      "I agree to Terms & Privacy Policy",
                                      style: TextStyle(fontSize: 12, color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 20),

                              ElevatedButton(
                                onPressed: controller.loading ? null : () => controller.signup(context, setState),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.amber,
                                  minimumSize: const Size(double.infinity, 52),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: controller.loading
                                    ? const CircularProgressIndicator(color: Colors.black)
                                    : const Text(
                                        "Create Account",
                                        style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    TextButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                      },
                      child: const Text(
                        "Already have an account? Sign In",
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}