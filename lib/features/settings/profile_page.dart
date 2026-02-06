import 'package:flutter/material.dart';
import '../auth/presentation/screens/login_page.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/theme_provider.dart';

class ProfilePage extends ConsumerWidget {
  final String userRole; // "Admin", "Manager", "Accountant"

  const ProfilePage({super.key, required this.userRole});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isAdmin = userRole == "Admin";
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF121212)
          : const Color(0xFFF5F7FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Profile & Settings",
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),

            // 1. PROFILE CARD
            _buildSectionCard(
              context,
              title: "User Profile",
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.blue[100],
                    child: const Icon(
                      Icons.person,
                      size: 40,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userRole,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        "ABC Filling Station",
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 5),
                      Chip(
                        label: Text(
                          isAdmin ? "Full Access" : "Restricted Access",
                        ),
                        backgroundColor: isAdmin
                            ? Colors.green[100]
                            : Colors.orange[100],
                        labelStyle: TextStyle(
                          color: isAdmin
                              ? Colors.green[800]
                              : Colors.orange[800],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // 2. ADMIN CONTROL (Sirf Admin ko dikhega)
            if (isAdmin) ...[
              const Text(
                "Master Control (Admin Only)",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 10),
              _buildSectionCard(
                context,
                title: "User Management",
                child: Column(
                  children: [
                    _buildListTile(
                      Icons.person_add,
                      "Add New User",
                      "Create Manager or Accountant ID",
                      onTap: () {},
                    ),
                    const Divider(),
                    _buildListTile(
                      Icons.manage_accounts,
                      "Manage Roles",
                      "Edit permissions",
                      onTap: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],

            // 3. PRODUCT SETTINGS (Sabke liye, lekin Key update restricted ho sakti hai)
            const Text(
              "System Settings",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 10),
            _buildSectionCard(
              context,
              title: "License & Product",
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text(
                      "Dark Mode",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: const Text("Switch app theme"),
                    value: isDark,
                    onChanged: (val) {
                      ref.read(themeProvider.notifier).toggleTheme();
                    },
                    secondary: Icon(
                      isDark ? Icons.dark_mode : Icons.light_mode,
                      color: Colors.blueAccent,
                    ),
                  ),
                  const Divider(),
                  _buildListTile(
                    Icons.vpn_key,
                    "Update Product Key",
                    "Current License: Valid till Jan 2027",
                    onTap: () => _showUpdateKeyDialog(context),
                    isDestructive: false,
                  ),
                  const Divider(),
                  _buildListTile(
                    Icons.cloud_upload,
                    "Backup Data",
                    "Last backup: Today 10:00 AM",
                    onTap: () {},
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // 4. LOGOUT BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  // Logout Logic: Clear data and go to Login
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (c) => LoginPage(),
                    ), // Wapas Login par
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.logout),
                label: const Text("Secure Logout"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widgets ---
  Widget _buildSectionCard(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildListTile(
    IconData icon,
    String title,
    String subtitle, {
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDestructive ? Colors.red[50] : Colors.blue[50],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: isDestructive ? Colors.red : Colors.blueAccent,
        ),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  void _showUpdateKeyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Update Product Key"),
        content: const TextField(
          decoration: InputDecoration(
            hintText: "Enter New Key (XXXX-XXXX)",
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }
}
