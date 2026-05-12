import 'package:flutter/material.dart';

class CardFieldsWidget extends StatelessWidget {
  final TextEditingController cardNumberController;
  final TextEditingController cardNameController;
  final TextEditingController expiryController;
  final TextEditingController cvvController;
  final String selectedPayment;

  const CardFieldsWidget({
    super.key,
    required this.cardNumberController,
    required this.cardNameController,
    required this.expiryController,
    required this.cvvController,
    required this.selectedPayment,
  });

  static const Color bgDark = Color(0xFF0A0A0A);
  static const Color cardDark = Color(0xFF1C1C1E);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite = Colors.white;
  static const Color textMuted = Color(0xFFB0B0B0);

  @override
  Widget build(BuildContext context) {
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
            controller: cardNumberController,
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
            controller: cardNameController,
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
                      expiryController,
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
                  controller: cvvController,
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
}