import 'package:flutter/material.dart';
import 'package:halamadrid/view/cart/cart_data.dart';
import 'package:halamadrid/view/whishlist/wishlist_data.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map<String, dynamic> product;
  final VoidCallback? onCartChanged;

  const ProductDetailScreen({
    super.key,
    required this.product,
    this.onCartChanged,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String selectedSize = "S";
  bool isWishlisted = false;

  final List<String> sizes = ["S", "M", "L", "XL", "XXL"];

  final List<String> features = [
    "Official Real Madrid merchandise",
    "Premium breathable fabric",
    "Authentic club crest",
    "Moisture-wicking technology",
  ];

  static const Color bgDark = Color(0xFF0A0A0A);
  static const Color cardDark = Color(0xFF1C1C1E);
  static const Color accentRed = Color(0xFFE30613);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite = Colors.white;
  static const Color textMuted = Color(0xFFB0B0B0);

  @override
  void initState() {
    super.initState();
    checkWishlist();
  }

  void checkWishlist() async {
    final cleanItem = {
      "title": widget.product["title"],
      "price": widget.product["price"],
      "image": widget.product["image"],
      "desc": widget.product["desc"],
    };

    final result = await WishlistData.isInWishlist(cleanItem);

    setState(() {
      isWishlisted = result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.product["title"] ?? "Real Madrid Jersey";
    final price = num.tryParse(widget.product["price"].toString()) ?? 1999;
    final oldPrice = num.tryParse(widget.product["oldPrice"].toString()) ?? 2499;
    final image = widget.product["image"] ?? "assets/images/jersey.webp";
    final desc = widget.product["desc"] ?? "Premium jersey with high-quality fabric and comfort.";

    final cleanItem = {
      "title": widget.product["title"],
      "price": widget.product["price"],
      "image": widget.product["image"],
      "desc": widget.product["desc"],
    };

    return Scaffold(
      backgroundColor: bgDark,

      appBar: AppBar(
        backgroundColor: bgDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: goldAccent),
        titleSpacing: 16,
        title: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: "REAL\n",
                style: TextStyle(
                  color: textWhite,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              TextSpan(
                text: "MADRID",
                style: TextStyle(
                  color: accentRed,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentRed,
            minimumSize: const Size(double.infinity, 55),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () async {
            final cartItem = {
              "title": widget.product["title"],
              "price": widget.product["price"],
              "image": widget.product["image"],
              "size": selectedSize,
            };

            await CartData.addToCart(cartItem);

            widget.onCartChanged?.call();

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("${cartItem["title"]} added to cart!"),
                backgroundColor: accentRed,
              ),
            );
          },
          icon: const Icon(Icons.shopping_cart, color: textWhite),
          label: const Text(
            "Add to Cart",
            style: TextStyle(
              color: textWhite,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),

      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  color: cardDark,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Image.asset(
                      image,
                      height: 200,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),

                Positioned(
                  top: 10,
                  right: 10,
                  child: GestureDetector(
                    onTap: () async {
                      bool willBeWishlisted = !isWishlisted;

                      if (willBeWishlisted) {
                        await WishlistData.addToWishlist(cleanItem);
                      } else {
                        await WishlistData.removeFromWishlist(cleanItem);
                      }

                      setState(() {
                        isWishlisted = willBeWishlisted;
                      });

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            willBeWishlisted
                                ? "Added to Wishlist ❤️"
                                : "Removed from Wishlist ❌",
                          ),
                          backgroundColor: accentRed,
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: cardDark,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isWishlisted ? Icons.favorite : Icons.favorite_border,
                        color: accentRed,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textWhite,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Text(
                        "₹$price",
                        style: TextStyle(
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
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),

                      const SizedBox(width: 12),

                      if (oldPrice > price)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: accentRed,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            "${(((oldPrice - price) / oldPrice) * 100).round()}% OFF",
                            style: const TextStyle(
                              color: textWhite,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    "Description",
                    style: TextStyle(fontWeight: FontWeight.bold, color: goldAccent, fontSize: 16),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    desc,
                    style: TextStyle(color: textMuted, height: 1.5),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    "Select Size",
                    style: TextStyle(fontWeight: FontWeight.bold, color: goldAccent, fontSize: 16),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: sizes.map((size) {
                      final isSelected = selectedSize == size;

                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedSize = size;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected ? accentRed : cardDark,
                            borderRadius: BorderRadius.circular(10),
                            border: isSelected ? null : Border.all(color: textMuted.withOpacity(0.3)),
                          ),
                          child: Text(
                            size,
                            style: TextStyle(
                              color: isSelected ? textWhite : textWhite,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    "Features",
                    style: TextStyle(fontWeight: FontWeight.bold, color: goldAccent, fontSize: 16),
                  ),

                  const SizedBox(height: 12),

                  Column(
                    children: features.map((feature) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Icon(Icons.check, color: goldAccent, size: 20),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                feature,
                                style: const TextStyle(color: textMuted),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}