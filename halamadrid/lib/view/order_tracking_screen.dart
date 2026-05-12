import 'package:flutter/material.dart';

class OrderTrackingScreen extends StatelessWidget {
  final Map<String, String> deliveryAddress;

  const OrderTrackingScreen({
    super.key,
    required this.deliveryAddress, 
  });

  static const Color bgDark = Color(0xFF0A0A0A);
  static const Color cardDark = Color(0xFF1C1C1E);
  static const Color accentRed = Color(0xFFE30613);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite = Colors.white;
  static const Color textMuted = Color(0xFFB0B0B0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: goldAccent),
        title: const Text(
          "Track Your Order",
          style: TextStyle(color: textWhite, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardDark,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("ORDER ID",
                      style: const TextStyle(fontSize: 12, color: textMuted)),
                  const Text("RM13681605",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: textWhite)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("DELIVERY",
                              style: TextStyle(
                                  fontSize: 12, color: textMuted)),
                          const Text("Mon, Apr 27",
                              style: TextStyle(color: textWhite)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text("TOTAL",
                              style: TextStyle(
                                  fontSize: 12, color: textMuted)),
                          const Text("₹113.99",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: goldAccent)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Text("ORDER STATUS",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: goldAccent)),
            const SizedBox(height: 16),

            _buildStatusStep("Order Placed", "Apr 27, 01:44 PM", true),
            _buildStatusStep("Packed", "Awaiting processing", false),
            _buildStatusStep("Shipped", "Out for Delivery", false),
            _buildStatusStep("Delivered", "", false),

            const SizedBox(height: 32),

            Text("DELIVERY DETAILS",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: goldAccent)),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardDark,
                border: Border.all(color: Colors.white24),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow("Name", deliveryAddress['name']),
                  _buildDetailRow("Phone", deliveryAddress['phone']),
                  _buildDetailRow("Address", deliveryAddress['address']),
                  _buildDetailRow("City", deliveryAddress['city']),
                  _buildDetailRow("ZIP Code", deliveryAddress['zip']),
                ],
              ),
            ),

            const SizedBox(height: 40),

            const Center(
              child: Text(
                "Need help with your order? Contact Support",
                style: TextStyle(color: textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusStep(String title, String subtitle, bool isCompleted) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted ? accentRed : cardDark,
                border: Border.all(
                    color: isCompleted ? accentRed : textMuted, width: 2),
              ),
              child: isCompleted
                  ? const Icon(Icons.check, size: 16, color: textWhite)
                  : null,
            ),
            if (title != "Delivered")
              Container(
                  width: 2, height: 40, color: textMuted.withOpacity(0.3)),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: textWhite)),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: TextStyle(color: textMuted)),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    if (value == null || value.trim().isEmpty) {
      return const SizedBox(); 
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(label,
                style: TextStyle(color: textMuted, fontSize: 14)),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: textWhite),
            ),
          ),
        ],
      ),
    );
  }
}