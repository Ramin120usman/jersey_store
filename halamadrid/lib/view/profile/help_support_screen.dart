import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:halamadrid/view/profile/complaint_screen.dart';   

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  Future<void> _launchUrl(BuildContext context, String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Could not open link"),
            backgroundColor: Color(0xFFE30613),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color bgDark = Color(0xFF0A0A0A);
    const Color goldAccent = Color(0xFFD4AF37);
    const Color textWhite = Colors.white;

    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgDark,
        elevation: 0,
        title: const Text("Help & Support", style: TextStyle(color: textWhite, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: goldAccent),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Contact Support", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: goldAccent)),
            const SizedBox(height: 12),

            _buildSupportTile(
              icon: Icons.phone,
              title: "Call Support",
              subtitle: "+1 800 123 4567",
              onTap: () => _launchUrl(context, 'tel:+18001234567'),
            ),

            const SizedBox(height: 8),

            _buildSupportTile(
              icon: Icons.email,
              title: "Email Support",
              subtitle: "support@realmadridstore.com",
              onTap: () => _launchUrl(context, 'mailto:support@realmadridstore.com'),
            ),

            const SizedBox(height: 32),

            Text("FAQs", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: goldAccent)),
            const SizedBox(height: 12),

            _buildExpandableFaq("How do I cancel or modify my order?", 
                "Once your order is confirmed, cancellations or modifications are generally not possible. Please contact support immediately."),
            
            _buildExpandableFaq("When will I receive my refund?", 
                "Refunds are processed within 7-14 business days after approval."),

            const SizedBox(height: 32),

            Text("Report & Policies", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: goldAccent)),
            const SizedBox(height: 12),

            _buildPolicyTile(
              icon: Icons.warning_amber_rounded,
              title: "Submit a Complaint",
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ComplaintScreen()));
              },
            ),

            _buildPolicyTile(
              icon: Icons.description_outlined,
              title: "Terms & Conditions",
              onTap: () => _showPolicyScreen(context, "Terms & Conditions", _termsContent),
            ),

            _buildPolicyTile(
              icon: Icons.privacy_tip_outlined,
              title: "Privacy Policy",
              onTap: () => _showPolicyScreen(context, "Privacy Policy", _privacyContent),
            ),

            _buildPolicyTile(
              icon: Icons.receipt_long_outlined,
              title: "Refund Policy",
              onTap: () => _showPolicyScreen(context, "Refund Policy", _refundContent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSupportTile({required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return Card(
      color: const Color(0xFF1C1C1E),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFD4AF37)),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        subtitle: Text(subtitle, style: const TextStyle(color: Color(0xFFB0B0B0))),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFFB0B0B0)),
        onTap: onTap,
      ),
    );
  }

  Widget _buildPolicyTile({required IconData icon, required String title, required VoidCallback onTap}) {
    return Card(
      color: const Color(0xFF1C1C1E),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFFD4AF37)),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFFB0B0B0)),
        onTap: onTap,
      ),
    );
  }

  Widget _buildExpandableFaq(String question, String answer) {
    return Card(
      color: const Color(0xFF1C1C1E),
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        leading: const Icon(Icons.help_outline, color: Color(0xFFD4AF37)),
        title: Text(question, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        iconColor: const Color(0xFFD4AF37),
        collapsedIconColor: const Color(0xFFD4AF37),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(answer, style: const TextStyle(color: Color(0xFFB0B0B0), fontSize: 14)),
          ),
        ],
      ),
    );
  }

  void _showPolicyScreen(BuildContext context, String title, String content) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PolicyViewerScreen(title: title, content: content),
      ),
    );
  }

  static const String _termsContent = 
      "These Terms and Conditions govern your use of the HalaMadrid app and services.\n\n"
      "• All sales are final unless otherwise specified.\n"
      "• You must be at least 18 years old to make purchases.\n"
      "• We reserve the right to modify prices and availability without notice.\n"
      "• Intellectual property rights remain with Real Madrid and its partners.\n\n"
      "  By using this app, you agree to these terms.";

  static const String _privacyContent = 
      "We value your privacy.\n\n"
      "• We collect personal information such as name, email, and phone to process orders.\n"
      "• Your data is used only for order fulfillment and improving your experience.\n"
      "• We do not sell your personal data to third parties.\n"
      "• You can request deletion of your data by contacting support.\n\n"
      "  Last updated: April 2026";

  static const String _refundContent = 
      "Refund Policy:\n\n"
      "• Refunds are issued within 7-14 business days to the original payment method.\n"
      "• Items must be returned in original condition with proof of purchase.\n"
      "• Customized or personalized merchandise is generally non-refundable.\n"
      "• Shipping costs are non-refundable unless the item is defective.\n\n"
      "  Please contact support for any refund requests.";
}

class PolicyViewerScreen extends StatelessWidget {
  final String title;
  final String content;

  const PolicyViewerScreen({super.key, required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    const Color bgDark = Color(0xFF0A0A0A);
    const Color goldAccent = Color(0xFFD4AF37);
    const Color textWhite = Colors.white;
    const Color textMuted = Color(0xFFB0B0B0);

    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgDark,
        title: Text(title, style: const TextStyle(color: textWhite, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: goldAccent),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Text(
          content,
          style: const TextStyle(color: textMuted, height: 1.6, fontSize: 15),
        ),
      ),
    );
  }
}