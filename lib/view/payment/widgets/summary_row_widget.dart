import 'package:flutter/material.dart';

class SummaryRowWidget extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;

  const SummaryRowWidget({
    super.key,
    required this.label,
    required this.value,
    this.isBold = false,
  });

  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite = Colors.white;
  static const Color textMuted = Color(0xFFB0B0B0);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: textMuted,
              fontSize: 16,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isBold
                  ? goldAccent
                  : textWhite,
              fontWeight: isBold
                  ? FontWeight.bold
                  : FontWeight.normal,
              fontSize: isBold ? 18 : 16,
            ),
          ),
        ],
      ),
    );
  }
}