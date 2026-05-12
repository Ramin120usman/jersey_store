import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:halamadrid/view/profile/change_password_screen.dart';
import 'package:halamadrid/view/profile/help_support_screen.dart';
import 'package:halamadrid/view/login/login_screen.dart';
import 'package:halamadrid/view/refund_requast.dart';
import 'package:halamadrid/view/user_data.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, String> userData = {};
  bool isLoading = true;

  String? _avatarUrl;
  bool _uploadingImage = false;

  static const Color bgDark     = Color(0xFF0A0A0A);
  static const Color cardDark   = Color(0xFF1C1C1E);
  static const Color accentRed  = Color(0xFFE30613);
  static const Color goldAccent = Color(0xFFD4AF37);
  static const Color textWhite  = Colors.white;
  static const Color textMuted  = Color(0xFFB0B0B0);

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final data = await UserData.getAllData();
    final savedUrl = await UserData.getAvatarUrl();
    if (mounted) {
      setState(() {
        userData  = data;
        if (savedUrl != null && savedUrl.isNotEmpty) {
          _avatarUrl = savedUrl;
        }
        isLoading = false;
      });
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null) return;

    setState(() => _uploadingImage = true);

    try {
      final bytes = await picked.readAsBytes();

      final email = await UserData.currentEmail();
      if (email == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not logged in')),
        );
        return;
      }

      final safeEmail = email.replaceAll('@', '_').replaceAll('.', '_');
      final filePath = '$safeEmail/avatar.jpg';

      await Supabase.instance.client.storage
          .from('jerseyApp')
          .uploadBinary(filePath, bytes,
              fileOptions: const FileOptions(
                  upsert: true, contentType: 'image/jpeg'));

      final url = Supabase.instance.client.storage
          .from('jerseyApp')
          .getPublicUrl(filePath);

      final finalUrl = '$url?t=${DateTime.now().millisecondsSinceEpoch}';
      await UserData.saveAvatarUrl(url);

      setState(() {
        _avatarUrl = finalUrl;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e'), backgroundColor: accentRed),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingImage = false);
    }
  }

  Future<void> _deleteAvatar() async {
    final email = await UserData.currentEmail();
    if (email == null) return;

    setState(() => _uploadingImage = true);
    try {
      final safeEmail = email.replaceAll('@', '_').replaceAll('.', '_');
      final filePath = '$safeEmail/avatar.jpg';

      await Supabase.instance.client.storage
          .from('jerseyApp')
          .remove([filePath]);

      await UserData.saveAvatarUrl('');

      setState(() => _avatarUrl = null);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile picture removed')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Remove failed: $e'), backgroundColor: accentRed),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingImage = false);
    }
  }

  void _showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: cardDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: textMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined, color: goldAccent),
              title: const Text('Change Photo',
                  style: TextStyle(color: textWhite, fontWeight: FontWeight.w500)),
              onTap: () {
                Navigator.pop(ctx);
                _pickAndUploadAvatar();
              },
            ),
            if (_avatarUrl != null) ...[
              const Divider(height: 1, color: Colors.white12, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: accentRed),
                title: const Text('Remove Photo',
                    style: TextStyle(color: accentRed, fontWeight: FontWeight.w500)),
                onTap: () {
                  Navigator.pop(ctx);
                  _deleteAvatar();
                },
              ),
            ],
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  String get _initials {
    final name = userData["name"] ?? "";
    if (name.isEmpty) return "RM";
    final parts = name.trim().split(" ");
    if (parts.length >= 2) {
      return "${parts[0][0]}${parts[1][0]}".toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  String get _joinedFormatted {
    final raw = userData["joinedDate"] ?? "";
    if (raw.isEmpty) return "Recently joined";
    try {
      final date = DateTime.parse(raw);
      const months = ["Jan","Feb","Mar","Apr","May","Jun",
                      "Jul","Aug","Sep","Oct","Nov","Dec"];
      return "Joined ${months[date.month - 1]} ${date.year}";
    } catch (_) {
      return "Recently joined";
    }
  }

  void _showRateUsDialog() {
    double userRating = 5.0;
    final feedbackController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Rate Us",
            style: TextStyle(color: textWhite, fontWeight: FontWeight.bold)),
        content: StatefulBuilder(
          builder: (context, setStateDialog) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("How would you rate your experience?",
                    style: TextStyle(color: textMuted)),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    return IconButton(
                      icon: Icon(
                        index < userRating ? Icons.star : Icons.star_border,
                        color: goldAccent,
                        size: 40,
                      ),
                      onPressed: () =>
                          setStateDialog(() => userRating = index + 1),
                    );
                  }),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: feedbackController,
                  maxLines: 4,
                  style: const TextStyle(color: textWhite),
                  decoration: InputDecoration(
                    hintText: "Write your feedback (optional)",
                    hintStyle: TextStyle(color: textMuted),
                    filled: true,
                    fillColor: bgDark,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          BorderSide(color: accentRed.withOpacity(0.3)),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Cancel", style: TextStyle(color: textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: accentRed),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text("Thank you for your feedback! ❤️"),
                  backgroundColor: accentRed,
                ),
              );
            },
            child: const Text("Submit",
                style: TextStyle(
                    color: textWhite, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showLanguageRegionDialog() {
    String selectedLanguage = "English";
    String selectedRegion   = "India";
    final languages = ["English", "हिन्दी", "Español", "日本語"];
    final regions   = ["India", "United States", "Spain", "Japan"];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Language & Region",
            style: TextStyle(color: textWhite, fontWeight: FontWeight.bold)),
        content: StatefulBuilder(
          builder: (context, setStateDialog) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Select Language",
                    style: TextStyle(color: goldAccent)),
                DropdownButton<String>(
                  value: selectedLanguage,
                  dropdownColor: cardDark,
                  isExpanded: true,
                  style: TextStyle(color: textWhite),
                  items: languages
                      .map((lang) =>
                          DropdownMenuItem(value: lang, child: Text(lang)))
                      .toList(),
                  onChanged: (value) =>
                      setStateDialog(() => selectedLanguage = value!),
                ),
                const SizedBox(height: 20),
                const Text("Select Region",
                    style: TextStyle(color: goldAccent)),
                DropdownButton<String>(
                  value: selectedRegion,
                  dropdownColor: cardDark,
                  isExpanded: true,
                  style: TextStyle(color: textWhite),
                  items: regions
                      .map((reg) =>
                          DropdownMenuItem(value: reg, child: Text(reg)))
                      .toList(),
                  onChanged: (value) =>
                      setStateDialog(() => selectedRegion = value!),
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Cancel", style: TextStyle(color: textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: goldAccent),
            onPressed: () => Navigator.pop(ctx),
            child: Text("Save",
                style: TextStyle(
                    color: bgDark, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(String field, String currentValue) {
    final controller = TextEditingController(text: currentValue);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardDark,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
            "Edit ${field[0].toUpperCase()}${field.substring(1)}",
            style: TextStyle(color: textWhite)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: textWhite),
          decoration: InputDecoration(
            hintText: "Enter your $field",
            hintStyle: TextStyle(color: textMuted),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10)),
            filled: true,
            fillColor: bgDark,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Cancel", style: TextStyle(color: textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: goldAccent),
            onPressed: () async {
              await UserData.update(field, controller.text.trim());
              Navigator.pop(ctx);
              _loadUser();
            },
            child: Text("Save",
                style: TextStyle(
                    color: bgDark, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: cardDark,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Logout",
            style: TextStyle(color: textWhite)),
        content: const Text("Are you sure you want to logout?",
            style: TextStyle(color: textMuted)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text("Cancel", style: TextStyle(color: textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: accentRed),
            onPressed: () async {
              await UserData.logout();
              Navigator.pop(ctx);
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text("Logout",
                style: TextStyle(color: textWhite)),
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
        elevation: 0,
        automaticallyImplyLeading: false,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        title: const _RealMadridLogo(),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: accentRed),
            tooltip: "Logout",
            onPressed: _handleLogout,
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(color: goldAccent))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 28, horizontal: 20),
                    decoration: BoxDecoration(
                      color: cardDark,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: accentRed.withOpacity(0.3), width: 1),
                    ),
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: goldAccent, width: 3),
                              ),
                            ),
                            GestureDetector(
                              onTap: _pickAndUploadAvatar,
                              child: CircleAvatar(
                                radius: 36,
                                backgroundColor: bgDark,
                                backgroundImage: _avatarUrl != null
                                    ? NetworkImage(_avatarUrl!) as ImageProvider
                                    : null,
                                child: _uploadingImage
                                    ? const CircularProgressIndicator(color: goldAccent)
                                    : (_avatarUrl == null)
                                        ? Text(
                                            _initials,
                                            style: const TextStyle(
                                                color: goldAccent,
                                                fontSize: 26,
                                                fontWeight: FontWeight.bold),
                                          )
                                        : null,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: GestureDetector(
                                onTap: _showAvatarOptions,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: accentRed,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: bgDark, width: 2),
                                  ),
                                  child: const Icon(Icons.camera_alt,
                                      color: Colors.white, size: 14),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(userData["name"] ?? "User",
                            style: const TextStyle(
                                color: textWhite,
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text(userData["email"] ?? "",
                            style:
                                TextStyle(color: textMuted, fontSize: 13)),
                        const SizedBox(height: 4),
                        Text(_joinedFormatted,
                            style: TextStyle(
                                color: goldAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w500)),
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () => _showEditDialog(
                              "name", userData["name"] ?? ""),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: goldAccent),
                            foregroundColor: goldAccent,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20)),
                          ),
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text("Edit Profile"),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  _SectionCard(
                    title: "Contact Information",
                    child: Column(children: [
                      _EditableTile(
                        icon: Icons.email_outlined,
                        label: "EMAIL",
                        value: userData["email"]?.isNotEmpty == true
                            ? userData["email"]!
                            : "Not set",
                        onEdit: () => _showEditDialog(
                            "email", userData["email"] ?? ""),
                      ),
                      const Divider(
                          height: 1,
                          color: Colors.white24,
                          indent: 52),
                      _EditableTile(
                        icon: Icons.phone_outlined,
                        label: "PHONE",
                        value: userData["phone"]?.isNotEmpty == true
                            ? userData["phone"]!
                            : "Tap to add phone",
                        onEdit: () => _showEditDialog(
                            "phone", userData["phone"] ?? ""),
                      ),
                    ]),
                  ),

                  const SizedBox(height: 20),

                  _SectionCard(
                    title: "Account Settings",
                    child: Column(children: [
                      _SettingsTile(
                        icon: Icons.help_outline,
                        label: "Help & Support",
                        onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const HelpSupportScreen())),
                      ),
                      const Divider(
                          height: 1, color: Colors.white24, indent: 52),

                      _SettingsTile(
                        icon: Icons.lock_outline,
                        label: "Change Password",
                        onTap: () async {
                          await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const ChangePasswordScreen()));
                          _loadUser();
                        },
                      ),
                      const Divider(
                          height: 1, color: Colors.white24, indent: 52),

                      _SettingsTile(
                        icon: Icons.language_outlined,
                        label: "Language & Region",
                        onTap: _showLanguageRegionDialog,
                      ),
                      const Divider(
                          height: 1, color: Colors.white24, indent: 52),

                      _SettingsTile(
                        icon: Icons.star_outline,
                        label: "Rate Us",
                        onTap: _showRateUsDialog,
                      ),
                      const Divider(
                          height: 1, color: Colors.white24, indent: 52),

                      _SettingsTile(
                        icon: Icons.currency_rupee,
                        label: "Refund",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const RefundRequestScreen()),
                        ),
                      ),
                    ]),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2A0000), Color(0xFF1A0000)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: accentRed.withOpacity(0.4)),
                    ),
                    child: Row(children: [
                      Icon(Icons.workspace_premium,
                          color: goldAccent, size: 40),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            const Text("Real Madrid Member",
                                style: TextStyle(
                                    color: textWhite,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                            const SizedBox(height: 4),
                            Text(
                              "Welcome, ${userData["name"]?.split(" ").first ?? "Fan"}! Enjoy exclusive offers.",
                              style: TextStyle(
                                  color: textMuted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ]),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _handleLogout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentRed.withOpacity(0.15),
                        foregroundColor: accentRed,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                              color: accentRed.withOpacity(0.5)),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(Icons.logout),
                      label: const Text("Logout",
                          style:
                              TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}


class _RealMadridLogo extends StatelessWidget {
  const _RealMadridLogo();
  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('REAL',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 11,
                letterSpacing: 2)),
        Text('MADRID',
            style: TextStyle(
                color: Color(0xFFE30613),
                fontWeight: FontWeight.w900,
                fontSize: 11,
                letterSpacing: 2,
                height: 1.1)),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFFD4AF37))),
          ),
          child,
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _EditableTile extends StatelessWidget {
  final IconData icon;
  final String   label;
  final String   value;
  final VoidCallback onEdit;

  const _EditableTile(
      {required this.icon,
      required this.label,
      required this.value,
      required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFD4AF37)),
      title: Text(label,
          style: const TextStyle(
              fontSize: 11,
              color: Color(0xFFB0B0B0),
              fontWeight: FontWeight.w600,
              letterSpacing: 1)),
      subtitle: Text(value,
          style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontWeight: FontWeight.w500)),
      trailing: IconButton(
          icon: const Icon(Icons.edit_outlined,
              size: 18, color: Color(0xFFB0B0B0)),
          onPressed: onEdit),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String   label;
  final VoidCallback onTap;

  const _SettingsTile(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFD4AF37)),
      title: Text(label,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.white)),
      trailing:
          const Icon(Icons.chevron_right, color: Color(0xFFB0B0B0)),
      onTap: onTap,
    );
  }
}