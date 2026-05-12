
import 'package:flutter/material.dart';
import 'package:halamadrid/view/product_details/product_details_screen.dart';

class HomeJerseyScreen extends StatelessWidget {
  const HomeJerseyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> products = [
      {
        "image": "assets/images/jersey.webp",
        "title": "Real Madrid Home Jersey",
        "price": 800,
        "oldPrice": 1000,
        "desc": "Official Home Jersey",
      },
      {
        "image": "assets/images/auba.webp",
        "title": "Real Madrid home Jersey",
        "price": 850,
        "oldPrice": 950,
        "desc": "Official home Jersey",
      },
      {
        "image": "assets/images/pro.webp",
        "title": "Real Madrid Third Jersey",
        "price": 1000,
        "oldPrice": 1250,
        "desc": "Official home Jersey",
      },
    ];

    const Color bgDark = Color(0xFF0A0A0A);
    const Color cardDark = Color(0xFF1C1C1E);
    const Color accentRed = Color(0xFFE30613);
    const Color goldAccent = Color(0xFFD4AF37);
    const Color textWhite = Colors.white;
    const Color textMuted = Color(0xFFB0B0B0);

    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: goldAccent),
        title: const Text(
          "Home Jerseys",
          style: TextStyle(color: textWhite, fontWeight: FontWeight.bold),
        ),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: products.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        itemBuilder: (context, index) {
          final item = products[index];
          final price = item["price"] as num;
          final oldPrice = item["oldPrice"] as num? ?? price;

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductDetailScreen(product: item),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: cardDark,
                borderRadius: BorderRadius.circular(15),
              ),
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Image.asset(
                      item["image"],
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    item["title"],
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: textWhite,
                      fontSize: 15,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 6),

                  Row(
                    children: [
                      Text(
                        "₹$price",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: goldAccent,
                        ),
                      ),
                      const SizedBox(width: 8),

                      if (oldPrice > price)
                        Text(
                          "₹$oldPrice",
                          style: TextStyle(
                            fontSize: 14,
                            color: textMuted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 4),

                  if (oldPrice > price)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: accentRed,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "${(((oldPrice - price) / oldPrice) * 100).round()}% OFF",
                        style: const TextStyle(
                          color: textWhite,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}