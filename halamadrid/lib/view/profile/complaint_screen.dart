import 'package:flutter/material.dart';

class ComplaintScreen extends StatefulWidget {
  const ComplaintScreen({super.key});

  @override
  State<ComplaintScreen> createState() => _ComplaintScreenState();
}

class _ComplaintScreenState extends State<ComplaintScreen> {
  final _subjectController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? selectedCategory;

  final categories = [
    "Order Issue",
    "Product Quality",
    "Delivery Problem",
    "Payment Issue",
    "App Bug",
    "Other"
  ];

  @override
  Widget build(BuildContext context) {
    const Color bgDark = Color(0xFF0A0A0A);
    const Color cardDark = Color(0xFF1C1C1E);
    const Color accentRed = Color(0xFFE30613);
    const Color goldAccent = Color(0xFFD4AF37);
    const Color textWhite = Colors.white;
    const Color textMuted = Color(0xFFB0B0B0);

    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgDark,
        title: const Text("Submit a Complaint", style: TextStyle(color: textWhite)),
        iconTheme: const IconThemeData(color: goldAccent),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Tell us what went wrong", style: TextStyle(color: goldAccent, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              dropdownColor: cardDark,
              value: selectedCategory,
              style: const TextStyle(color: textWhite),
              decoration: InputDecoration(
                labelText: "Category",
                labelStyle: TextStyle(color: textMuted),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: cardDark,
              ),
              items: categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
              onChanged: (value) => setState(() => selectedCategory = value),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _subjectController,
              style: const TextStyle(color: textWhite),
              decoration: InputDecoration(
                labelText: "Subject",
                hintText: "Brief title of your complaint",
                hintStyle: TextStyle(color: textMuted),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: cardDark,
              ),
            ),

            const SizedBox(height: 16),

            TextField(
              controller: _descriptionController,
              maxLines: 8,
              style: const TextStyle(color: textWhite),
              decoration: InputDecoration(
                labelText: "Description",
                hintText: "Please describe the issue in detail...",
                hintStyle: TextStyle(color: textMuted),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                filled: true,
                fillColor: cardDark,
              ),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentRed,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  if (_subjectController.text.isEmpty || _descriptionController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please fill all fields"), backgroundColor: accentRed),
                    );
                    return;
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Complaint submitted successfully. We will contact you soon."),
                      backgroundColor: Color(0xFFD4AF37),
                    ),
                  );
                  Navigator.pop(context);
                },
                child: const Text("Submit Complaint", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}