import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'wishlist_viewmodel.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  final vm = WishlistViewModel();

  static const Color bgBlack    = Color(0xFF0D0D0D);
  static const Color accentRed  = Color(0xFFC0001A);
  static const Color accentGold = Color(0xFFC8A84B);
  static const Color cardDark   = Color(0xFF1A1A1A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgBlack,
      appBar: AppBar(
        backgroundColor: cardDark,
        elevation: 0,
        automaticallyImplyLeading: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: accentRed),
        ),
        title: Row(
          children: [
            Text(
              "Wishlist",
              style: GoogleFonts.dmSerifDisplay(
                fontSize: 24,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.favorite, color: accentRed, size: 18),
            const SizedBox(width: 6),
            if (!vm.isEmpty)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: accentRed,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  "${vm.items.length}",
                  style: GoogleFonts.dmSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ),
      body: vm.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: cardDark,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: accentRed.withOpacity(0.4), width: 1.5),
                    ),
                    child: const Icon(
                      Icons.favorite_border_rounded,
                      size: 52,
                      color: accentRed,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "No items here yet",
                    style: GoogleFonts.dmSans(
                      fontSize: 15,
                      color: Colors.white54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Add jerseys you love to your wishlist",
                    style: GoogleFonts.dmSans(
                      fontSize: 13,
                      color: Colors.white30,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.only(left: 20, bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 4,
                        height: 16,
                        decoration: BoxDecoration(
                          color: accentRed,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "SAVED ITEMS",
                        style: GoogleFonts.dmSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: accentGold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: vm.items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = vm.items[index];
                      return _WishlistCard(
                        item: item,
                        onDelete: () {
                          setState(() {
                            vm.removeItem(index);
                          });
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }
}

class _WishlistCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final VoidCallback onDelete;

  static const Color accentRed  = Color(0xFFC0001A);
  static const Color accentGold = Color(0xFFC8A84B);
  static const Color cardDark   = Color(0xFF1A1A1A);
  static const Color cardDark2  = Color(0xFF222222);

  const _WishlistCard({required this.item, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentRed.withOpacity(0.3), width: 1),
        boxShadow: [
          BoxShadow(
            color: accentRed.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 64,
              height: 64,
              color: cardDark2,
              child: Image.asset(
                item["image"],
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Center(
                  child: Icon(Icons.image_outlined,
                      color: Colors.white24, size: 28),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item["title"],
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  "₹${item["price"]}",
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: accentGold,
                  ),
                ),
              ],
            ),
          ),

          const Icon(Icons.favorite, color: accentRed, size: 14),
          const SizedBox(width: 10),

          GestureDetector(
            onTap: onDelete,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accentRed.withOpacity(0.15),
                shape: BoxShape.circle,
                border: Border.all(
                    color: accentRed.withOpacity(0.4), width: 1),
              ),
              child: const Icon(
                Icons.delete_outline_rounded,
                color: accentRed,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}