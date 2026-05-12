import 'package:flutter/material.dart';
import 'package:halamadrid/view/forggot_screen.dart';
import 'package:halamadrid/view/home/home_screen.dart';
import 'package:halamadrid/view/signup/signup_screen.dart';
import 'package:halamadrid/view/user_data.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passController = TextEditingController();

  bool obscure = true;

  bool rememberMe = false;

  bool isLoading = false;
  String emailError = "";
  String passError = "";

  void login() async {
    setState(() {
      emailError = "";
      passError = "";
    });

    String email = emailController.text.trim();
    String pass = passController.text;

    bool valid = true;

    final emailRegex =
        RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (email.isEmpty) {
      emailError = "Email required";
      valid = false;
    } else if (!emailRegex.hasMatch(email)) {
      emailError =
          "Enter valid email (example@mail.com)";
      valid = false;
    }

    if (pass.isEmpty) {
      passError = "Password required";
      valid = false;
    } else if (pass.length < 6) {
      passError = "Min 6 characters";
      valid = false;
    }

    setState(() {});

    if (!valid) return;

    setState(() => isLoading = true);

    final result = await UserData.validateLogin(
      email: email,
      password: pass,
    );

    setState(() => isLoading = false);

    switch (result) {
      case LoginResult.success:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
        );
        break;

      case LoginResult.noAccount:
      case LoginResult.wrongCredentials:
        _showSignUpDialog(
          title: "Account Not Found",
          message:
              "No account found with this email. Please sign up first.",
        );
        break;

      case LoginResult.wrongPassword:
        setState(() => passError =
            "Incorrect password. Please try again.");
        break;
    }
  }

  void _showSignUpDialog({
    required String title,
    required String message,
  }) {
    showDialog(
      context: context,

      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),

        title: Row(
          children: [
            const Icon(
              Icons.info_outline,
              color: Color(0xFF003087),
            ),

            const SizedBox(width: 8),

            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        content: Text(message),

        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
            ),

            onPressed: () {
              Navigator.pop(ctx);

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const SignUpScreen(),
                ),
              );
            },

            child: const Text(
              "Sign Up",
              style: TextStyle(color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage(
                  'assets/images/cr.jpeg',
                ),
                fit: BoxFit.cover,
              ),
            ),
          ),

          Container(
            color: Colors.black.withOpacity(0.45),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.all(24),

                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,

                  children: [
                    // LOGO
                    Container(
                      height: 90,
                      width: 90,

                      decoration:
                          const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),

                      child: const Center(
                        child: Text(
                          "RM",
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight:
                                FontWeight.bold,
                            color:
                                Color(0xFF003087),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // TITLE
                    const Text(
                      "REAL MADRID",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight:
                            FontWeight.bold,
                        letterSpacing: 2,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      "Sign in to your account",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 40),

                    Container(
                      padding:
                          const EdgeInsets.all(24),

                      decoration: BoxDecoration(
                        color: Colors.white
                            .withOpacity(0.12),

                        borderRadius:
                            BorderRadius.circular(
                                24),

                        border: Border.all(
                          color: Colors.white
                              .withOpacity(0.25),
                          width: 1.5,
                        ),

                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withOpacity(0.25),
                            blurRadius: 30,
                            spreadRadius: 2,
                            offset:
                                const Offset(0, 15),
                          ),
                        ],
                      ),

                      child: Column(
                        children: [
                          TextField(
                            controller:
                                emailController,

                            keyboardType:
                                TextInputType
                                    .emailAddress,

                            style: const TextStyle(
                              color: Colors.white,
                            ),

                            decoration:
                                InputDecoration(
                              labelText: "Email",

                              labelStyle:
                                  const TextStyle(
                                color:
                                    Colors.white70,
                              ),

                              prefixIcon:
                                  const Icon(
                                Icons
                                    .email_outlined,
                                color:
                                    Colors.white70,
                              ),

                              errorText:
                                  emailError
                                          .isEmpty
                                      ? null
                                      : emailError,

                              enabledBorder:
                                  OutlineInputBorder(
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                            12),

                                borderSide:
                                    BorderSide(
                                  color: Colors
                                      .white
                                      .withOpacity(
                                          0.4),
                                ),
                              ),

                              focusedBorder:
                                  OutlineInputBorder(
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                            12),

                                borderSide:
                                    const BorderSide(
                                  color:
                                      Colors.white,
                                  width: 1.5,
                                ),
                              ),

                              filled: true,

                              fillColor: Colors
                                  .white
                                  .withOpacity(
                                      0.08),
                            ),
                          ),

                          const SizedBox(height: 16),

                          TextField(
                            controller:
                                passController,

                            obscureText: obscure,

                            style: const TextStyle(
                              color: Colors.white,
                            ),

                            decoration:
                                InputDecoration(
                              labelText:
                                  "Password",

                              labelStyle:
                                  const TextStyle(
                                color:
                                    Colors.white70,
                              ),

                              prefixIcon:
                                  const Icon(
                                Icons.lock_outlined,
                                color:
                                    Colors.white70,
                              ),

                              errorText:
                                  passError
                                          .isEmpty
                                      ? null
                                      : passError,

                              enabledBorder:
                                  OutlineInputBorder(
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                            12),

                                borderSide:
                                    BorderSide(
                                  color: Colors
                                      .white
                                      .withOpacity(
                                          0.4),
                                ),
                              ),

                              focusedBorder:
                                  OutlineInputBorder(
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                            12),

                                borderSide:
                                    const BorderSide(
                                  color:
                                      Colors.white,
                                  width: 1.5,
                                ),
                              ),

                              filled: true,

                              fillColor: Colors
                                  .white
                                  .withOpacity(
                                      0.08),

                              suffixIcon:
                                  IconButton(
                                icon: Icon(
                                  obscure
                                      ? Icons
                                          .visibility
                                      : Icons
                                          .visibility_off,
                                  color: Colors
                                      .white70,
                                ),

                                onPressed: () {
                                  setState(() {
                                    obscure =
                                        !obscure;
                                  });
                                },
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment
                                    .spaceBetween,

                            children: [
                              Row(
                                children: [
                                  Checkbox(
                                    value:
                                        rememberMe,

                                    onChanged:
                                        (value) {
                                      setState(() {
                                        rememberMe =
                                            value ??
                                                false;
                                      });
                                    },

                                    checkColor:
                                        Colors.black,

                                    activeColor:
                                        Colors.amber,
                                  ),

                                  const Text(
                                    "Remember me",
                                    style: TextStyle(
                                      color:
                                          Colors
                                              .white,
                                    ),
                                  ),
                                ],
                              ),

                              TextButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ForgotPasswordScreen(),
                                    ),
                                  );
                                },

                                child: const Text(
                                  "Forgot password?",
                                  style: TextStyle(
                                    color: Colors
                                        .white70,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : login,

                            style:
                                ElevatedButton
                                    .styleFrom(
                              backgroundColor:
                                  Colors.amber,

                              minimumSize:
                                  const Size(
                                double.infinity,
                                52,
                              ),

                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                            12),
                              ),
                            ),

                            child: isLoading
                                ? const CircularProgressIndicator(
                                    color:
                                        Colors.black,
                                  )
                                : const Text(
                                    "SIGN IN",
                                    style:
                                        TextStyle(
                                      color: Colors
                                          .black,
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                      fontSize: 16,
                                    ),
                                  ),
                          ),

                          const SizedBox(height: 16),

                          TextButton(
                            onPressed: () {
                              Navigator
                                  .pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const SignUpScreen(),
                                ),
                              );
                            },

                            child: const Text(
                              "Don't have an account? Sign Up",
                              style: TextStyle(
                                fontWeight:
                                    FontWeight.bold,
                                color:
                                    Colors.white,
                              ),
                            ),
                          ),
                        ],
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