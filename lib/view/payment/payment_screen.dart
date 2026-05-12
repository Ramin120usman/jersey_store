import 'package:flutter/material.dart';
import 'package:halamadrid/view/cart/cart_data.dart';
import 'package:halamadrid/view/order_data.dart';
import 'package:halamadrid/view/order_success_screen.dart';
import 'package:halamadrid/view/payment/widgets/card_fields_widget.dart';
import 'package:halamadrid/view/payment/widgets/payment_option_widget.dart';
import 'package:halamadrid/view/payment/widgets/summary_row_widget.dart';
import 'package:halamadrid/view/payment/widgets/upi_field_widget.dart';
import 'package:halamadrid/view/user_data.dart';

class PaymentScreen extends StatefulWidget {
  final Map<String, String> deliveryAddress;

  const PaymentScreen({
    super.key,
    required this.deliveryAddress,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String selectedPayment = "UPI";

  final _formKey            = GlobalKey<FormState>();
  final _upiController      = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _cardNameController  = TextEditingController();
  final _expiryController    = TextEditingController();
  final _cvvController       = TextEditingController();

  static const Color bgDark     = Color(0xFF0A0A0A);
  static const Color cardDark   = Color(0xFF1C1C1E);
  static const Color accentRed  = Color(0xFFE30613);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite  = Colors.white;
  static const Color textMuted  = Color(0xFFB0B0B0);

  Future<num> getSubtotal() async {
    final items = await CartData.getCartItems();
    num sum = 0;
    for (var item in items) {
      final price = num.tryParse(item["price"].toString()) ?? 0;
      final qty   = item['quantity'] ?? 1;
      sum += price * qty;
    }
    return sum;
  }

  @override
  void dispose() {
    _upiController.dispose();
    _cardNumberController.dispose();
    _cardNameController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: goldAccent),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Payment",
          style: TextStyle(color: textWhite, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "SELECT PAYMENT METHOD",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: goldAccent,
                ),
              ),
              const SizedBox(height: 12),

              PaymentOptionWidget(
                title: "UPI",
                subtitle: "Pay using UPI ID",
                icon: const Icon(Icons.account_balance_wallet, color: goldAccent),
                isSelected: selectedPayment == "UPI",
                onTap: () => setState(() => selectedPayment = "UPI"),
              ),
              const SizedBox(height: 10),

              PaymentOptionWidget(
                title: "Credit/Debit Card",
                subtitle: "Pay securely using card",
                icon: const Icon(Icons.credit_card, color: goldAccent),
                isSelected: selectedPayment == "Card",
                onTap: () => setState(() => selectedPayment = "Card"),
              ),
              const SizedBox(height: 10),

              PaymentOptionWidget(
                title: "Cash on Delivery",
                subtitle: "Pay after delivery",
                icon: const Icon(Icons.local_shipping_outlined, color: goldAccent),
                isSelected: selectedPayment == "COD",
                onTap: () => setState(() => selectedPayment = "COD"),
              ),
              const SizedBox(height: 20),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: selectedPayment == "UPI"
                    ? UpiFieldWidget(
                        controller: _upiController,
                        selectedPayment: selectedPayment,
                      )
                    : selectedPayment == "Card"
                        ? CardFieldsWidget(
                            cardNumberController: _cardNumberController,
                            cardNameController: _cardNameController,
                            expiryController: _expiryController,
                            cvvController: _cvvController,
                            selectedPayment: selectedPayment,
                          )
                        : const SizedBox(),
              ),
              const SizedBox(height: 30),

              FutureBuilder<num>(
                future: getSubtotal(),
                builder: (context, snapshot) {
                  final subtotal = snapshot.data ?? 0;
                  final delivery = selectedPayment == "COD" ? 0.0 : 149.0;
                  final tax      = (subtotal * 0.05).round();
                  final total    = subtotal + delivery + tax;

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardDark,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "ORDER SUMMARY",
                          style: TextStyle(
                            color: goldAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SummaryRowWidget(
                          label: "Subtotal",
                          value: "₹${subtotal.toStringAsFixed(0)}",
                        ),
                        SummaryRowWidget(
                          label: "Delivery",
                          value: "₹${delivery.toStringAsFixed(0)}",
                        ),
                        SummaryRowWidget(
                          label: "Tax",
                          value: "₹$tax",
                        ),
                        const Divider(color: Colors.white24, height: 28),
                        SummaryRowWidget(
                          label: "Total Amount",
                          value: "₹${total.toStringAsFixed(0)}",
                          isBold: true,
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 40),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentRed,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30)),
                ),
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;

                  final orderedItems = await CartData.getCartItems();
                  final subtotal     = await getSubtotal();
                  final delivery     = selectedPayment == "COD" ? 0.0 : 149.0;
                  final tax          = (subtotal * 0.05).round();
                  final totalAmount  = subtotal + delivery + tax;

                  final userData  = await UserData.getAllData();
                  final userEmail = userData["email"] ?? "";
                  final userName  = userData["name"] ?? widget.deliveryAddress['name'] ?? "Customer";

                  final orderId = "RM${DateTime.now().millisecondsSinceEpoch}";

                  final orderData = {
                    "orderId"      : orderId,
                    "customerName" : widget.deliveryAddress['name'] ?? userName,
                    "email"        : userEmail,
                    "phone"        : widget.deliveryAddress['phone'] ?? "",
                    "items"        : orderedItems,
                    "total"        : totalAmount.toStringAsFixed(0),
                    "date"         : DateTime.now().toIso8601String(),
                    "status"       : "Order Placed",
                    "paymentMethod": selectedPayment,
                    "address"      : {
                      "name"   : widget.deliveryAddress['name'] ?? "",
                      "phone"  : widget.deliveryAddress['phone'] ?? "",
                      "address": widget.deliveryAddress['address'] ?? "",
                      "city"   : widget.deliveryAddress['city'] ?? "",
                      "zip"    : widget.deliveryAddress['zip'] ?? "",
                    },
                  };

                  await OrderData.addOrder(orderData);

                  await CartData.clearCart();

                  if (!mounted) return;

                  final addressWithOrderId = Map<String, String>.from(widget.deliveryAddress)
                    ..['orderId'] = orderId;

                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OrderSuccessScreen(
                        orderedItems   : orderedItems,
                        deliveryAddress: addressWithOrderId,
                        totalAmount    : totalAmount.toDouble(),
                      ),
                    ),
                  );
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock, color: textWhite),
                    SizedBox(width: 8),
                    Text(
                      "Pay Now →",
                      style: TextStyle(
                        color: textWhite,
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              const Center(
                child: Text(
                  "SECURED BY 256 BIT SSL ENCRYPTION",
                  style: TextStyle(color: textMuted, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}