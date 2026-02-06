import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import 'ro_settings_screen.dart';
import '../../../auth/presentation/screens/user_management_screen.dart'; 
import '../../../master/presentation/screens/product_master_screen.dart';
import '../../../master/presentation/screens/employee_master_screen.dart'; 
import '../../../master/presentation/screens/mpd_master_screen.dart';
import '../../../master/presentation/screens/asset_master_screen.dart'; 
import '../../../master/presentation/screens/party_master_screen.dart'; // [NEW] For Credit Party
import '../../../license/presentation/screens/activation_screen.dart'; 
import 'backup_screen.dart'; // [NEW] Backup

class SettingsHubScreen extends ConsumerWidget {
  const SettingsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Access Control
    final user = ref.watch(currentUserProvider);
    final isAdmin = user?.role.toLowerCase() == 'admin';
    
    // Theme State
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Settings & Configuration"),
        backgroundColor: const Color(0xFF1F3C88),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. RO PROFILE (GENERAL)
            _sectionHeader("General", isDark),
            _buildSettingsItem(
              context,
              title: "RO Profile",
              subtitle: "Manage Petrol Pump details, address, and compliance info.",
              icon: Icons.store,
              color: Colors.blue,
              isDark: isDark,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ROSettingsScreen()),
              ),
            ),
            
            const SizedBox(height: 20),

            // 2. DISPLAY & PREFERENCES (DARK MODE)
            _sectionHeader("Display & Preferences", isDark),
            Card(
              elevation: 2,
              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: SwitchListTile(
                title: Text("Dark Mode", style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
                subtitle: Text("Toggle application interface theme", style: TextStyle(color: isDark ? Colors.grey : Colors.black54)),
                secondary: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.dark_mode, color: Colors.deepPurple),
                ),
                value: isDark,
                onChanged: (val) {
                   ref.read(themeProvider.notifier).toggleTheme();
                },
              ),
            ),

            const SizedBox(height: 20),

            // 3. MASTER SETUP (ALL MASTERS)
            _sectionHeader("Master Setup", isDark),
            Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: Column(
                children: [
                   _buildMasterTile(
                    context,
                    "Credit Party Master", 
                    "Manage credit customers & limits",
                    Icons.people_alt,
                    Colors.green,
                    isDark,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const PartyMasterScreen()),
                    ),
                  ),
                  const Divider(height: 1, indent: 60),
                  
                  _buildMasterTile(
                    context,
                    "Product Master",
                    "Manage Fuel and Products",
                    Icons.water_drop,
                    Colors.orange,
                    isDark,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProductMasterScreen()),
                    ),
                  ),
                  const Divider(height: 1, indent: 60),
                  
                  _buildMasterTile(
                    context,
                    "Tank Master",
                    "Manage Fuel Tanks & Capacity",
                    Icons.propane_tank,
                    Colors.brown,
                    isDark,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AssetMasterScreen()), // AssetMaster handles Tanks
                    ),
                  ),
                   const Divider(height: 1, indent: 60),

                  _buildMasterTile(
                    context,
                    "Nozzle Master",
                    "Nozzle & Tank Mapping",
                    Icons.settings_input_component,
                    Colors.indigo,
                    isDark,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AssetMasterScreen()), // AssetMaster handles Nozzles
                    ),
                  ),
                  const Divider(height: 1, indent: 60),

                  _buildMasterTile(
                    context,
                    "MPD Master",
                    "Dispensing Units Config",
                    Icons.local_gas_station,
                    Colors.purple,
                    isDark,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const MpdMasterScreen()),
                    ),
                  ),
                  const Divider(height: 1, indent: 60),

                  _buildMasterTile(
                    context,
                    "DSM / Attendant Master",
                    "Manage Pump Attendants",
                    Icons.people,
                    Colors.blueGrey,
                    isDark,
                    () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const EmployeeMasterScreen()),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            
            // 4. ADMINISTRATION (Admin Only)
            if (isAdmin) ...[
              _sectionHeader("Administration", isDark),
              _buildSettingsItem(
                context,
                title: "User Management",
                subtitle: "Create, edit, and remove system users.",
                icon: Icons.manage_accounts,
                color: Colors.teal,
                isDark: isDark,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const UserManagementScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],

            // 5. SYSTEM
            _sectionHeader("System", isDark),
            _buildSettingsItem(
              context,
              title: "License & Activation",
              subtitle: "View license status and machine binding.",
              icon: Icons.verified_user,
              color: Colors.green,
              isDark: isDark,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ActivationScreen()),
              ),
            ),
            const SizedBox(height: 10),
            _buildSettingsItem(
              context,
              title: "Backup & Restore",
              subtitle: "Manage database backups.",
              icon: Icons.backup,
              color: Colors.grey,
              isDark: isDark,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BackupScreen()),
              ),
            ),
            
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 5),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.grey[400] : Colors.grey),
      ),
    );
  }

  Widget _buildSettingsItem(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black)),
        subtitle: Text(subtitle, style: TextStyle(color: isDark ? Colors.grey : Colors.black54)),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: isDark ? Colors.grey : Colors.grey[400],
        ),
        onTap: onTap,
      ),
    );
  }

  Widget _buildMasterTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    bool isDark,
    VoidCallback onTap,
  ) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black)),
      subtitle: Text(subtitle, style: TextStyle(fontSize: 12, color: isDark ? Colors.grey : Colors.black54)),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: isDark ? Colors.grey : Colors.grey[400],
      ),
      onTap: onTap,
    );
  }
}
