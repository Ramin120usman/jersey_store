import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:halamadrid/view/user_data.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final currentPassController = TextEditingController();
  final newPassController = TextEditingController();
  final confirmPassController = TextEditingController();

  bool showCurrent = false;
  bool showNew = false;
  bool showConfirm = false;
  bool isLoading = false;

  String currentPassError = "";
  String newPassError = "";
  String confirmPassError = "";

  static const Color bgDark = Color(0xFF0A0A0A);
  static const Color cardDark = Color(0xFF1C1C1E);
  static const Color accentRed = Color(0xFFE30613);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite = Colors.white;
  static const Color textMuted = Color(0xFFB0B0B0);

  @override
  void dispose() {
    currentPassController.dispose();
    newPassController.dispose();
    confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _changePassword() async {
    setState(() {
      currentPassError = "";
      newPassError = "";
      confirmPassError = "";
    });

    final currentPass = currentPassController.text;
    final newPass = newPassController.text;
    final confirmPass = confirmPassController.text;

    bool hasError = false;

    if (currentPass.isEmpty) {
      currentPassError = "Current password is required";
      hasError = true;
    }

    if (newPass.isEmpty) {
      newPassError = "New password is required";
      hasError = true;
    } else if (newPass.length < 6) {
      newPassError = "Min 6 characters";
      hasError = true;
    } else if (!RegExp(r'[A-Z]').hasMatch(newPass)) {
      newPassError = "Add at least 1 uppercase letter";
      hasError = true;
    } else if (!RegExp(r'[0-9]').hasMatch(newPass)) {
      newPassError = "Add at least 1 number";
      hasError = true;
    } else if (newPass == currentPass) {
      newPassError = "New password must be different from current";
      hasError = true;
    }

    if (confirmPass.isEmpty) {
      confirmPassError = "Please confirm your new password";
      hasError = true;
    } else if (confirmPass != newPass) {
      confirmPassError = "Passwords do not match";
      hasError = true;
    }

    setState(() {});
    if (hasError) return;

    setState(() => isLoading = true);

    final userData = await UserData.getAllData();
    final email = userData["email"] ?? "";

    final result = await UserData.validateLogin(
      email: email,
      password: currentPass,
    );

    if (result != LoginResult.success) {
      setState(() {
        isLoading = false;
        currentPassError = "Current password is incorrect";
      });
      return;
    }

    await UserData.updatePassword(newPass);

    setState(() => isLoading = false);

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: accentRed.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: goldAccent, size: 48),
            ),
            const SizedBox(height: 16),
            Text(
              "Password Changed!",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: textWhite,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Your password has been updated successfully. Use your new password next time you sign in.",
              textAlign: TextAlign.center,
              style: TextStyle(color: textMuted, fontSize: 13),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: goldAccent,
              minimumSize: const Size(double.infinity, 45),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: Text("Done", style: TextStyle(color: bgDark, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgDark,
        foregroundColor: goldAccent,
        elevation: 0,
        title: const Text(
          "Change Password",
          style: TextStyle(fontWeight: FontWeight.bold, color: textWhite),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: goldAccent),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardDark,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accentRed.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: goldAccent, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Your new password must be at least 6 characters, include 1 uppercase letter and 1 number.",
                      style: TextStyle(fontSize: 12, color: textMuted),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardDark,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPasswordField(
                    controller: currentPassController,
                    label: "Current Password",
                    hint: "Enter your current password",
                    show: showCurrent,
                    error: currentPassError,
                    icon: Icons.lock_outline,
                    onToggle: () => setState(() => showCurrent = !showCurrent),
                  ),

                  const SizedBox(height: 20),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 20),

                  _buildPasswordField(
                    controller: newPassController,
                    label: "New Password",
                    hint: "Enter your new password",
                    show: showNew,
                    error: newPassError,
                    icon: Icons.lock_reset_outlined,
                    onToggle: () => setState(() => showNew = !showNew),
                  ),

                  const SizedBox(height: 20),

                  _buildPasswordField(
                    controller: confirmPassController,
                    label: "Confirm New Password",
                    hint: "Re-enter your new password",
                    show: showConfirm,
                    error: confirmPassError,
                    icon: Icons.lock_outlined,
                    onToggle: () => setState(() => showConfirm = !showConfirm),
                  ),

                  const SizedBox(height: 28),

                  ElevatedButton(
                    onPressed: isLoading ? null : _changePassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentRed,
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                "Update Password",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool show,
    required String error,
    required IconData icon,
    required VoidCallback onToggle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
            color: goldAccent,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: !show,
          style: const TextStyle(color: textWhite),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: textMuted, fontSize: 13),
            prefixIcon: Icon(icon, color: goldAccent),
            suffixIcon: IconButton(
              icon: Icon(
                show ? Icons.visibility : Icons.visibility_off,
                color: goldAccent,
              ),
              onPressed: onToggle,
            ),
            errorText: error.isEmpty ? null : error,
            errorStyle: const TextStyle(color: accentRed),
            filled: true,
            fillColor: bgDark,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.white24),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: goldAccent, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: accentRed),
            ),
          ),
        ),
      ],
    );
  }
}