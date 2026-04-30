import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:halamadrid/view/user_data.dart';
import 'package:halamadrid/view/login/login_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final emailController = TextEditingController();
  final newPassController = TextEditingController();
  final confirmPassController = TextEditingController();

  bool showNew = false;
  bool showConfirm = false;
  bool isLoading = false;
  bool emailVerified = false;

  String emailError = "";
  String newPassError = "";
  String confirmPassError = "";

  @override
  void dispose() {
    emailController.dispose();
    newPassController.dispose();
    confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _verifyEmail() async {
    setState(() => emailError = "");
    final email = emailController.text.trim();

    if (email.isEmpty) {
      setState(() => emailError = "Email is required");
      return;
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      setState(() => emailError = "Enter a valid email");
      return;
    }

    setState(() => isLoading = true);
    final userData = await UserData.getAllData();
    final storedEmail = userData["email"] ?? "";
    await Future.delayed(const Duration(milliseconds: 600));
    setState(() => isLoading = false);

    if (storedEmail.isEmpty) {
      setState(() => emailError = "No account found. Please sign up first.");
      return;
    }

    if (storedEmail != email.toLowerCase()) {
      setState(() => emailError = "No account found with this email.");
      return;
    }

    setState(() => emailVerified = true);
  }

  Future<void> _resetPassword() async {
    setState(() {
      newPassError = "";
      confirmPassError = "";
    });

    final newPass = newPassController.text;
    final confirmPass = confirmPassController.text;
    bool hasError = false;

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
    }

    if (confirmPass.isEmpty) {
      confirmPassError = "Please confirm your password";
      hasError = true;
    } else if (confirmPass != newPass) {
      confirmPassError = "Passwords do not match";
      hasError = true;
    }

    setState(() {});
    if (hasError) return;

    setState(() => isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    await UserData.updatePassword(newPass);
    setState(() => isLoading = false);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: Colors.green, size: 52),
            ),
            const SizedBox(height: 16),
            const Text("Password Reset!", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text("Your password has been reset successfully. Please sign in.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0B2463), minimumSize: const Size(double.infinity, 45), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false);
            },
            child: const Text("Sign In Now", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text("Forgot Password", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(image: AssetImage('assets/images/cr.jpeg'), fit: BoxFit.cover),
            ),
          ),
          Container(color: Colors.black.withOpacity(0.55)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.lock_reset_outlined, color: Colors.white, size: 52),
                    ),
                    const SizedBox(height: 16),
                    const Text("Reset Your Password", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(emailVerified ? "Enter your new password below." : "Enter your registered email to continue.", style: const TextStyle(color: Colors.white60, fontSize: 14), textAlign: TextAlign.center),
                    const SizedBox(height: 30),
                    
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white.withOpacity(0.2)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!emailVerified) ...[
                                _buildLabel("Registered Email"),
                                const SizedBox(height: 8),
                                _buildTextField(controller: emailController, hint: "Enter your registered email", icon: Icons.email_outlined, error: emailError),
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: isLoading ? null : _verifyEmail,
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF003087), minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                                  child: isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Verify Email", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                              ],
                              if (emailVerified) ...[
                                _buildSuccessBanner(),
                                const SizedBox(height: 20),
                                _buildPasswordField(controller: newPassController, label: "New Password", hint: "Enter new password", show: showNew, error: newPassError, icon: Icons.lock_outline, onToggle: () => setState(() => showNew = !showNew)),
                                const SizedBox(height: 16),
                                _buildPasswordField(controller: confirmPassController, label: "Confirm New Password", hint: "Re-enter new password", show: showConfirm, error: confirmPassError, icon: Icons.lock_outlined, onToggle: () => setState(() => showConfirm = !showConfirm)),
                                const SizedBox(height: 24),
                                ElevatedButton(
                                  onPressed: isLoading ? null : _resetPassword,
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF003087), minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                                  child: isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Reset Password", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text("Back to Sign In", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w500))),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) => Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.white));
  
  Widget _buildTextField({required TextEditingController controller, required String hint, required IconData icon, required String error}) => TextField(
    controller: controller,
    style: const TextStyle(color: Colors.white),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.white70),
      prefixIcon: Icon(icon, color: Colors.white70),
      errorText: error.isEmpty ? null : error,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white30)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white30)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white, width: 2)),
    ),
  );

  Widget _buildSuccessBanner() => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(10)),
    child: Row(children: [const Icon(Icons.check_circle, color: Colors.greenAccent, size: 18), const SizedBox(width: 8), Expanded(child: Text("Email verified", style: const TextStyle(color: Colors.white, fontSize: 13)))]),
  );

  Widget _buildPasswordField({required TextEditingController controller, required String label, required String hint, required bool show, required String error, required IconData icon, required VoidCallback onToggle}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _buildLabel(label),
      const SizedBox(height: 8),
      TextField(
        controller: controller,
        obscureText: !show,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white70),
          prefixIcon: Icon(icon, color: Colors.white70),
          suffixIcon: IconButton(icon: Icon(show ? Icons.visibility : Icons.visibility_off, color: Colors.white70), onPressed: onToggle),
          errorText: error.isEmpty ? null : error,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white30)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white30)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Colors.white, width: 2)),
        ),
      ),
    ]);
  }
}