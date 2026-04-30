import 'package:flutter/material.dart';
import '../cart_constants.dart';

class EmptyCartWidget extends StatelessWidget {
  const EmptyCartWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: cardDark,
              shape: BoxShape.circle,
              border: Border.all(
                color: accentRed.withOpacity(0.4),
                width: 1.5,
              ),
            ),
            child: const Icon(
              Icons.shopping_cart_outlined,
              size: 60,
              color: accentRed,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Your cart is empty",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "Add items to get started",
            style: TextStyle(color: Colors.white38),
          ),
        ],
      ),
    );
  }
}