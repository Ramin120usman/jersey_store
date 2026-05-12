import 'package:flutter/material.dart';
import 'package:halamadrid/view/Shared_data.dart';
import 'package:halamadrid/view/order_data.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  List<Map<String, dynamic>> recentOrders = [];
  int    totalOrders    = 0;
  int    totalCustomers = 0;
  double totalRevenue   = 0.0;
  int    totalProducts  = 0;
  bool   isLoading      = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => isLoading = true);

    final orders    = await OrderData.getAllOrders();
    final customers = await SharedDataService.getAllCustomers();
    final revenue   = await OrderData.getTotalRevenue();
    final prodSold  = await OrderData.getTotalProductsSold();

    setState(() {
      recentOrders  = orders.take(5).toList();
      totalOrders   = orders.length;
      totalCustomers = customers.length;
      totalRevenue  = revenue;
      totalProducts = prodSold;
      isLoading     = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final weekdays = ["Mon","Tue","Wed","Thu","Fri","Sat","Sun"];
    final monthNames = [
      "","Jan","Feb","Mar","Apr","May","Jun",
      "Jul","Aug","Sep","Oct","Nov","Dec"
    ];

    return RefreshIndicator(
      color: const Color(0xFFD4AF37),
      onRefresh: _load,
      child: isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)))
          : SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text(
                        "Good morning, Admin ",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      const Text("👋", style: TextStyle(fontSize: 22)),
                    ],
                  ),
                  Text(
                    "${weekdays[(now.weekday - 1) % 7]}, ${now.day} ${monthNames[now.month]} ${now.year}",
                    style: const TextStyle(color: Colors.white70),
                  ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      _statCard("Total Orders",    totalOrders.toString(),    Icons.receipt_long,    Colors.blue),
                      const SizedBox(width: 12),
                      _statCard("Total Customers", totalCustomers.toString(), Icons.people,           Colors.green),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _statCard("Total Revenue",  "₹${totalRevenue.toStringAsFixed(0)}", Icons.currency_rupee, Colors.amber),
                      const SizedBox(width: 12),
                      _statCard("Products Sold",  totalProducts.toString(),               Icons.inventory_2,    Colors.purple),
                    ],
                  ),
                  const SizedBox(height: 30),

                  const Text(
                    "Recent Orders",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 12),

                  if (recentOrders.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1C1C1E),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Center(
                        child: Column(
                          children: [
                            Icon(Icons.inbox, color: Colors.white30, size: 48),
                            SizedBox(height: 12),
                            Text("No orders yet", style: TextStyle(color: Colors.white70)),
                            Text("Orders will appear here once users make purchases",
                                style: TextStyle(color: Colors.white38, fontSize: 12),
                                textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    )
                  else
                    ...recentOrders.map(_orderCard),
                ],
              ),
            ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _orderCard(Map<String, dynamic> order) {
    final status = order["status"] ?? "Processing";
    Color statusColor = Colors.orange;
    if (status == "Delivered") statusColor = Colors.green;
    if (status == "Shipped")   statusColor = Colors.blue;
    if (status == "Cancelled") statusColor = Colors.red;

    String dateStr = "";
    try {
      final d = DateTime.parse(order["date"] ?? "");
      dateStr = "${d.day}/${d.month}/${d.year}";
    } catch (_) {
      dateStr = order["date"]?.toString().substring(0, 10) ?? "";
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                order["orderId"] ?? "RM#0000",
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              ),
              Text(
                order["customerName"] ?? "Customer",
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                dateStr,
                style: const TextStyle(color: Colors.white38, fontSize: 12),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "₹${order["total"] ?? '0'}",
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD4AF37)),
              ),
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}