
import 'package:flutter/material.dart';
import 'package:halamadrid/view/product_details/product_details_screen.dart';

class ProductGrid extends StatelessWidget {
  final List<Map<String, String>> items;
  final VoidCallback? onCartChanged;

  const ProductGrid({
    super.key,
    required this.items,
    this.onCartChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 15,
          childAspectRatio: 0.68,           
        ),
        itemBuilder: (context, index) {
          final item = items[index];

          final imagePath = item["image"] ?? "";
          final title = item["title"] ?? "No title";
          final priceStr = item["price"] ?? "0";
          final oldPriceStr = item["oldPrice"] ?? "0";

          final price = num.tryParse(priceStr) ?? 0;
          final oldPrice = num.tryParse(oldPriceStr) ?? price;

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailScreen(
                    product: item,
                    onCartChanged: onCartChanged,
                  ),
                ),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1E),   
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: imagePath.isNotEmpty
                          ? Image.asset(imagePath, fit: BoxFit.contain)
                          : const Icon(Icons.image_not_supported, size: 50, color: Colors.white54),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                            fontSize: 14,
                            height: 1.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 8),

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              "₹$price",
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 17,
                                color: Color(0xFFD4AF37), 
                              ),
                            ),
                            const SizedBox(width: 8),

                            if (oldPrice > price)
                              Text(
                                "₹$oldPrice",
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFFB0B0B0),
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        if (oldPrice > price)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE30613), 
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              "${(((oldPrice - price) / oldPrice) * 100).round()}% OFF",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                      ],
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