
import 'package:flutter/material.dart';
import 'package:halamadrid/view/home/home_screen.dart';
import 'package:halamadrid/view/order_tracking_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  final List<Map<String, dynamic>> orderedItems;
  final Map<String, String> deliveryAddress;
  final double totalAmount;

  const OrderSuccessScreen({
    super.key,
    required this.orderedItems,
    required this.deliveryAddress,
    required this.totalAmount,
  });

  static const Color bgDark     = Color(0xFF0A0A0A);
  static const Color cardDark   = Color(0xFF1C1C1E);
  static const Color accentRed  = Color(0xFFE30613);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite  = Colors.white;
  static const Color textMuted  = Color(0xFFB0B0B0);

  @override
  Widget build(BuildContext context) {
    final orderId = deliveryAddress['orderId'] ?? "RM${DateTime.now().millisecondsSinceEpoch}";


    return Scaffold(
      backgroundColor: bgDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 500),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardDark,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: accentRed.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_circle,
                      color: goldAccent,
                      size: 70,
                    ),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    "Order Placed\nSuccessfully!",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      height: 1.2,
                      color: textWhite,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    "Order ID: $orderId",
                    style: const TextStyle(
                      fontSize: 16,
                      color: goldAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 32),

                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          "TOTAL",
                          "₹${totalAmount.toStringAsFixed(0)}",
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildInfoCard(
                          "ITEMS",
                          "${orderedItems.length}",
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  ...orderedItems.map((item) => _buildOrderedItem(item)),

                  const SizedBox(height: 32),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentRed,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderTrackingScreen(
                            orderedItems   : orderedItems,
                            deliveryAddress: deliveryAddress,
                            totalAmount    : totalAmount,
                          ),
                        ),
                      );
                    },
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.local_shipping_outlined, color: textWhite),
                        SizedBox(width: 8),
                        Text(
                          "Track Your Order",
                          style: TextStyle(
                              color: textWhite, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30)),
                      side: const BorderSide(color: Colors.white54),
                    ),
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const HomeScreen()),
                        (route) => false,
                      );
                    },
                    child: const Text(
                      "Continue Shopping",
                      style: TextStyle(
                          color: textWhite, fontWeight: FontWeight.bold),
                    ),
                  ),

                  const SizedBox(height: 40),

                  const Text(
                    "Need help? Contact support@halamadrid.com",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: textMuted),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: accentRed.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 12, color: textMuted)),
          const SizedBox(height: 4),
          Text(value,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: textWhite)),
        ],
      ),
    );
  }

  Widget _buildOrderedItem(Map<String, dynamic> item) {
    final price = num.tryParse(item["price"].toString()) ?? 0;
    final qty   = (item['quantity'] as num?) ?? 1;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardDark,
        border: Border.all(color: Colors.white24),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.asset(
              item["image"] ?? "assets/images/jersey.webp",
              width: 70,
              height: 70,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item["title"] ?? "Product",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: textWhite)),
                Text("Size: ${item["size"] ?? 'L'} • Qty: $qty",
                    style: const TextStyle(color: textMuted)),
              ],
            ),
          ),
          Text(
            "₹${(price * qty).toStringAsFixed(0)}",
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: goldAccent),
          ),
        ],
      ),
    );
  }
}