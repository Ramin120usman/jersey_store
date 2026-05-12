import 'package:flutter/material.dart';
import 'package:halamadrid/view/whishlist/wishlist_data.dart';

class ProductImageSection extends StatelessWidget {
  final String image;
  final bool isWishlisted;
  final Map<String, dynamic> cleanItem;
  final Function(bool) onWishlistChanged;

  const ProductImageSection({
    super.key,
    required this.image,
    required this.isWishlisted,
    required this.cleanItem,
    required this.onWishlistChanged,
  });

  static const Color cardDark =
      Color(0xFF1C1C1E);

  static const Color accentRed =
      Color(0xFFE30613);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          color: cardDark,
          padding:
              const EdgeInsets.symmetric(
            vertical: 24,
          ),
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
              bool willBeWishlisted =
                  !isWishlisted;

              if (willBeWishlisted) {
                await WishlistData
                    .addToWishlist(
                  cleanItem,
                );
              } else {
                await WishlistData
                    .removeFromWishlist(
                  cleanItem,
                );
              }

              onWishlistChanged(
                willBeWishlisted,
              );

              ScaffoldMessenger.of(context)
                  .showSnackBar(
                SnackBar(
                  content: Text(
                    willBeWishlisted
                        ? "Added to Wishlist ❤️"
                        : "Removed from Wishlist ❌",
                  ),
                  backgroundColor:
                      accentRed,
                ),
              );
            },
            child: Container(
              padding:
                  const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cardDark,
                shape: BoxShape.circle,
              ),
              child: Icon(
                isWishlisted
                    ? Icons.favorite
                    : Icons
                        .favorite_border,
                color: accentRed,
              ),
            ),
          ),
        ),
      ],
    );
  }
}