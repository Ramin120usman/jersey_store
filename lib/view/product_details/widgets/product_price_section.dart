import 'package:flutter/material.dart';

class ProductPriceSection
    extends StatelessWidget {
  final num price;
  final num oldPrice;

  const ProductPriceSection({
    super.key,
    required this.price,
    required this.oldPrice,
  });

  static const Color accentRed =
      Color(0xFFE30613);

  static const Color goldAccent =
      Color(0xFFD4AF37);

  static const Color textWhite =
      Colors.white;

  static const Color textMuted =
      Color(0xFFB0B0B0);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          "₹$price",
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: goldAccent,
          ),
        ),
        const SizedBox(width: 12),
        if (oldPrice > price)
          Text(
            "₹$oldPrice",
            style: const TextStyle(
              fontSize: 17,
              color: textMuted,
              decoration:
                  TextDecoration.lineThrough,
            ),
          ),
        const SizedBox(width: 12),
        if (oldPrice > price)
          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: accentRed,
              borderRadius:
                  BorderRadius.circular(6),
            ),
            child: Text(
              "${(((oldPrice - price) / oldPrice) * 100).round()}% OFF",
              style: const TextStyle(
                color: textWhite,
                fontSize: 13,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }
}