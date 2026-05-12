import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:halamadrid/view/admin/admin_home_screen.dart';
import 'package:halamadrid/view/home/home_screen.dart';
import 'package:halamadrid/view/login/login_color.dart';
import 'package:halamadrid/view/login/login_controller.dart';
import 'package:halamadrid/view/login/login_form_card.dart';
import 'package:halamadrid/view/signup/signup_screen.dart';
import 'package:halamadrid/view/user_data.dart';
import 'package:halamadrid/view/Shared_data.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final LoginController _controller = LoginController();

  final String adminEmail = "admin@halamadrid.com";
  final String adminPassword = "admin123";

  void login() async {
    setState(() {
      _controller.emailError = "";
      _controller.passError = "";
    });

    bool valid = _controller.validate();

    setState(() {});

    if (!valid) return;

    setState(() => _controller.isLoading = true);

    final email = _controller.emailController.text.trim();
    final password = _controller.passController.text;

    if (email == adminEmail && password == adminPassword) {
      setState(() => _controller.isLoading = false);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const AdminHomeScreen(),
        ),
      );

      return;
    }

    final result = await _controller.attemptLogin();

    setState(() => _controller.isLoading = false);

    switch (result) {
      case LoginResult.success:
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const HomeScreen(),
          ),
        );
        break;

      case LoginResult.blocked:
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Row(
              children: [
                Icon(Icons.block, color: Colors.red),
                SizedBox(width: 8),
                Text(
                  "Account Blocked",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: const Text(
              "Your account has been blocked by the administrator.\n\n"
              "Please contact support@halamadrid.com for assistance.",
            ),
            actions: [
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                onPressed: () => Navigator.pop(ctx),
                child: const Text(
                  "OK",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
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
        setState(() {
          _controller.passError =
              "Incorrect password. Please try again.";
        });
        break;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      await Supabase.instance.client.auth.signInWithOAuth(
        OAuthProvider.google,

        redirectTo: kIsWeb
            ? null

            : 'io.supabase.flutter://login-callback/',
      );

      Supabase.instance.client.auth.onAuthStateChange.listen(
        (data) async {
          final session = data.session;

          if (session == null) return;

          final supabaseUser = session.user;

          final email =
              supabaseUser.email?.toLowerCase().trim() ??
                  "";

          final name =
              supabaseUser
                      .userMetadata?['full_name']
                      ?.toString() ??
                  supabaseUser.userMetadata?['name']
                      ?.toString() ??
                  email.split('@').first;

          final phone = supabaseUser.phone ?? "";

          if (email.isEmpty) return;

          final sessionBox =
              await Hive.openBox(
            UserData.sessionBox,
          );

          await sessionBox.put(
            "currentEmail",
            email,
          );

          final exists =
              await SharedDataService.userExists(
            email,
          );

          if (!exists) {
            await SharedDataService.registerUser(
              name: name,
              email: email,
              passwordHash: "google_oauth",
              phone: phone,
            );
          } else {
            final box = await Hive.openBox(
              SharedDataService.usersBox,
            );

            final user = box.get(email);

            if (user != null) {
              final updated =
                  Map<String, dynamic>.from(user);

              updated["name"] = name;

              if (phone.isNotEmpty) {
                updated["phone"] = phone;
              }

              await box.put(email, updated);
            }
          }

          await SharedDataService.upsertCustomer(
            name: name,
            email: email,
            phone: phone,
          );

          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const HomeScreen(),
              ),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString(),
            ),
          ),
        );
      }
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
              color: LoginColors.madridBlue,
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
              style: TextStyle(
                color: Colors.black,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight =
        MediaQuery.of(context).size.height;

    return Scaffold(
      resizeToAvoidBottomInset: true,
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
            color: Colors.black.withOpacity(0.55),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics:
                  const ClampingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: 24,
                vertical: screenHeight * 0.03,
              ),
              child: Column(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Container(
                    height: 80,
                    width: 80,
                    decoration:
                        const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text(
                        "RM",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight:
                              FontWeight.bold,
                          color:
                              LoginColors.madridBlue,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  const Text(
                    "REAL MADRID",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight:
                          FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    "Sign in to your account",
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),

                  SizedBox(
                    height: screenHeight * 0.04,
                  ),

                  LoginFormCard(
                    emailController:
                        _controller
                            .emailController,
                    passController:
                        _controller
                            .passController,
                    emailError:
                        _controller.emailError,
                    passError:
                        _controller.passError,
                    obscure:
                        _controller.obscure,
                    rememberMe:
                        _controller.rememberMe,
                    isLoading:
                        _controller.isLoading,
                    onLogin: login,
                    onToggleObscure: () =>
                        setState(() {
                      _controller.obscure =
                          !_controller
                              .obscure;
                    }),
                    onRememberMeChanged:
                        (value) =>
                            setState(() {
                      _controller
                              .rememberMe =
                          value ?? false;
                    }),
                  ),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      const Expanded(
                        child: Divider(
                          color:
                              Colors.white38,
                        ),
                      ),
                      Padding(
                        padding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 12,
                        ),
                        child: const Text(
                          "OR",
                          style: TextStyle(
                            color:
                                Colors.white60,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Divider(
                          color:
                              Colors.white38,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style:
                          ElevatedButton.styleFrom(
                        backgroundColor:
                            Colors.white,
                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                            14,
                          ),
                        ),
                        elevation: 2,
                      ),
                      onPressed:
                          signInWithGoogle,
                      child: Row(
                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            decoration:
                                const BoxDecoration(
                              shape:
                                  BoxShape.circle,
                              color: Color
                                  .fromARGB(
                                255,
                                255,
                                255,
                                255,
                              ),
                            ),
                            child:
                                const Center(
                              child: Text(
                                "G",
                                style:
                                    TextStyle(
                                  fontSize:
                                      16,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                  color: Color(
                                    0xFF4285F4,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(
                            width: 12,
                          ),

                          const Text(
                            "Continue with Google",
                            style: TextStyle(
                              color:
                                  Colors.black87,
                              fontWeight:
                                  FontWeight
                                      .bold,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}