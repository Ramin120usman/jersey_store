import 'package:flutter/material.dart';
import '../cart_constants.dart';

class CartItemCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final int index;
  final double screenWidth;
  final Function(int, int) updateQuantity;
  final Function(int) removeItem;

  const CartItemCard({
    super.key,
    required this.item,
    required this.index,
    required this.screenWidth,
    required this.updateQuantity,
    required this.removeItem,
  });

  @override
  Widget build(BuildContext context) {
    final title = item["title"] ?? "Product";
    final price = num.tryParse(item["price"].toString()) ?? 0.0;
    final qty = item['quantity'] ?? 1;
    final image = item["image"] ?? "";
    final size = item["size"] ?? "L";

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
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
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              image,
              width: screenWidth * 0.28,
              height: screenWidth * 0.28,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: screenWidth * 0.28,
                height: screenWidth * 0.28,
                color: cardDark2,
                child: const Icon(
                  Icons.image_not_supported,
                  color: Colors.white24,
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 6),

                Text(
                  "Size: $size",
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white38,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: accentRed.withOpacity(0.4),
                        ),
                        borderRadius:
                            BorderRadius.circular(8),
                        color: cardDark2,
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            onPressed: () =>
                                updateQuantity(index, -1),
                            icon: const Icon(
                              Icons.remove,
                              size: 18,
                              color: accentGold,
                            ),
                          ),

                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                            ),
                            child: Text(
                              "$qty",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),

                          IconButton(
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                            onPressed: () =>
                                updateQuantity(index, 1),
                            icon: const Icon(
                              Icons.add,
                              size: 18,
                              color: accentGold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.end,
                      children: [
                        Text(
                          "₹${(price * qty).toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: accentGold,
                          ),
                        ),
                        Text(
                          "₹${price.toStringAsFixed(0)} each",
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white38,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () => removeItem(index),
            icon: const Icon(
              Icons.delete_outline,
              color: accentRed,
            ),
          ),
        ],
      ),
    );
  }
}