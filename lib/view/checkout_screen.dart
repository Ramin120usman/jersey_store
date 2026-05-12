
import 'package:flutter/material.dart';
import 'package:halamadrid/view/cart/cart_data.dart';
import 'package:halamadrid/view/payment/payment_screen.dart';



class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String selectedDelivery = "Standard";
  double deliveryFee = 0.0;

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController(text: "");
  final _phoneController = TextEditingController(text: "");
  final _addressController = TextEditingController(text: "");
  final _cityController = TextEditingController(text: "");
  final _zipController = TextEditingController(text: "");

  static const Color bgDark = Color(0xFF0A0A0A);
  static const Color cardDark = Color(0xFF1C1C1E);
  static const Color accentRed = Color(0xFFE30613);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite = Colors.white;
  static const Color textMuted = Color(0xFFB0B0B0);

  Future<List<Map<String, dynamic>>> getCartItems() async {
    return await CartData.getCartItems();
  }

  Future<num> getSubtotal() async {
    final items = await getCartItems();
    return items.fold<num>(0, (num sum, item) {
      final price = num.tryParse(item["price"].toString()) ?? 0;
      final qty = item['quantity'] as num? ?? 1;
      return sum + (price * qty);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _zipController.dispose();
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
          icon: const Icon(Icons.arrow_back_ios, color: goldAccent, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Checkout",
          style: TextStyle(color: textWhite, fontWeight: FontWeight.bold, fontSize: 20),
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
              Text(
                "Delivery Details",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: goldAccent),
              ),
              const SizedBox(height: 12),

              _buildTextField("FULL NAME", _nameController, validator: (value) {
                if (value == null || value.trim().isEmpty) return "Name is required";
                return null;
              }),

              const SizedBox(height: 12),
              _buildTextField("PHONE NUMBER", _phoneController, validator: (value) {
                if (value == null || value.trim().isEmpty) return "Phone number is required";
                if (!RegExp(r'^\+?[0-9]{10,13}$').hasMatch(value.replaceAll(' ', ''))) {
                  return "Enter valid phone number";
                }
                return null;
              }),

              const SizedBox(height: 12),
              _buildTextField("STREET ADDRESS", _addressController, validator: (value) {
                if (value == null || value.trim().isEmpty) return "Address is required";
                return null;
              }),

              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildTextField("CITY", _cityController, validator: (value) {
                      if (value == null || value.trim().isEmpty) return "City is required";
                      return null;
                    }),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField("ZIP CODE", _zipController, validator: (value) {
                      if (value == null || value.trim().isEmpty) return "ZIP code is required";
                      if (!RegExp(r'^\d{6}$').hasMatch(value.trim())) {
                        return "Enter valid 6-digit ZIP";
                      }
                      return null;
                    }),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              Text(
                "Delivery Options",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: goldAccent),
              ),
              const SizedBox(height: 12),

              _buildDeliveryOption(
                title: "Standard Delivery",
                subtitle: "3-5 business days",
                price: "FREE",
                isSelected: selectedDelivery == "Standard",
                onTap: () => setState(() {
                  selectedDelivery = "Standard";
                  deliveryFee = 0.0;
                }),
              ),

              const SizedBox(height: 12),

              _buildDeliveryOption(
                title: "Express Delivery",
                subtitle: "Next business day",
                price: "₹149",
                isSelected: selectedDelivery == "Express",
                onTap: () => setState(() {
                  selectedDelivery = "Express";
                  deliveryFee = 149.0;
                }),
              ),

              const SizedBox(height: 32),

              FutureBuilder<num>(
                future: getSubtotal(),
                builder: (context, snapshot) {
                  final subtotal = snapshot.data ?? 0;
                  final total = subtotal + deliveryFee;

                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: cardDark,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Order Summary",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: goldAccent),
                        ),
                        const SizedBox(height: 16),
                        _buildSummaryRow("Subtotal", "₹${subtotal.toStringAsFixed(0)}"),
                        _buildSummaryRow(
                          "Delivery",
                          deliveryFee == 0 ? "Free" : "₹${deliveryFee.toStringAsFixed(0)}",
                          valueColor: deliveryFee == 0 ? Colors.green : goldAccent,
                        ),
                        const Divider(height: 24, color: Colors.white24),
                        _buildSummaryRow(
                          "Total",
                          "₹${total.toStringAsFixed(0)}",
                          isBold: true,
                          fontSize: 19,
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
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 0,
                ),
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PaymentScreen(
                deliveryAddress: {
                "name": _nameController.text,
                "phone": _phoneController.text,
                "address": _addressController.text,
                "city": _cityController.text,
                "zip": _zipController.text,
               },
               ),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text("Please fill all fields correctly"),
                        backgroundColor: accentRed,
                      ),
                    );
                  }
                },
                child: const Text(
                  "PLACE ORDER →",
                  style: TextStyle(
                    color: textWhite,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {String? Function(String?)? validator}) {
    return Container(
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextFormField(
        controller: controller,
        validator: validator,
        style: const TextStyle(color: textWhite),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: textMuted, fontSize: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: cardDark,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildDeliveryOption({
    required String title,
    required String subtitle,
    required String price,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? goldAccent : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? goldAccent : textMuted,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: textWhite)),
                  Text(subtitle, style: TextStyle(color: textMuted, fontSize: 13)),
                ],
              ),
            ),
            Text(
              price,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: price == "FREE" ? Colors.green : goldAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value,
      {bool isBold = false, double fontSize = 16, Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: textWhite,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: valueColor ?? goldAccent,
            ),
          ),
        ],
      ),
    );
  }
}