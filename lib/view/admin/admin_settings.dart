import 'package:flutter/material.dart';
import 'package:halamadrid/view/Shared_data.dart';
import 'package:halamadrid/view/admin/admin_refund_screen.dart';
import 'package:halamadrid/view/order_data.dart';

class AdminSettings extends StatefulWidget {
  const AdminSettings({super.key});

  @override
  State<AdminSettings> createState() => _AdminSettingsState();
}

class _AdminSettingsState extends State<AdminSettings> {
  final _deliveryFreeAboveCtrl = TextEditingController(text: "3000");
  final _deliveryChargeCtrl    = TextEditingController(text: "149");
  final _taxRateCtrl           = TextEditingController(text: "5");

  bool   notificationsEnabled  = true;
  bool   maintenanceMode       = false;
  bool   allowCOD              = true;
  bool   allowNewRegistrations = true;
  String selectedCurrency      = "INR (₹)";

  static const Color gold = Color(0xFFD4AF37);
  static const Color bg   = Color(0xFF1C1C1E);

  @override
  void dispose() {
    _deliveryFreeAboveCtrl.dispose();
    _deliveryChargeCtrl.dispose();
    _taxRateCtrl.dispose();
    super.dispose();
  }

  Future<void> _clearOrders() async {
    final ok = await _confirmDialog(
      "Clear All Orders",
      "This will permanently delete all order records. This cannot be undone.",
      Icons.delete_sweep,
      Colors.red,
    );
    if (ok) {
      await OrderData.clearAllOrders();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("All orders cleared"), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _clearProducts() async {
    final ok = await _confirmDialog(
      "Reset Products",
      "This will delete all current products and restore the default 4 jerseys.",
      Icons.restore,
      Colors.orange,
    );
    if (ok) {
      await SharedDataService.resetProductsToDefaults();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Products reset to defaults"), backgroundColor: Colors.orange),
        );
      }
    }
  }

  Future<bool> _confirmDialog(
      String title, String body, IconData icon, Color color) async {
    return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: bg,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(children: [
              Icon(icon, color: color),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
            ]),
            content: Text(body, style: const TextStyle(color: Colors.white70, height: 1.5)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text("Cancel", style: TextStyle(color: Colors.white54)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text("Confirm",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          _sectionHeader(Icons.store_mall_directory, "Store Information"),
          _card(
            child: Column(children: [
              _infoTile("Store Name", "Madridsta ", Icons.store),
              _divider(),
              _infoTile("Support Email", "support@halamadrid.com", Icons.email_outlined),
              _divider(),
              _infoTile("Phone Number", "+91 98765 43210", Icons.phone_outlined),
              _divider(),
              _infoTile("Store Address", "Madrid, Spain", Icons.location_on_outlined),
            ]),
          ),

          _sectionHeader(Icons.local_shipping_outlined, "Pricing & Delivery"),
          _card(
            child: Column(children: [
              _infoTile("Delivery Charge (₹)", "₹149", Icons.currency_rupee),
              _divider(),
              _infoTile("Free Delivery Above (₹)", "₹3000", Icons.card_giftcard),
              _divider(),
              _infoTile("Tax Rate (%)", "5%", Icons.percent),
              _divider(),
              _dropdownTile(
                "Currency", selectedCurrency,
                ["INR (₹)", "USD (\$)", "EUR (€)", "GBP (£)"],
                Icons.currency_exchange,
                (val) => setState(() => selectedCurrency = val!),
              ),
            ]),
          ),

          _sectionHeader(Icons.tune, "Store Features"),
          _card(
            child: Column(children: [
              _switchTile("Cash on Delivery", "Allow users to pay after delivery",
                  Icons.local_shipping, allowCOD,
                  (v) => setState(() => allowCOD = v)),
              _divider(),
              _switchTile("New Registrations", "Allow new users to sign up",
                  Icons.person_add_outlined, allowNewRegistrations,
                  (v) => setState(() => allowNewRegistrations = v)),
            ]),
          ),

          _sectionHeader(Icons.notifications_outlined, "Notifications"),
          _card(
            child: Column(children: [
              _switchTile("Order Notifications",
                  "Notify admin when a new order is placed",
                  Icons.notifications_active_outlined, notificationsEnabled,
                  (v) => setState(() => notificationsEnabled = v)),
              _divider(),
              _switchTile("Maintenance Mode",
                  "Temporarily hide the store from users",
                  Icons.construction_outlined, maintenanceMode,
                  (v) => setState(() => maintenanceMode = v),
                  accentColor: Colors.orange),
            ]),
          ),

          _sectionHeader(Icons.currency_rupee, "Refund Requests"),
          _card(
            child: ListTile(
              leading: const Icon(Icons.receipt_long_outlined, color: gold),
              title: const Text(
                "View Refund Requests",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              subtitle: const Text(
                "Review, accept or decline user refund requests",
                style: TextStyle(color: Colors.white38, fontSize: 12),
              ),
              trailing: const Icon(Icons.arrow_forward_ios, color: gold, size: 16),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AdminRefundsScreen()),
              ),
            ),
          ),

          _sectionHeader(Icons.warning_amber_rounded, "Danger Zone", color: Colors.red),
          _card(
            borderColor: Colors.red.withOpacity(0.3),
            child: Column(children: [
              _dangerTile("Clear All Orders",
                  "Permanently delete all order records",
                  Icons.delete_sweep, _clearOrders),
              _divider(),
              _dangerTile("Reset Products",
                  "Delete all products and restore defaults",
                  Icons.restore_page_outlined, _clearProducts),
            ]),
          ),

          _sectionHeader(Icons.info_outline, "About"),
          _card(
            child: Column(children: [
              _infoTile("App Version", "1.0.0", Icons.apps),
              _divider(),
              _infoTile("Store ID", "HALAMADRID-001", Icons.fingerprint),
              _divider(),
              _infoTile("Database", "Hive (Local Storage)", Icons.storage_outlined),
              _divider(),
              _infoTile("Built for", "Real Madrid Jersey Store", Icons.sports_soccer),
            ]),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }


  Widget _sectionHeader(IconData icon, String title, {Color color = gold}) =>
      Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 10),
        child: Row(children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 8),
          Text(title,
              style: TextStyle(
                  color: color, fontSize: 14,
                  fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        ]),
      );

  Widget _card({required Widget child, Color? borderColor}) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor ?? Colors.white12),
        ),
        child: child,
      );

  Widget _divider() => Container(height: 1, color: Colors.white.withOpacity(0.06));

  Widget _infoTile(String title, String value, IconData icon) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Icon(icon, color: gold, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Text(title,
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
          ),
          Text(value, style: const TextStyle(color: Colors.white38, fontSize: 13)),
        ]),
      );

  Widget _dropdownTile(String label, String value, List<String> options,
      IconData icon, ValueChanged<String?> onChanged) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(children: [
          Icon(icon, color: gold, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12)),
              DropdownButton<String>(
                value: value,
                isExpanded: true,
                dropdownColor: const Color(0xFF2A2A2A),
                underline: const SizedBox(),
                style: const TextStyle(color: Colors.white, fontSize: 14),
                icon: const Icon(Icons.expand_more, color: gold, size: 18),
                items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
                onChanged: onChanged,
              ),
            ]),
          ),
        ]),
      );

  Widget _switchTile(String title, String subtitle, IconData icon,
      bool value, ValueChanged<bool> onChanged, {Color accentColor = gold}) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(children: [
          Icon(icon, color: accentColor, size: 20),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              Text(subtitle,
                  style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ]),
          ),
          Switch(value: value, activeColor: accentColor, onChanged: onChanged),
        ]),
      );

  Widget _dangerTile(String title, String subtitle, IconData icon, VoidCallback onTap) =>
      ListTile(
        leading: Icon(icon, color: Colors.red),
        title: Text(title,
            style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle,
            style: const TextStyle(color: Colors.white38, fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, color: Colors.red, size: 14),
        onTap: onTap,
      );
}