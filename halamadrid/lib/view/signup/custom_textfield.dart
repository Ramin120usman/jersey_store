import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String error;
  final bool isPassword;
  final bool showPassword;
  final VoidCallback? toggle;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.error,
    this.isPassword = false,
    this.showPassword = false,
    this.toggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: TextField(
        controller: controller,
        obscureText: isPassword ? !showPassword : false,

        style: const TextStyle(
          color: Colors.white,
        ),

        decoration: InputDecoration(
          labelText: label,

          labelStyle: const TextStyle(
            color: Colors.white70,
          ),

          errorText: error.isEmpty ? null : error,

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Colors.white38,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Colors.amber,
              width: 2,
            ),
          ),

          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    showPassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                    color: Colors.white70,
                  ),
                  onPressed: toggle,
                )
              : null,
        ),
      ),
    );
  }
}