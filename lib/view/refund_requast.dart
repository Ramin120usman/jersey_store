import 'package:flutter/material.dart';
import 'package:halamadrid/view/refund_data.dart';
import 'package:halamadrid/view/order_data.dart';
import 'package:halamadrid/view/user_data.dart';

class RefundRequestScreen extends StatefulWidget {
  const RefundRequestScreen({super.key});

  @override
  State<RefundRequestScreen> createState() => _RefundRequestScreenState();
}

class _RefundRequestScreenState extends State<RefundRequestScreen> {
  static const Color bgDark     = Color(0xFF0A0A0A);
  static const Color cardDark   = Color(0xFF1C1C1E);
  static const Color accentRed  = Color(0xFFE30613);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite  = Colors.white;
  static const Color textMuted  = Color(0xFFB0B0B0);

  final _formKey        = GlobalKey<FormState>();
  final _descController = TextEditingController();

  String? selectedOrderId;
  String? selectedReason;
  String  selectedAmount = "0";
  bool    isSubmitting   = false;

  List<Map<String, dynamic>> userOrders     = [];
  List<Map<String, dynamic>> userRefunds    = [];
  bool                        isLoading     = true;
  Map<String, String>         userData      = {};

  final List<String> reasons = [
    "Wrong item received",
    "Damaged / defective product",
    "Item not delivered",
    "Size does not fit",
    "Changed my mind",
    "Duplicate order",
    "Other",
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => isLoading = true);

    try {
      userData = await UserData.getAllData();
      final email = userData["email"]?.toString().trim() ?? "";

      if (email.isNotEmpty) {
        userOrders  = await OrderData.getUserOrders(email);
        userRefunds = await RefundData.getRequestsForUser(email);
      } else {
        userOrders = [];
        userRefunds = [];
      }
    } catch (e) {
      print("Error loading refund data: $e");
      if (mounted) {
        _showSnack("Failed to load data. Please try again.", Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedOrderId == null) {
      _showSnack("Please select an order", Colors.orange);
      return;
    }
    if (selectedReason == null) {
      _showSnack("Please select a reason", Colors.orange);
      return;
    }

    setState(() => isSubmitting = true);

    try {
      await RefundData.submitRequest(
        orderId: selectedOrderId!,
        customerName: userData["name"] ?? "Customer",
        email: userData["email"] ?? "",
        reason: selectedReason!,
        description: _descController.text.trim(),
        amount: selectedAmount,
      );

      if (mounted) {
        _showSuccessDialog();
      }

      await _load();
    } catch (e) {
      print("Submit error: $e");
      if (mounted) {
        _showSnack("Failed to submit request. Please try again.", Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: Colors.green, size: 48),
            ),
            const SizedBox(height: 16),
            const Text("Request Submitted!",
                style: TextStyle(
                    color: textWhite, fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            const Text(
              "Your refund request has been sent to the admin. You'll be notified once it's reviewed.",
              textAlign: TextAlign.center,
              style: TextStyle(color: textMuted, height: 1.5),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: goldAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                setState(() {
                  selectedOrderId = null;
                  selectedReason = null;
                  selectedAmount = "0";
                  _descController.clear();
                });
              },
              child: const Text("OK",
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: color),
    );
  }

  String _formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return "";
    try {
      final d = DateTime.parse(iso);
      const m = ["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
      return "${d.day} ${m[d.month]} ${d.year}";
    } catch (_) {
      return iso.substring(0, 10);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: goldAccent),
        title: const Text("Refund Request",
            style: TextStyle(color: textWhite, fontWeight: FontWeight.bold)),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: goldAccent))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: goldAccent.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: goldAccent.withOpacity(0.3)),
                    ),
                    child: const Row(children: [
                      Icon(Icons.info_outline, color: goldAccent, size: 20),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          "Refund requests are reviewed within 3–5 business days. Only delivered or cancelled orders are eligible.",
                          style: TextStyle(color: goldAccent, fontSize: 12, height: 1.5),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 24),

                  const Text("New Refund Request",
                      style: TextStyle(
                          color: textWhite,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),

                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Select Order",
                            style: TextStyle(color: goldAccent, fontSize: 13,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),

                        userOrders.isEmpty
                            ? Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: cardDark,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  "No orders found. Place an order first.",
                                  style: TextStyle(color: textMuted),
                                ),
                              )
                            : Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 4),
                                decoration: BoxDecoration(
                                  color: cardDark,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.white12),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: selectedOrderId,
                                    isExpanded: true,
                                    dropdownColor: cardDark,
                                    hint: const Text("Choose an order",
                                        style: TextStyle(color: textMuted)),
                                    style: const TextStyle(color: textWhite),
                                    icon: const Icon(Icons.expand_more, color: goldAccent),
                                    items: userOrders.map((o) {
                                      final id = o["orderId"]?.toString() ?? "";
                                      final total = o["total"]?.toString() ?? "0";
                                      final status = o["status"]?.toString() ?? "";
                                      return DropdownMenuItem<String>(
                                        value: id,
                                        child: Text(
                                          "$id  •  ₹$total  •  $status",
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      setState(() => selectedOrderId = val);
                                      final o = userOrders.firstWhere(
                                        (o) => o["orderId"] == val,
                                        orElse: () => {},
                                      );
                                      setState(() => selectedAmount = o["total"]?.toString() ?? "0");
                                    },
                                  ),
                                ),
                              ),

                        const SizedBox(height: 16),

                        const Text("Reason for Refund",
                            style: TextStyle(color: goldAccent, fontSize: 13,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          decoration: BoxDecoration(
                            color: cardDark,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.white12),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: selectedReason,
                              isExpanded: true,
                              dropdownColor: cardDark,
                              hint: const Text("Select a reason", style: TextStyle(color: textMuted)),
                              style: const TextStyle(color: textWhite),
                              icon: const Icon(Icons.expand_more, color: goldAccent),
                              items: reasons.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
                              onChanged: (val) => setState(() => selectedReason = val),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        const Text("Additional Details (optional)",
                            style: TextStyle(color: goldAccent, fontSize: 13,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _descController,
                          maxLines: 4,
                          style: const TextStyle(color: textWhite),
                          decoration: InputDecoration(
                            hintText: "Describe your issue in detail…",
                            hintStyle: const TextStyle(color: textMuted),
                            filled: true,
                            fillColor: cardDark,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        if (selectedAmount != "0")
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.green.withOpacity(0.3)),
                            ),
                            child: Row(children: [
                              const Icon(Icons.currency_rupee, color: Colors.green, size: 16),
                              const SizedBox(width: 6),
                              Text("Refund amount: ₹$selectedAmount",
                                  style: const TextStyle(
                                      color: Colors.green,
                                      fontWeight: FontWeight.bold)),
                            ]),
                          ),

                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: accentRed,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: isSubmitting || userOrders.isEmpty
                                ? null
                                : _submit,
                            child: isSubmitting
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                        color: Colors.white, strokeWidth: 2.5))
                                : const Text("Submit Refund Request",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15)),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  if (userRefunds.isNotEmpty) ...[
                    const Text("My Refund Requests",
                        style: TextStyle(
                            color: textWhite,
                            fontSize: 18,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...userRefunds.map((r) => _refundCard(r)),
                  ],

                  const SizedBox(height: 40),
                ],
              ),
            ),
    );
  }

  Widget _refundCard(Map<String, dynamic> r) {
    final status = r["status"]?.toString() ?? "Pending";
    Color statusColor = Colors.orange;
    if (status == "Accepted") statusColor = Colors.green;
    if (status == "Declined") statusColor = Colors.red;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: statusColor.withOpacity(0.25)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(r["orderId"]?.toString() ?? "",
                style: const TextStyle(color: textWhite, fontWeight: FontWeight.bold)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(status,
                  style: TextStyle(
                      color: statusColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(r["reason"]?.toString() ?? "",
            style: const TextStyle(color: textMuted, fontSize: 13)),
        if (r["description"]?.toString().isNotEmpty ?? false)
          Text(r["description"].toString(),
              style: const TextStyle(color: Colors.white38, fontSize: 12)),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("₹${r['amount'] ?? '0'}",
                style: const TextStyle(color: goldAccent, fontWeight: FontWeight.bold)),
            Text(_formatDate(r["date"]?.toString()),
                style: const TextStyle(color: Colors.white38, fontSize: 12)),
          ],
        ),
        if (status == "Accepted") ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              "✅ Your refund has been approved. Amount will be credited within 5–7 business days.",
              style: TextStyle(color: Colors.green, fontSize: 12, height: 1.4),
            ),
          ),
        ],
        if (status == "Declined") ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              "❌ Your refund request was declined. Contact support for more info.",
              style: TextStyle(color: Colors.red, fontSize: 12, height: 1.4),
            ),
          ),
        ],
      ]),
    );
  }
}