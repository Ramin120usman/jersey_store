import 'package:flutter/material.dart';
import 'package:halamadrid/view/cart/cart_data.dart';
import 'package:halamadrid/view/product_details/widgets/features_widget.dart';
import 'package:halamadrid/view/product_details/widgets/product_image_section.dart';
import 'package:halamadrid/view/product_details/widgets/product_price_section.dart';
import 'package:halamadrid/view/product_details/widgets/size_selector_widget.dart';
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
    if (mounted) {
      setState(() => isWishlisted = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.product["title"] ?? "Real Madrid Jersey";
    final price = num.tryParse(widget.product["price"].toString()) ?? 1999;
    final oldPrice = num.tryParse(widget.product["oldPrice"].toString()) ?? 2499;
    final image = widget.product["image"] ?? "assets/images/jersey.webp";
    final desc = widget.product["desc"] ?? "Premium jersey with high-quality fabric and comfort.";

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
          onPressed: _addToCart,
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
            ProductImageSection(
              image: image,
              isWishlisted: isWishlisted,
              cleanItem: {
                "title": widget.product["title"],
                "price": widget.product["price"],
                "image": widget.product["image"],
                "desc": widget.product["desc"],
              },
              onWishlistChanged: (value) {
                if (mounted) setState(() => isWishlisted = value);
              },
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: textWhite,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ProductPriceSection(price: price, oldPrice: oldPrice),
                  const SizedBox(height: 24),

                  const Text(
                    "Description",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: goldAccent,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    desc,
                    style: TextStyle(color: textMuted, height: 1.5),
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    "Select Size",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: goldAccent,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizeSelectorWidget(
                    sizes: sizes,
                    selectedSize: selectedSize,
                    onSizeSelected: (size) {
                      setState(() => selectedSize = size);
                    },
                  ),
                  const SizedBox(height: 24),

                  const Text(
                    "Features",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: goldAccent,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  FeaturesWidget(features: features),
                  const SizedBox(height: 80), 
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addToCart() async {
    final cartItem = {
      "id": "${widget.product['title']}_${selectedSize}", 
      "title": widget.product["title"],
      "price": widget.product["price"],
      "image": widget.product["image"],
      "size": selectedSize,
      "desc": widget.product["desc"], 
    };

    try {
      await CartData.addToCart(cartItem);

      widget.onCartChanged?.call();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("${widget.product["title"]} ($selectedSize) added to cart!"),
            backgroundColor: accentRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to add to cart"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}