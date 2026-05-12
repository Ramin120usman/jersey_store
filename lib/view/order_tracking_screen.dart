import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:halamadrid/view/user_data.dart';

class OrderTrackingScreen extends StatelessWidget {
  final List<Map<String, dynamic>> orderedItems;
  final Map<String, String> deliveryAddress;
  final double totalAmount;

  const OrderTrackingScreen({
    super.key,
    required this.orderedItems,
    required this.deliveryAddress,
    required this.totalAmount,
  });

  static const Color bgDark     = Color(0xFF0A0A0A);
  static const Color cardDark   = Color(0xFF1C1C1E);
  static const Color accentRed  = Color(0xFFE30613);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite  = Colors.white;
  static const Color textMuted  = Color(0xFFB0B0B0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: goldAccent),
        title: const Text(
          "Track Your Orders",
          style: TextStyle(color: textWhite, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ValueListenableBuilder<Box>(
        valueListenable: Hive.box('ordersBox').listenable(),
        builder: (context, box, _) {
          // Get ALL orders, newest first
          final allOrders = box.values
              .map((e) => Map<String, dynamic>.from(e))
              .toList()
            ..sort((a, b) => (b['date'] ?? '')
                .toString()
                .compareTo((a['date'] ?? '').toString()));

          // Filter to only show the current user's orders
          // We do this async-free by reading sessionBox directly
          final sessionBox  = Hive.box('sessionBox');
          final currentEmail = sessionBox.get('currentEmail', defaultValue: '').toString().toLowerCase().trim();

          final orders = currentEmail.isEmpty
              ? allOrders
              : allOrders.where((o) =>
                  o['email']?.toString().toLowerCase().trim() == currentEmail
                ).toList();

          if (orders.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.local_shipping_outlined,
                      size: 80, color: Colors.white38),
                  SizedBox(height: 16),
                  Text("No Orders Yet",
                      style: TextStyle(fontSize: 20, color: Colors.white70)),
                  SizedBox(height: 8),
                  Text("Your orders will appear here",
                      style: TextStyle(color: Colors.white38, fontSize: 14)),
                ],
              ),
            );
          }

          // Show ALL orders — each in its own expandable card
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              return _OrderCard(
                order: orders[index],
                box: box,
                isLatest: index == 0,
              );
            },
          );
        },
      ),
    );
  }
}

// ── Individual order card with expand/collapse ────────────────────────────────
class _OrderCard extends StatefulWidget {
  final Map<String, dynamic> order;
  final Box                  box;
  final bool                 isLatest;

  const _OrderCard({
    required this.order,
    required this.box,
    required this.isLatest,
  });

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  // Latest order expanded by default, older ones collapsed
  late bool _expanded;

  static const Color bgDark     = Color(0xFF0A0A0A);
  static const Color cardDark   = Color(0xFF1C1C1E);
  static const Color accentRed  = Color(0xFFE30613);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite  = Colors.white;
  static const Color textMuted  = Color(0xFFB0B0B0);

  @override
  void initState() {
    super.initState();
    _expanded = widget.isLatest;
  }

  Color _statusColor(String status) {
    if (status.contains("Delivered")) return Colors.green;
    if (status.contains("Shipped"))   return Colors.blue;
    if (status.contains("Cancelled")) return Colors.red;
    if (status.contains("Packed"))    return Colors.blue;
    return Colors.orange;
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.isEmpty) return "";
    try {
      final d = DateTime.parse(raw);
      const m = ["","Jan","Feb","Mar","Apr","May","Jun",
                 "Jul","Aug","Sep","Oct","Nov","Dec"];
      return "${d.day} ${m[d.month]} ${d.year}";
    } catch (_) {
      return raw.length > 10 ? raw.substring(0, 10) : raw;
    }
  }

  Future<void> _cancelOrder() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Cancel Order",
            style: TextStyle(color: Colors.white)),
        content: const Text(
          "Are you sure you want to cancel this order?",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("No", style: TextStyle(color: Colors.white70)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Cancel Order",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      for (int i = 0; i < widget.box.length; i++) {
        final o = Map<String, dynamic>.from(widget.box.getAt(i));
        if (o['orderId'] == widget.order['orderId']) {
          o['status'] = "Cancelled";
          await widget.box.putAt(i, o);
          break;
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Order Cancelled Successfully"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final order  = widget.order;
    final status = order['status'] ?? "Order Placed";
    final sColor = _statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: sColor.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          // ── Header (always visible, tap to expand) ──────────────────
          InkWell(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order['orderId'] ?? "RM0000",
                            style: const TextStyle(
                                color: textWhite,
                                fontWeight: FontWeight.bold,
                                fontSize: 15)),
                        const SizedBox(height: 4),
                        Text(_formatDate(order['date']?.toString()),
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 12)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text("₹${order['total'] ?? '0'}",
                          style: const TextStyle(
                              color: goldAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 16)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: sColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(status,
                            style: TextStyle(
                                color: sColor,
                                fontSize: 11,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    color: Colors.white38,
                  ),
                ],
              ),
            ),
          ),

          // ── Expandable details ──────────────────────────────────────
          if (_expanded) ...[
            const Divider(color: Colors.white12, height: 1),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cancel button
                  if (status != "Cancelled" && status != "Delivered") ...[
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.red),
                          foregroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: _cancelOrder,
                        icon: const Icon(Icons.cancel_outlined, size: 18),
                        label: const Text("Cancel Order",
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Status timeline
                  const Text("ORDER STATUS",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: goldAccent,
                          letterSpacing: 1)),
                  const SizedBox(height: 14),
                  _buildTimeline(status),

                  const SizedBox(height: 20),

                  // Delivery details
                  const Text("DELIVERY DETAILS",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: goldAccent,
                          letterSpacing: 1)),
                  const SizedBox(height: 12),
                  _buildDeliveryDetails(order),

                  // Items
                  const SizedBox(height: 20),
                  const Text("ITEMS ORDERED",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: goldAccent,
                          letterSpacing: 1)),
                  const SizedBox(height: 12),
                  _buildItemsList(order),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeline(String status) {
    if (status == "Cancelled") {
      return Column(children: [
        _step("Order Placed", true,  isLast: false),
        _step("Cancelled",    true,  isLast: true, isCancelled: true),
      ]);
    }
    return Column(children: [
      _step("Order Placed", true,  isLast: false),
      _step("Packed",
          status == "Packed" || status == "Shipped" || status == "Delivered",
          isLast: false),
      _step("Shipped",
          status == "Shipped" || status == "Delivered",
          isLast: false),
      _step("Delivered", status == "Delivered", isLast: true),
    ]);
  }

  Widget _step(String title, bool done,
      {required bool isLast, bool isCancelled = false}) {
    final color = isCancelled ? Colors.red : (done ? accentRed : cardDark);
    final borderColor = isCancelled
        ? Colors.red
        : (done ? accentRed : textMuted);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Column(children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(color: borderColor, width: 2),
          ),
          child: done
              ? Icon(
                  isCancelled ? Icons.close : Icons.check,
                  size: 14,
                  color: Colors.white,
                )
              : null,
        ),
        if (!isLast)
          Container(width: 2, height: 32, color: textMuted.withOpacity(0.3)),
      ]),
      const SizedBox(width: 14),
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(title,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: done ? textWhite : textMuted,
                fontSize: 14)),
      ),
    ]);
  }

  Widget _buildDeliveryDetails(Map<String, dynamic> order) {
    final address = order['address'] is Map
        ? Map<String, dynamic>.from(order['address'])
        : <String, dynamic>{};

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(children: [
        _detailRow("Name",    address['name']    ?? order['customerName'] ?? ""),
        _detailRow("Phone",   address['phone']   ?? order['phone']        ?? ""),
        _detailRow("Address", address['address'] ?? ""),
        _detailRow("City",    address['city']    ?? ""),
        _detailRow("ZIP",     address['zip']     ?? ""),
      ]),
    );
  }

  Widget _detailRow(String label, dynamic value) {
    if (value == null || value.toString().trim().isEmpty) return const SizedBox();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 72,
          child: Text(label,
              style: const TextStyle(color: textMuted, fontSize: 13)),
        ),
        Expanded(
          child: Text(value.toString(),
              style: const TextStyle(color: textWhite, fontSize: 13)),
        ),
      ]),
    );
  }

  Widget _buildItemsList(Map<String, dynamic> order) {
    final items = order['items'];
    if (items is! List || items.isEmpty) {
      return const Text("No item details available",
          style: TextStyle(color: Colors.white38, fontSize: 13));
    }
    return Column(
      children: items.map<Widget>((item) {
        final m     = Map<String, dynamic>.from(item);
        final price = num.tryParse(m['price']?.toString() ?? '0') ?? 0;
        final qty   = (m['quantity'] as num?)?.toInt() ?? 1;
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: bgDark,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white12),
          ),
          child: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                m['image'] ?? 'assets/images/jersey.webp',
                width: 52,
                height: 52,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 52,
                  height: 52,
                  color: cardDark,
                  child: const Icon(Icons.sports_soccer,
                      color: goldAccent, size: 24),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m['title'] ?? "Product",
                      style: const TextStyle(
                          color: textWhite,
                          fontWeight: FontWeight.w600,
                          fontSize: 13),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  Text("Size: ${m['size'] ?? 'N/A'}  •  Qty: $qty",
                      style: const TextStyle(
                          color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
            Text("₹${(price * qty).toStringAsFixed(0)}",
                style: const TextStyle(
                    color: goldAccent, fontWeight: FontWeight.bold)),
          ]),
        );
      }).toList(),
    );
  }
}