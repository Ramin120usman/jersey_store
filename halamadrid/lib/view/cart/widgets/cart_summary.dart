import 'package:flutter/material.dart';
import '../cart_constants.dart';
import 'summary_row.dart';

class CartSummary extends StatelessWidget {
  final num subtotal;
  final num tax;
  final num total;

  const CartSummary({
    super.key,
    required this.subtotal,
    required this.tax,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: accentRed.withOpacity(0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: accentRed.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 18,
                decoration: BoxDecoration(
                  color: accentRed,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                "Order Summary",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          SummaryRow(
            label: "Subtotal",
            value: "₹${subtotal.toStringAsFixed(0)}",
          ),

          const SummaryRow(
            label: "Shipping",
            value: "Free",
            isGreen: true,
          ),

          SummaryRow(
            label: "Tax (5% GST)",
            value: "₹${tax.toStringAsFixed(0)}",
          ),

          Divider(
            height: 24,
            color: accentRed.withOpacity(0.3),
          ),

          SummaryRow(
            label: "Total",
            value: "₹${total.toStringAsFixed(0)}",
            isBold: true,
            fontSize: 19,
            isGold: true,
          ),
        ],
      ),
    );
  }
}