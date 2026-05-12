import 'package:flutter/material.dart';
import 'package:halamadrid/view/refund_data.dart';

class AdminRefundsScreen extends StatefulWidget {
  const AdminRefundsScreen({super.key});

  @override
  State<AdminRefundsScreen> createState() => _AdminRefundsScreenState();
}

class _AdminRefundsScreenState extends State<AdminRefundsScreen> {
  List<Map<String, dynamic>> requests = [];
  String selectedFilter = "All"; 
  bool   isLoading      = true;

  static const Color gold    = Color(0xFFD4AF37);
  static const Color cardBg  = Color(0xFF1C1C1E);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => isLoading = true);
    final all = await RefundData.getAllRequests();
    setState(() {
      requests  = all;
      isLoading = false;
    });
  }

  List<Map<String, dynamic>> get _filtered {
    if (selectedFilter == "All") return requests;
    return requests.where((r) => r["status"] == selectedFilter).toList();
  }

  Future<void> _updateStatus(Map<String, dynamic> request, String newStatus) async {
    final isAccept = newStatus == "Accepted";

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(children: [
          Icon(
            isAccept ? Icons.check_circle_outline : Icons.cancel_outlined,
            color: isAccept ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 10),
          Text(
            isAccept ? "Accept Refund" : "Decline Refund",
            style: const TextStyle(color: Colors.white),
          ),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(request["orderId"] ?? "",
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
            Text(request["customerName"] ?? "",
                style: const TextStyle(color: Colors.white54, fontSize: 13)),
            Text("Amount: ₹${request['amount'] ?? '0'}",
                style: const TextStyle(color: gold, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text(
              isAccept
                  ? "Approving this refund will notify the customer that their refund of ₹${request['amount']} has been accepted."
                  : "Declining this refund will notify the customer that their request was not approved.",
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
              backgroundColor: isAccept ? Colors.green : Colors.red,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              isAccept ? "Accept" : "Decline",
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await RefundData.updateStatus(request["id"], newStatus);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isAccept
                  ? "✅ Refund accepted for ${request['customerName']}"
                  : "❌ Refund declined for ${request['customerName']}",
            ),
            backgroundColor: isAccept ? Colors.green : Colors.red,
          ),
        );
      }
    }
  }

  String _formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return "";
    try {
      final d = DateTime.parse(iso);
      const m = ["","Jan","Feb","Mar","Apr","May","Jun",
                 "Jul","Aug","Sep","Oct","Nov","Dec"];
      return "${d.day} ${m[d.month]} ${d.year}";
    } catch (_) {
      return iso.substring(0, 10);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered  = _filtered;
    final pending   = requests.where((r) => r["status"] == "Pending").length;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        iconTheme: const IconThemeData(color: gold),
        title: Row(children: [
          const Text("Refund Requests",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          if (pending > 0) ...[
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text("$pending pending",
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ]),
      ),
      body: Column(children: [
        Container(
          color: const Color(0xFF1A1A1A),
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: ["All", "Pending", "Accepted", "Declined"]
                  .map((f) => _chip(f))
                  .toList(),
            ),
          ),
        ),

        Expanded(
          child: isLoading
              ? const Center(
                  child: CircularProgressIndicator(color: gold))
              : filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.receipt_long_outlined,
                              color: Colors.white30, size: 64),
                          const SizedBox(height: 16),
                          Text(
                            selectedFilter == "All"
                                ? "No refund requests yet"
                                : "No $selectedFilter requests",
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      color: gold,
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) => _requestCard(filtered[i]),
                      ),
                    ),
        ),
      ]),
    );
  }

  Widget _chip(String label) {
    final isActive = selectedFilter == label;
    Color chipColor = gold;
    if (label == "Pending")  chipColor = Colors.orange;
    if (label == "Accepted") chipColor = Colors.green;
    if (label == "Declined") chipColor = Colors.red;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: () => setState(() => selectedFilter = label),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? chipColor : const Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(label,
              style: TextStyle(
                  color: isActive ? Colors.black : Colors.white70,
                  fontWeight:
                      isActive ? FontWeight.bold : FontWeight.normal,
                  fontSize: 13)),
        ),
      ),
    );
  }

  Widget _requestCard(Map<String, dynamic> r) {
    final status      = r["status"] ?? "Pending";
    final isPending   = status == "Pending";
    final isAccepted  = status == "Accepted";

    Color statusColor = Colors.orange;
    if (isAccepted)       statusColor = Colors.green;
    if (status == "Declined") statusColor = Colors.red;

    final initials = (r["customerName"]?.toString().isNotEmpty ?? false)
        ? r["customerName"].toString().substring(0, 1).toUpperCase()
        : "?";

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isPending
              ? Colors.orange.withOpacity(0.3)
              : statusColor.withOpacity(0.2),
        ),
      ),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: gold.withOpacity(0.15),
                  child: Text(initials,
                      style: const TextStyle(
                          color: gold, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(r["customerName"] ?? "Customer",
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15)),
                    Text(r["email"] ?? "",
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12),
                        overflow: TextOverflow.ellipsis),
                  ]),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(status,
                      style: TextStyle(
                          color: statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold)),
                ),
              ]),

              const SizedBox(height: 12),
              const Divider(color: Colors.white12, height: 1),
              const SizedBox(height: 12),

              Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text("ORDER",
                      style: TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                          letterSpacing: 1)),
                  Text(r["orderId"] ?? "",
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600)),
                ]),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  const Text("AMOUNT",
                      style: TextStyle(
                          color: Colors.white38,
                          fontSize: 11,
                          letterSpacing: 1)),
                  Text("₹${r['amount'] ?? '0'}",
                      style: const TextStyle(
                          color: gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 16)),
                ]),
              ]),

              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  const Text("REASON",
                      style: TextStyle(
                          color: Colors.white38,
                          fontSize: 10,
                          letterSpacing: 1)),
                  const SizedBox(height: 4),
                  Text(r["reason"] ?? "",
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.w600)),
                  if ((r["description"]?.toString().isNotEmpty ?? false)) ...[
                    const SizedBox(height: 4),
                    Text(r["description"],
                        style: const TextStyle(
                            color: Colors.white54, fontSize: 12)),
                  ],
                ]),
              ),

              const SizedBox(height: 8),

              Text("Submitted: ${_formatDate(r['date']?.toString())}",
                  style: const TextStyle(
                      color: Colors.white38, fontSize: 12)),

              if (!isPending && r["resolvedAt"] != null)
                Text(
                  "${isAccepted ? 'Accepted' : 'Declined'}: ${_formatDate(r['resolvedAt']?.toString())}",
                  style: TextStyle(color: statusColor.withOpacity(0.7), fontSize: 12),
                ),
            ],
          ),
        ),

        if (isPending)
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Row(children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: () => _updateStatus(r, "Accepted"),
                  icon: const Icon(Icons.check_circle_outline,
                      color: Colors.green, size: 18),
                  label: const Text("Accept",
                      style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 14)),
                ),
              ),
              Container(width: 1, height: 40, color: Colors.white12),
              Expanded(
                child: TextButton.icon(
                  onPressed: () => _updateStatus(r, "Declined"),
                  icon: const Icon(Icons.cancel_outlined,
                      color: Colors.red, size: 18),
                  label: const Text("Decline",
                      style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 14)),
                ),
              ),
            ]),
          ),

        if (!isPending)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.08),
              borderRadius:
                  const BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            child: Center(
              child: Text(
                isAccepted
                    ? "✅ Refund Approved — ₹${r['amount']} will be credited"
                    : "❌ Request Declined",
                style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 13),
              ),
            ),
          ),
      ]),
    );
  }
}


