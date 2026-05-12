import 'package:flutter/material.dart';
import 'package:halamadrid/view/Shared_data.dart';

class AdminCustomers extends StatefulWidget {
  const AdminCustomers({super.key});

  @override
  State<AdminCustomers> createState() => _AdminCustomersState();
}

class _AdminCustomersState extends State<AdminCustomers> {
  List<Map<String, dynamic>> customers = [];
  List<Map<String, dynamic>> filtered  = [];
  bool   isLoading   = true;
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => isLoading = true);
    final all = await SharedDataService.getAllCustomers();
    all.sort((a, b) =>
        ((b["orders"] as num?) ?? 0).compareTo((a["orders"] as num?) ?? 0));
    setState(() {
      customers = all;
      _applySearch();
      isLoading = false;
    });
  }

  void _applySearch() {
    if (searchQuery.isEmpty) {
      filtered = List.from(customers);
    } else {
      final q = searchQuery.toLowerCase();
      filtered = customers.where((c) {
        return (c["name"]?.toString().toLowerCase().contains(q) ?? false) ||
               (c["email"]?.toString().toLowerCase().contains(q) ?? false);
      }).toList();
    }
  }

  Future<void> _toggleBlock(Map<String, dynamic> customer) async {
    final isBlocked = customer["blocked"] == true;
    final email     = customer["email"]?.toString() ?? "";
    final name      = customer["name"]?.toString() ?? "Customer";

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Icon(
            isBlocked ? Icons.lock_open : Icons.block,
            color: isBlocked ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 10),
          Text(
            isBlocked ? "Unblock User" : "Block User",
            style: const TextStyle(color: Colors.white),
          ),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            Text(email,
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
            const SizedBox(height: 12),
            Text(
              isBlocked
                  ? "This user will be able to log in and purchase products again."
                  : "This user will be prevented from logging in and purchasing products.",
              style: const TextStyle(color: Colors.white70, height: 1.5),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isBlocked ? Colors.green : Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              isBlocked ? "Unblock" : "Block",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (isBlocked) {
        await SharedDataService.unblockUser(email);
      } else {
        await SharedDataService.blockUser(email);
      }
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isBlocked
                ? "✅ $name has been unblocked"
                : "🚫 $name has been blocked"),
            backgroundColor: isBlocked ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  void _showDetail(Map<String, dynamic> c) {
    final orders = (c["orders"] as num?)?.toInt() ?? 0;
    final spent  = (c["totalSpent"] as num?)?.toDouble() ?? 0.0;
    String joined = "";
    try {
      final d = DateTime.parse(c["joinedDate"] ?? "");
      joined = "${d.day}/${d.month}/${d.year}";
    } catch (_) {}

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      isScrollControlled: true,          
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: SingleChildScrollView(   
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2)),
                  ),
                  const SizedBox(height: 20),

                  CircleAvatar(
                    radius: 36,
                    backgroundColor: const Color(0xFFD4AF37).withOpacity(0.2),
                    child: Text(
                      (c["name"]?.toString().isNotEmpty ?? false)
                          ? c["name"].toString().substring(0, 1).toUpperCase()
                          : "?",
                      style: const TextStyle(
                          color: Color(0xFFD4AF37),
                          fontWeight: FontWeight.bold,
                          fontSize: 28),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(c["name"] ?? "Customer",
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 20)),

                  Text(c["email"] ?? "",
                      style: const TextStyle(color: Colors.white54, fontSize: 14),
                      textAlign: TextAlign.center),

                  const SizedBox(height: 20),

                  Row(children: [
                    _chip(Icons.shopping_bag_outlined, "$orders order${orders != 1 ? 's' : ''}"),
                    const SizedBox(width: 10),
                    _chip(Icons.currency_rupee, "₹${spent.toStringAsFixed(0)} spent"),
                  ]),

                  if (joined.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Row(children: [
                      _chip(Icons.calendar_today, "Member since $joined"),
                    ]),
                  ],

                  if ((c["phone"]?.toString().isNotEmpty ?? false)) ...[
                    const SizedBox(height: 10),
                    Row(children: [
                      _chip(Icons.phone_outlined, c["phone"]),
                    ]),
                  ],

                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _chip(IconData icon, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(children: [
            Icon(icon, color: const Color(0xFFD4AF37), size: 14),
            const SizedBox(width: 8),
            Flexible(
              child: Text(label,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                  overflow: TextOverflow.ellipsis),
            ),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: const Color(0xFF1A1A1A),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("All Customers",
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
              Text("${customers.length} Total",
                  style: const TextStyle(color: Colors.white54, fontSize: 13)),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            style: const TextStyle(color: Colors.white),
            onChanged: (v) => setState(() {
              searchQuery = v;
              _applySearch();
            }),
            decoration: InputDecoration(
              hintText: "Search by name or email…",
              hintStyle: const TextStyle(color: Colors.white38),
              prefixIcon: const Icon(Icons.search, color: Color(0xFFD4AF37)),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, color: Colors.white38),
                      onPressed: () => setState(() {
                        searchQuery = "";
                        _applySearch();
                      }),
                    )
                  : null,
              filled: true,
              fillColor: const Color(0xFF1C1C1E),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
        ),

        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37)))
              : filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.people_outline,
                              color: Colors.white30, size: 64),
                          const SizedBox(height: 16),
                          Text(
                            searchQuery.isEmpty
                                ? "No customers yet"
                                : "No results for \"$searchQuery\"",
                            style: const TextStyle(color: Colors.white70),
                          ),
                          if (searchQuery.isEmpty)
                            const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                "Customers appear here after users\nsign up or place an order.",
                                style: TextStyle(color: Colors.white38, fontSize: 12),
                                textAlign: TextAlign.center,
                              ),
                            ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: const Color(0xFFD4AF37),
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) => _customerCard(filtered[i]),
                      ),
                    ),
        ),
      ],
    );
  }

  Widget _customerCard(Map<String, dynamic> c) {
    final isBlocked = c["blocked"] == true;
    final status    = c["status"] ?? "Active";
    final isVip     = status == "VIP" && !isBlocked;
    final orders    = (c["orders"] as num?)?.toInt() ?? 0;
    final spent     = (c["totalSpent"] as num?)?.toDouble() ?? 0.0;
    final initials  = (c["name"]?.toString().isNotEmpty ?? false)
        ? c["name"].toString().substring(0, 1).toUpperCase()
        : "?";

    final Color badgeColor =
        isBlocked ? Colors.red : (isVip ? Colors.amber : Colors.green);
    final String badgeLabel =
        isBlocked ? "Blocked" : (isVip ? "VIP" : "Active");

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isBlocked
              ? Colors.red.withOpacity(0.35)
              : isVip
                  ? Colors.amber.withOpacity(0.25)
                  : Colors.white12,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              Stack(children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: badgeColor.withOpacity(0.15),
                  child: Text(initials,
                      style: TextStyle(
                          color: badgeColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 20)),
                ),
                if (isBlocked)
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                          color: Colors.red, shape: BoxShape.circle),
                      child: const Icon(Icons.block, color: Colors.white, size: 10),
                    ),
                  ),
              ]),
              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c["name"] ?? "Customer",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontSize: 15)),
                    Text(c["email"] ?? "",
                        style: const TextStyle(color: Colors.white54, fontSize: 12),
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(
                      "$orders order${orders != 1 ? 's' : ''}  •  ₹${spent.toStringAsFixed(0)} spent",
                      style: const TextStyle(color: Colors.white38, fontSize: 12),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(badgeLabel,
                    style: TextStyle(
                        color: badgeColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
              ),
            ]),
          ),

          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () => _toggleBlock(c),
                  icon: Icon(
                    isBlocked ? Icons.lock_open : Icons.block,
                    size: 16,
                    color: isBlocked ? Colors.green : Colors.red,
                  ),
                  label: Text(
                    isBlocked ? "Unblock" : "Block",
                    style: TextStyle(
                        color: isBlocked ? Colors.green : Colors.red,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
              Container(width: 1, height: 32, color: Colors.white12),
              Expanded(
                child: TextButton.icon(
                  onPressed: () => _showDetail(c),
                  icon: const Icon(Icons.info_outline,
                      size: 16, color: Color(0xFFD4AF37)),
                  label: const Text("View Details",
                      style: TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 13,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            ]),
          ),
        ],
      ),
    );
  }
}