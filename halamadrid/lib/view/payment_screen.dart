import 'package:flutter/material.dart';
import 'package:halamadrid/view/cart/cart_data.dart';
import 'package:halamadrid/view/order_success_screen.dart';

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

  final _formKey = GlobalKey<FormState>();

  final _upiController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _cardNameController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  static const Color bgDark = Color(0xFF0A0A0A);
  static const Color cardDark = Color(0xFF1C1C1E);
  static const Color accentRed = Color(0xFFE30613);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite = Colors.white;
  static const Color textMuted = Color(0xFFB0B0B0);

  Future<num> getSubtotal() async {
    final items = await CartData.getCartItems();

    num sum = 0;

    for (var item in items) {
      final price = num.tryParse(item["price"].toString()) ?? 0;
      final qty = item['quantity'] ?? 1;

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
          icon: const Icon(
            Icons.arrow_back_ios,
            color: goldAccent,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Payment",
          style: TextStyle(
            color: textWhite,
            fontWeight: FontWeight.bold,
          ),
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

              _buildPaymentOption(
                title: "UPI",
                subtitle: "Pay using UPI ID",
                icon: const Icon(
                  Icons.account_balance_wallet,
                  color: goldAccent,
                ),
                isSelected: selectedPayment == "UPI",
                onTap: () {
                  setState(() {
                    selectedPayment = "UPI";
                  });
                },
              ),

              const SizedBox(height: 10),

              _buildPaymentOption(
                title: "Credit/Debit Card",
                subtitle: "Pay securely using card",
                icon: const Icon(
                  Icons.credit_card,
                  color: goldAccent,
                ),
                isSelected: selectedPayment == "Card",
                onTap: () {
                  setState(() {
                    selectedPayment = "Card";
                  });
                },
              ),

              const SizedBox(height: 10),

              _buildPaymentOption(
                title: "Cash on Delivery",
                subtitle: "Pay after delivery",
                icon: const Icon(
                  Icons.local_shipping_outlined,
                  color: goldAccent,
                ),
                isSelected: selectedPayment == "COD",
                onTap: () {
                  setState(() {
                    selectedPayment = "COD";
                  });
                },
              ),

              const SizedBox(height: 20),

              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),

                child: selectedPayment == "UPI"
                    ? _buildUpiField()
                    : selectedPayment == "Card"
                        ? _buildCardFields()
                        : const SizedBox(),
              ),

              const SizedBox(height: 30),

              FutureBuilder<num>(
                future: getSubtotal(),

                builder: (context, snapshot) {
                  final subtotal = snapshot.data ?? 0;

                  final delivery =
                      selectedPayment == "COD"
                          ? 0.0
                          : 149.0;

                  final tax =
                      (subtotal * 0.05).round();

                  final total =
                      subtotal + delivery + tax;

                  return Container(
                    padding: const EdgeInsets.all(16),

                    decoration: BoxDecoration(
                      color: cardDark,
                      borderRadius:
                          BorderRadius.circular(16),
                    ),

                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children: [
                        const Text(
                          "ORDER SUMMARY",
                          style: TextStyle(
                            color: goldAccent,
                            fontWeight:
                                FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),

                        const SizedBox(height: 16),

                        _buildSummaryRow(
                          "Subtotal",
                          "₹${subtotal.toStringAsFixed(0)}",
                        ),

                        _buildSummaryRow(
                          "Delivery",
                          "₹${delivery.toStringAsFixed(0)}",
                        ),

                        _buildSummaryRow(
                          "Tax",
                          "₹$tax",
                        ),

                        const Divider(
                          color: Colors.white24,
                          height: 28,
                        ),

                        _buildSummaryRow(
                          "Total Amount",
                          "₹${total.toStringAsFixed(0)}",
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
                  minimumSize: const Size(
                    double.infinity,
                    56,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(30),
                  ),
                ),

                onPressed: () async {
                  if (_formKey.currentState!
                      .validate()) {
                    final orderedItems =
                        await CartData.getCartItems();

                    await CartData.clearCart();

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            OrderSuccessScreen(
                          orderedItems:
                              orderedItems,
                          deliveryAddress:
                              widget
                                  .deliveryAddress,
                        ),
                      ),
                    );
                  }
                },

                child: const Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lock,
                      color: textWhite,
                    ),

                    SizedBox(width: 8),

                    Text(
                      "Pay Now →",
                      style: TextStyle(
                        color: textWhite,
                        fontWeight:
                            FontWeight.bold,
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
                  style: TextStyle(
                    color: textMuted,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String subtitle,
    required Widget icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: cardDark,
          borderRadius:
              BorderRadius.circular(16),

          border: Border.all(
            color: isSelected
                ? goldAccent
                : Colors.white24,
            width: isSelected ? 2 : 1,
          ),
        ),

        child: Row(
          children: [
            icon,

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: textWhite,
                      fontWeight:
                          FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: textMuted,
                        fontSize: 13,
                      ),
                    ),
                ],
              ),
            ),

            Icon(
              isSelected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: isSelected
                  ? goldAccent
                  : textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpiField() {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: cardDark,
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white24,
        ),
      ),

      child: TextFormField(
        controller: _upiController,

        style:
            const TextStyle(color: textWhite),

        validator: (value) {
          if (selectedPayment != "UPI") {
            return null;
          }

          if (value == null ||
              value.trim().isEmpty) {
            return "UPI ID is required";
          }

          if (!value.contains('@')) {
            return "Enter valid UPI ID";
          }

          return null;
        },

        decoration: InputDecoration(
          hintText: "yourname@upi",
          hintStyle:
              const TextStyle(color: textMuted),

          prefixIcon: const Icon(
            Icons.account_balance_wallet,
            color: goldAccent,
          ),

          filled: true,
          fillColor: bgDark,

          enabledBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: Colors.white24,
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius:
                BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: goldAccent,
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardFields() {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: cardDark,
        borderRadius:
            BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white24,
        ),
      ),

      child: Column(
        children: [
          TextFormField(
            controller: _cardNumberController,
            keyboardType: TextInputType.number,

            style: const TextStyle(
              color: textWhite,
            ),

            validator: (value) {
              if (selectedPayment != "Card") {
                return null;
              }

              if (value == null ||
                  value.trim().isEmpty) {
                return "Card number required";
              }

              return null;
            },

            decoration: InputDecoration(
              labelText: "Card Number",
              labelStyle: const TextStyle(
                color: textMuted,
              ),

              hintText:
                  "1234 5678 9012 3456",

              hintStyle: const TextStyle(
                color: textMuted,
              ),

              prefixIcon: const Icon(
                Icons.credit_card,
                color: goldAccent,
              ),

              filled: true,
              fillColor: bgDark,

              enabledBorder:
                  OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(12),
                borderSide:
                    const BorderSide(
                  color: Colors.white24,
                ),
              ),

              focusedBorder:
                  OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(12),
                borderSide:
                    const BorderSide(
                  color: goldAccent,
                  width: 2,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          TextFormField(
            controller: _cardNameController,

            style: const TextStyle(
              color: textWhite,
            ),

            validator: (value) {
              if (selectedPayment != "Card") {
                return null;
              }

              if (value == null ||
                  value.trim().isEmpty) {
                return "Card holder name required";
              }

              return null;
            },

            decoration: InputDecoration(
              labelText: "Card Holder Name",
              labelStyle: const TextStyle(
                color: textMuted,
              ),

              hintText: "John Doe",

              hintStyle: const TextStyle(
                color: textMuted,
              ),

              prefixIcon: const Icon(
                Icons.person,
                color: goldAccent,
              ),

              filled: true,
              fillColor: bgDark,

              enabledBorder:
                  OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(12),
                borderSide:
                    const BorderSide(
                  color: Colors.white24,
                ),
              ),

              focusedBorder:
                  OutlineInputBorder(
                borderRadius:
                    BorderRadius.circular(12),
                borderSide:
                    const BorderSide(
                  color: goldAccent,
                  width: 2,
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller:
                      _expiryController,

                  keyboardType:
                      TextInputType.datetime,

                  style: const TextStyle(
                    color: textWhite,
                  ),

                  validator: (value) {
                    if (selectedPayment !=
                        "Card") {
                      return null;
                    }

                    if (value == null ||
                        value.trim().isEmpty) {
                      return "Required";
                    }

                    return null;
                  },

                  decoration: InputDecoration(
                    labelText: "MM/YY",

                    labelStyle:
                        const TextStyle(
                      color: textMuted,
                    ),

                    prefixIcon: const Icon(
                      Icons.calendar_month,
                      color: goldAccent,
                    ),

                    filled: true,
                    fillColor: bgDark,

                    enabledBorder:
                        OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(
                        12,
                      ),
                      borderSide:
                          const BorderSide(
                        color:
                            Colors.white24,
                      ),
                    ),

                    focusedBorder:
                        OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(
                        12,
                      ),
                      borderSide:
                          const BorderSide(
                        color: goldAccent,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: TextFormField(
                  controller: _cvvController,

                  keyboardType:
                      TextInputType.number,

                  obscureText: true,

                  style: const TextStyle(
                    color: textWhite,
                  ),

                  validator: (value) {
                    if (selectedPayment !=
                        "Card") {
                      return null;
                    }

                    if (value == null ||
                        value.trim().isEmpty) {
                      return "Required";
                    }

                    return null;
                  },

                  decoration: InputDecoration(
                    labelText: "CVV",

                    labelStyle:
                        const TextStyle(
                      color: textMuted,
                    ),

                    prefixIcon: const Icon(
                      Icons.lock,
                      color: goldAccent,
                    ),

                    filled: true,
                    fillColor: bgDark,

                    enabledBorder:
                        OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(
                        12,
                      ),
                      borderSide:
                          const BorderSide(
                        color:
                            Colors.white24,
                      ),
                    ),

                    focusedBorder:
                        OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(
                        12,
                      ),
                      borderSide:
                          const BorderSide(
                        color: goldAccent,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 4,
      ),

      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,

        children: [
          Text(
            label,
            style: const TextStyle(
              color: textMuted,
              fontSize: 16,
            ),
          ),

          Text(
            value,
            style: TextStyle(
              color: isBold
                  ? goldAccent
                  : textWhite,

              fontWeight: isBold
                  ? FontWeight.bold
                  : FontWeight.normal,

              fontSize: isBold ? 18 : 16,
            ),
          ),
        ],
      ),
    );
  }
}