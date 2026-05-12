import 'package:flutter/material.dart';
import 'package:halamadrid/view/home/home_screen.dart';
import 'package:halamadrid/view/order_tracking_screen.dart';

class OrderSuccessScreen extends StatelessWidget {
  final List<Map<String, dynamic>> orderedItems;
  final Map<String, String> deliveryAddress;

  const OrderSuccessScreen({
    super.key,
    required this.orderedItems,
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
    final total = orderedItems.fold<num>(0, (sum, item) {
      final price = num.tryParse(item["price"].toString()) ?? 0;
      final qty = (item['quantity'] as num?) ?? 1;
      return sum + (price * qty);
    });

    return Scaffold(
      backgroundColor: bgDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Container(
              constraints: BoxConstraints(maxWidth: 500),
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
                    child: const Icon(Icons.check_circle, color: goldAccent, size: 70),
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

                  const Text(
                    "Thank you for your purchase. Your order has been confirmed.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: textMuted),
                  ),

                  const SizedBox(height: 32),

                  Row(
                    children: [
                      Expanded(child: _buildInfoCard("ORDER ID", "RM${DateTime.now().millisecondsSinceEpoch ~/ 1000}")),
                      const SizedBox(width: 12),
                      Expanded(child: _buildInfoCard("TOTAL AMOUNT", "₹${total.toStringAsFixed(0)}")),
                    ],
                  ),

                  const SizedBox(height: 24),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Items Ordered (${orderedItems.length})", 
                        style: TextStyle(fontWeight: FontWeight.bold, color: goldAccent)),
                  ),
                  const SizedBox(height: 12),

                  ...orderedItems.map((item) => _buildOrderedItem(item)).toList(),

                  const SizedBox(height: 32),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardDark,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: accentRed.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.local_shipping, color: goldAccent, size: 32),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Estimated Delivery", style: TextStyle(fontWeight: FontWeight.bold, color: textWhite)),
                              const Text("Monday, April 27, 2026", style: TextStyle(fontSize: 15, color: textWhite)),
                              Text("${deliveryAddress['city']}, ${deliveryAddress['zip'] ?? ''}", style: TextStyle(color: textMuted)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  ElevatedButton(
           style: ElevatedButton.styleFrom(
    backgroundColor: accentRed,
    minimumSize: const Size(double.infinity, 56),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
  ),
  onPressed: () {
    Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => OrderTrackingScreen(
      deliveryAddress: deliveryAddress,
    ),
  ),
);
  },
  child: const Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(Icons.track_changes, color: textWhite),
      SizedBox(width: 8),
      Text("Track Order", style: TextStyle(color: textWhite, fontWeight: FontWeight.bold)),
    ],
  ),
),

                  const SizedBox(height: 12),

                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      side: BorderSide(color: textMuted),
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const HomeScreen()));
                    },
                    child: const Text(
                      "Continue Shopping",
                      style: TextStyle(color: textWhite, fontWeight: FontWeight.bold),
                    ),
                  ),

                  const SizedBox(height: 40),

                  const Text(
                    "Need help? Contact our support at\nsupport@realmadridstore.com",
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
          Text(title, style: const TextStyle(fontSize: 12, color: textMuted)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textWhite)),
        ],
      ),
    );
  }

  Widget _buildOrderedItem(Map<String, dynamic> item) {
    final price = num.tryParse(item["price"].toString()) ?? 0;
    final qty = (item['quantity'] as num?) ?? 1;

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
              item["image"] ?? "assets/images/home_jersey.png",
              width: 70,
              height: 70,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.sports_soccer, size: 50, color: goldAccent),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item["title"] ?? "Product", style: const TextStyle(fontWeight: FontWeight.bold, color: textWhite)),
                Text("Size: ${item["size"] ?? 'L'} • Qty: $qty", style: TextStyle(color: textMuted)),
              ],
            ),
          ),
          Text("₹${(price * qty).toStringAsFixed(0)}", style: TextStyle(fontWeight: FontWeight.bold, color: goldAccent)),
        ],
      ),
    );
  }
}