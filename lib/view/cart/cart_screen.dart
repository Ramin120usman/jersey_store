
import 'package:flutter/material.dart';
import 'package:halamadrid/view/cart/cart_data.dart';
import 'package:halamadrid/view/cart/cart_constants.dart';
import 'package:halamadrid/view/cart/widgets/cart_item_card.dart';
import 'package:halamadrid/view/cart/widgets/cart_summary.dart';
import 'package:halamadrid/view/cart/widgets/empty_cart_widget.dart';
import 'package:halamadrid/view/checkout_screen.dart';

class CartScreen extends StatefulWidget {
  final VoidCallback? onCartChanged;

  const CartScreen({super.key, this.onCartChanged});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> with WidgetsBindingObserver {
  List<Map<String, dynamic>> cartItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _setupCartListener();
  }

  void _setupCartListener() {
    _loadCart();

    CartData.cartNotifier.addListener(_onCartChanged);
  }

  void _onCartChanged() {
    if (mounted) {
      setState(() {
        cartItems = List.from(CartData.cartNotifier.value);
        isLoading = false;
      });
    }
  }

  Future<void> _loadCart() async {
    setState(() => isLoading = true);
    try {
      final items = await CartData.getCartItems();
      if (mounted) {
        setState(() {
          cartItems = items;
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  void dispose() {
    CartData.cartNotifier.removeListener(_onCartChanged);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadCart();
    }
  }

  Future<void> updateQuantity(int index, int change) async {
    if (index < 0 || index >= cartItems.length) return;

    final currentQty = cartItems[index]['quantity'] ?? 1;
    final newQty = currentQty + change;

    if (newQty < 1) {
      await removeItem(index);
      return;
    }

    await CartData.updateQuantity(index, newQty);
    widget.onCartChanged?.call();
  }

  // Remove Item
  Future<void> removeItem(int index) async {
    await CartData.removeFromCart(index);
    widget.onCartChanged?.call();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Item removed from cart")),
      );
    }
  }

  num get subtotal {
    return cartItems.fold(0, (sum, item) {
      final price = num.tryParse(item["price"].toString()) ?? 0;
      final qty = item['quantity'] ?? 1;
      return sum + (price * qty);
    });
  }

  num get tax => (subtotal * 0.05).round();
  num get total => subtotal + tax;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 380;

    return Scaffold(
      backgroundColor: bgBlack,
      appBar: AppBar(
        backgroundColor: cardDark,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: accentRed),
        ),
        title: RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: "REAL\n",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
              ),
              TextSpan(
                text: "MADRID",
                style: TextStyle(color: accentGold, fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: accentRed.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accentRed.withOpacity(0.5), width: 1),
                ),
                child: Text(
                  "My Cart (${cartItems.length})",
                  style: const TextStyle(color: accentGold, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: accentRed))
          : cartItems.isEmpty
              ? const EmptyCartWidget()
              : SingleChildScrollView(
                  padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                  child: Column(
                    children: [
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: cartItems.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: CartItemCard(
                              item: cartItems[index],
                              index: index,
                              screenWidth: screenWidth,
                              updateQuantity: updateQuantity,
                              removeItem: removeItem,
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      CartSummary(subtotal: subtotal, tax: tax, total: total),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accentRed,
                          minimumSize: const Size(double.infinity, 56),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          elevation: 4,
                          shadowColor: accentRed.withOpacity(0.5),
                        ),
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const CheckoutScreen()));
                        },
                        child: const Text(
                          "Proceed to Checkout",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "Secure checkout powered by SSL encryption",
                        style: TextStyle(fontSize: 12, color: Colors.white30),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
    );
  }
}