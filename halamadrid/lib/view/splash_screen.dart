import 'package:flutter/material.dart';
import 'dart:async';
import 'package:halamadrid/service/login_screen.dart';


class SplashScreen extends StatefulWidget {
const  SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand( 
        child: Image.asset(
          'assets/images/vini.PNG',
          fit: BoxFit.cover, 
        ),
      ),
    );
  }
}

