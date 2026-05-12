import 'package:flutter/material.dart';

class UpiFieldWidget extends StatelessWidget {
  final TextEditingController controller;
  final String selectedPayment;

  const UpiFieldWidget({
    super.key,
    required this.controller,
    required this.selectedPayment,
  });

  static const Color bgDark = Color(0xFF0A0A0A);
  static const Color cardDark = Color(0xFF1C1C1E);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite = Colors.white;
  static const Color textMuted = Color(0xFFB0B0B0);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white24,
        ),
      ),
      child: TextFormField(
        controller: controller,
        style:
            const TextStyle(color: textWhite),
        validator: (value) {
          if (selectedPayment != "UPI") {
            return null;
          }

          if (value == null ||
              value.trim().isEmpty) {
            return "UPI ID is required";
          }

          if (!value.contains('@')) {
            return "Enter valid UPI ID";
          }

          return null;
        },
        decoration: InputDecoration(
          hintText: "yourname@upi",
          hintStyle:
              const TextStyle(color: textMuted),
          prefixIcon: const Icon(
            Icons.account_balance_wallet,
            color: goldAccent,
          ),
          filled: true,
          fillColor: bgDark,
          enabledBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Colors.white24,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: goldAccent,
              width: 2,
            ),
          ),
        ),
      ),
    );
  }
}