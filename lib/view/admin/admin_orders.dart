import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:halamadrid/view/order_data.dart';

class AdminOrders extends StatefulWidget {
  const AdminOrders({super.key});

  @override
  State<AdminOrders> createState() => _AdminOrdersState();
}

class _AdminOrdersState extends State<AdminOrders> {
  String selectedFilter = "All";

  List<Map<String, dynamic>> get filteredOrders {
    final allOrders = Hive.box('ordersBox').values
        .map((e) => Map<String, dynamic>.from(e))
        .toList()
      ..sort((a, b) => (b['date'] ?? '').toString().compareTo((a['date'] ?? '').toString()));

    if (selectedFilter == "All") return allOrders;

    return allOrders.where((o) => (o["status"] ?? "") == selectedFilter).toList();
  }

  Future<void> _changeStatus(Map<String, dynamic> order) async {
    const statuses = [
      "Order Placed",
      "Processing",
      "Packed",
      "Shipped",
      "Delivered",
      "Cancelled",
    ];

    String? chosen = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true, 
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Update Status – ${order['orderId']}",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17),
                ),
                const SizedBox(height: 20),
                ...statuses.map((s) {
                  Color c = Colors.orange;
                  if (s == "Shipped" || s == "Packed") c = Colors.blue;
                  if (s == "Delivered") c = Colors.green;
                  if (s == "Cancelled") c = Colors.red;

                  final isCurrent = order["status"] == s;

                  return ListTile(
                    leading: Icon(
                      isCurrent ? Icons.radio_button_checked : Icons.radio_button_off,
                      color: c,
                    ),
                    title: Text(s, style: TextStyle(color: c, fontWeight: FontWeight.bold)),
                    onTap: () => Navigator.pop(context, s),
                  );
                }),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );

    if (chosen != null && chosen != order["status"]) {
      await OrderData.updateOrderStatus(order["orderId"], chosen);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Order ${order['orderId']} → $chosen"),
            backgroundColor: chosen == "Cancelled" ? Colors.red : Colors.green,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: const Color(0xFF1A1A1A),
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: ["All", "Order Placed", "Processing", "Packed", "Shipped", "Delivered", "Cancelled"]
                  .map((f) => _chip(f, selectedFilter == f))
                  .toList(),
            ),
          ),
        ),

        Expanded(
          child: ValueListenableBuilder<Box>(
            valueListenable: Hive.box('ordersBox').listenable(),
            builder: (context, box, _) {
              final orders = filteredOrders;

              if (orders.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.inbox, color: Colors.white30, size: 80),
                      const SizedBox(height: 16),
                      Text(
                        selectedFilter == "All" ? "No orders yet" : "No $selectedFilter orders",
                        style: const TextStyle(color: Colors.white70, fontSize: 18),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: orders.length,
                itemBuilder: (_, i) => _orderCard(orders[i]),
              );
            },
          ),
        ),
      ],
    );
  }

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

  Widget _orderCard(Map<String, dynamic> order) {
    final status = order["status"] ?? "Order Placed";
    Color statusColor = Colors.orange;
    if (status.contains("Delivered")) statusColor = Colors.green;
    if (status.contains("Shipped")) statusColor = Colors.blue;
    if (status.contains("Cancelled")) statusColor = Colors.red;

    final dateStr = order["date"]?.toString().substring(0, 10) ?? "";
    final itemCount = (order["items"] as List?)?.length ?? 0;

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
              Text(order["orderId"] ?? "RM#0000", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
              Text(dateStr, style: const TextStyle(color: Colors.white54, fontSize: 13)),
            ],
          ),
          const SizedBox(height: 6),
          Text(order["customerName"] ?? "Customer", style: const TextStyle(color: Colors.white, fontSize: 16)),
          Text("$itemCount item${itemCount != 1 ? 's' : ''}", style: const TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 12),

          Row(
            children: [
              Text("₹${order['total'] ?? '0'}", style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37), fontSize: 18)),
              const Spacer(),
              GestureDetector(
                onTap: () => _changeStatus(order),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.4)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 6),
                      Icon(Icons.edit, color: statusColor, size: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),

          if (status == "Cancelled")
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.red.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.warning_amber_rounded, color: Colors.red),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "This order was cancelled by the user.",
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}