import 'package:flutter/material.dart';
import 'package:halamadrid/view/order_data.dart';

class AdminPayments extends StatefulWidget {
  const AdminPayments({super.key});

  @override
  State<AdminPayments> createState() => _AdminPaymentsState();
}

class _AdminPaymentsState extends State<AdminPayments> {
  List<Map<String, dynamic>> payments      = [];
  String selectedFilter = "All";
  bool   isLoading      = true;

  double totalCollected = 0;
  double totalPending   = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => isLoading = true);
    final orders = await OrderData.getAllOrders();

    double collected = 0;
    double pending   = 0;

    final mapped = orders.map((o) {
      final amount = (num.tryParse(o["total"]?.toString() ?? "0") ?? 0).toDouble();
      final pStatus = o["paymentStatus"]?.toString() ?? 
          ((o["paymentMethod"] == "COD") ? "Pending" : "Paid");

      if (pStatus == "Paid") {
        collected += amount;
      } else {
        pending += amount;
      }

      String dateStr = "";
      try {
        final d = DateTime.parse(o["date"] ?? "");
        dateStr = "${d.day}/${d.month}/${d.year}";
      } catch (_) {
        dateStr = o["date"]?.toString().substring(0, 10) ?? "";
      }

      return {
        "id"            : o["orderId"] ?? "RM#0000",
        "customer"      : o["customerName"] ?? "Customer",
        "method"        : o["paymentMethod"] ?? "UPI",
        "amount"        : amount,
        "amountStr"     : "₹${amount.toStringAsFixed(0)}",
        "date"          : dateStr,
        "paymentStatus" : pStatus,
        "orderStatus"   : o["status"] ?? "Processing",
      };
    }).toList();

    setState(() {
      payments      = mapped;
      totalCollected = collected;
      totalPending   = pending;
      isLoading      = false;
    });
  }

  List<Map<String, dynamic>> get filtered {
    if (selectedFilter == "All") return payments;
    return payments.where((p) => p["paymentStatus"] == selectedFilter).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _summaryCard("Collected", "₹${totalCollected.toStringAsFixed(0)}", Colors.green),
              const SizedBox(width: 12),
              _summaryCard("COD Pending", "₹${totalPending.toStringAsFixed(0)}", Colors.orange),
            ],
          ),
        ),

        Container(
          color: const Color(0xFF1A1A1A),
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: ["All", "Paid", "Pending"]
                  .map((f) => _chip(f, selectedFilter == f))
                  .toList(),
            ),
          ),
        ),

        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)))
              : filtered.isEmpty
                  ? const Center(child: Text("No payments found", style: TextStyle(color: Colors.white70)))
                  : RefreshIndicator(
                      color: const Color(0xFFD4AF37),
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) => _paymentCard(filtered[i]),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _summaryCard(String label, String value, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: color.withOpacity(0.8), fontSize: 12)),
              const SizedBox(height: 4),
              Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      );

  Widget _chip(String label, bool active) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: GestureDetector(
          onTap: () => setState(() => selectedFilter = label),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: active ? const Color(0xFFD4AF37) : const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: active ? Colors.black : Colors.white,
                fontWeight: active ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      );

  Widget _paymentCard(Map<String, dynamic> p) {
    final isPaid      = p["paymentStatus"] == "Paid";
    final statusColor = isPaid ? Colors.green : Colors.orange;

    IconData methodIcon = Icons.account_balance_wallet;
    if (p["method"] == "Card")            methodIcon = Icons.credit_card;
    if (p["method"] == "Cash on Delivery" || p["method"] == "COD") methodIcon = Icons.local_shipping_outlined;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(p["id"], style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              Text(p["date"], style: const TextStyle(color: Colors.white54, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 6),
          Text(p["customer"], style: const TextStyle(color: Colors.white, fontSize: 15)),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(methodIcon, color: const Color(0xFFD4AF37), size: 16),
              const SizedBox(width: 6),
              Text(p["method"], style: const TextStyle(color: Colors.white70, fontSize: 13)),
              const Spacer(),
              Text(
                p["amountStr"],
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 18),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  p["paymentStatus"],
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}