import 'package:flutter/material.dart';
import 'package:halamadrid/home/home_screen.dart';
import 'package:halamadrid/signup/signup_page.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passController = TextEditingController();

  bool obscure = true;
  String emailError = "";
  String passError = "";

  void login() {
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
    emailError = "Enter valid email (example@mail.com)";
    valid = false;
  }

  if (pass.isEmpty) {
    passError = "Password required";
    valid = false;
  } else if (pass.length < 6) {
    passError = "Min 6 characters";
    valid = false;
  } else if (!RegExp(r'[A-Z]').hasMatch(pass)) {
    passError = "Add at least 1 uppercase letter";
    valid = false;
  } else if (!RegExp(r'[0-9]').hasMatch(pass)) {
    passError = "Add at least 1 number";
    valid = false;
  }

  setState(() {});

  if (!valid) return;

  String name = email.split("@")[0];

  Navigator.pushReplacement(
    context,
    MaterialPageRoute(
      builder: (_) => HomeScreen(name: name),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  Color(0xFF003087),
      body: Center(
        child: Padding(
          padding:  EdgeInsets.all(20),
          child: SingleChildScrollView(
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

                 Text(
                  "REAL MADRID",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold),
                ),

                 SizedBox(height: 30),

                Container(
                  padding:  EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [

                      TextField(
                        controller: emailController,
                        decoration: InputDecoration(
                          labelText: "Email",
                          errorText:
                              emailError.isEmpty ? null : emailError,
                        ),
                      ),

                       SizedBox(height: 10),

                      TextField(
                        controller: passController,
                        obscureText: obscure,
                        decoration: InputDecoration(
                          labelText: "Password",
                          errorText:
                              passError.isEmpty ? null : passError,
                          suffixIcon: IconButton(
                            icon: Icon(obscure
                                ? Icons.visibility
                                : Icons.visibility_off),
                            onPressed: () {
                              setState(() {
                                obscure = !obscure;
                              });
                            },
                          ),
                        ),
                      ),

                       SizedBox(height: 20),

                      Row(
                        
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Checkbox(value:false, onChanged: (_) {}),
                               Text("Remember me"),
                            ],
                          ),
                          TextButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                 SnackBar(
                                    content: Text(
                                        "Password reset link sent!"),),
                              );
                            },
                            child:  Text("Forgott?"),
                          )
                        ],
                      ),

                       SizedBox(height: 10),

                      ElevatedButton(
                        onPressed: login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.amber,
                          minimumSize:
                               Size(double.infinity, 50),
                        ),
                        child:  Text(
                          "SIGN IN",
                          style: TextStyle(color: Colors.black),
                        ),
                      ),

                      TextButton(onPressed: (){
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_)=>SignUpScreen()));
                      }, child: Text("Don't have an account? Sign Up",
                          style: TextStyle(fontWeight: FontWeight.bold),
                      )),

                       SizedBox(height: 15),

                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
