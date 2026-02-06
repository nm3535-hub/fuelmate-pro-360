@Deprecated('Do NOT use. Replaced by new DashboardPage in features/dashboard/')
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Animation aur blinking ke liye

// --- SARE IMPORTS ---
import '../../../master/presentation/controllers/asset_controller.dart';
import '../../../day_business/presentation/screens/shift_management_screen.dart';
import '../../../license/presentation/widgets/trial_banner_widget.dart';
import '../widgets/working_note_widget.dart';
import '../controllers/alert_controller.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/widgets/session_detector.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../data/models/user_model.dart';
import '../../../auth/presentation/screens/profile_screen.dart';
import '../../../auth/presentation/screens/user_management_screen.dart';
import '../../../settings/presentation/screens/settings_hub_screen.dart';
import '../../../auth/presentation/screens/login_page.dart' as import_login;

class DashboardPage extends ConsumerStatefulWidget {
  final String userRole;
  const DashboardPage({super.key, this.userRole = "Admin"});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage>
    with SingleTickerProviderStateMixin {
  String _mainModule = "Dashboard";
  String _subModule = "Overview";
  final int _tankStartIndex = 0;

  // Requirement: Blinking Light Logic
  late AnimationController _blinkController;

  @override
  void initState() {
    super.initState();
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(alertControllerProvider.notifier).checkAndGenerateAlerts();
    });
  }

  @override
  void dispose() {
    _blinkController.dispose();
    super.dispose();
  }

  Color _getTankColor(String productName) {
    productName = productName.toUpperCase();
    if (productName.contains("PETROL") || productName == "MS") {
      return Colors.orange;
    }
    if (productName.contains("DIESEL") || productName == "HSD") {
      return const Color(0xFF1A237E); // Dark Blue
    }
    if (productName.contains("SPEED") || productName.contains("POWER")) {
      return Colors.yellow[700]!;
    }
    if (productName.contains("TURBO") ||
        productName.contains("PREMIUM DIESEL")) {
      return Colors.lightBlue;
    }
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    throw Exception(
      'Old DashboardPage is deprecated and must not be used. '
      'Use new DashboardPage via /dashboard route.',
    );
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    // LISTEN FOR AUTO-LOGOUT OR SESSION CLEAR
    ref.listen<UserModel?>(currentUserProvider, (previous, next) {
      if (next == null) {
        // User logged out (or timed out)
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const import_login.LoginPage()),
          (route) => false,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Logged out successfully")),
        );
      }
    });

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF121212)
          : const Color(0xFFF5F7FA),
      body: Column(
        children: [
          const TrialBannerWidget(),
          _buildTopHeader(isDark),
          Expanded(
            child: SessionDetector(
              child: Row(
                children: [
                  _buildSidebar(isDark),
                  Expanded(
                    child: Column(
                      children: [
                        _buildBreadcrumb(isDark),
                        Expanded(child: _buildBodyContent(isDark)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildFooter(isDark),
        ],
      ),
    );
  }

  // FIXED TANK WIDGET: Requirement < 40% Blinking logic
  Widget _buildHorizontalTank(String name, String product, double percent) {
    bool isLowStock = percent < 0.40;
    Color fuelColor = _getTankColor(product);

    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
            const SizedBox(width: 8),
            // Requirement: Blinking Light Indicator
            FadeTransition(
              opacity: isLowStock
                  ? _blinkController
                  : const AlwaysStoppedAnimation(1.0),
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isLowStock ? Colors.red : Colors.green,
                  boxShadow: [
                    BoxShadow(
                      color: isLowStock
                          ? Colors.red.withOpacity(0.5)
                          : Colors.green.withOpacity(0.3),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 180,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.grey[300]!),
              ),
            ),
            Positioned(
              left: 0,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: AnimatedContainer(
                  duration: const Duration(seconds: 1),
                  width: 180 * percent,
                  height: 60,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [fuelColor.withOpacity(0.6), fuelColor],
                    ),
                  ),
                ),
              ),
            ),
            Text(
              "${(percent * 100).toInt()}%",
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Sidebar Layout with Hybrid Logic
  Widget _buildSidebar(bool isDark) {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border(
          right: BorderSide(color: isDark ? Colors.white12 : Colors.grey[200]!),
        ),
      ),
      child: ListView(
        children: [
          const SizedBox(height: 10),
          _sidebarItem(
            "Overview",
            Icons.dashboard,
            isActive: _subModule == "Overview",
          ),
          _sidebarItem("Notifications", Icons.notifications_none),
          const Divider(),
          _sidebarItem(
            "Settings",
            Icons.settings,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsHubScreen()),
              );
            },
          ),
          _sidebarItem(
            isDark ? "Light Mode" : "Dark Mode",
            isDark ? Icons.light_mode : Icons.dark_mode,
            onTap: () => ref.read(themeProvider.notifier).toggleTheme(),
          ),
        ],
      ),
    );
  }

  Widget _sidebarItem(
    String title,
    IconData icon, {
    bool isActive = false,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: isActive ? Colors.orange : Colors.blueGrey,
        size: 22,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
          fontSize: 14,
        ),
      ),
      onTap: onTap ?? () => setState(() => _subModule = title),
    );
  }

  Widget _buildTopHeader(bool isDark) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
      child: Row(
        children: [
          Image.asset(
            'assets/images/logo_fuelmate_pro_360_white.png',
            height: 45,
            errorBuilder: (c, e, s) => const Icon(
              Icons.local_gas_station,
              color: Color(0xFF1F3C88),
              size: 40,
            ),
          ),
          const Spacer(),
          _buildTopNavTab("Dashboard", Icons.analytics),
          _buildTopNavTab("Day Business", Icons.sunny),
          _buildTopNavTab("Reports", Icons.description),
          const SizedBox(width: 20),
          const SizedBox(width: 20),
          _buildUserMenu(isDark),
        ],
      ),
    );
  }

  Widget _buildUserMenu(bool isDark) {
    final user = ref.watch(currentUserProvider);
    final userInitials = user?.username.isNotEmpty == true
        ? user!.username[0].toUpperCase()
        : "U";

    return PopupMenuButton<String>(
      offset: const Offset(0, 50),
      child: CircleAvatar(
        backgroundColor: Colors.orange,
        child: Text(
          userInitials,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      itemBuilder: (context) {
        return [
          // Header (Non-clickable)
          PopupMenuItem<String>(
            enabled: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.username ?? "User",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  user?.role ?? "Role",
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Divider(),
              ],
            ),
          ),

          const PopupMenuItem(
            value: 'profile',
            child: Row(
              children: [
                Icon(Icons.person, size: 20),
                SizedBox(width: 8),
                Text("My Profile"),
              ],
            ),
          ),

          if (user?.role == 'Admin')
            const PopupMenuItem(
              value: 'users',
              child: Row(
                children: [
                  Icon(Icons.manage_accounts, size: 20),
                  SizedBox(width: 8),
                  Text("User Management"),
                ],
              ),
            ),

          const PopupMenuItem(
            value: 'logout',
            child: Row(
              children: [
                Icon(Icons.logout, size: 20, color: Colors.red),
                SizedBox(width: 8),
                Text("Logout", style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ];
      },
      onSelected: (value) {
        if (value == 'profile') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ProfileScreen()),
          );
        } else if (value == 'users') {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const UserManagementScreen()),
          );
        } else if (value == 'logout') {
          ref.read(authControllerProvider.notifier).logout();
          // Assuming main.dart redirects based on currentUserProvider state change
        }
      },
    );
  }

  Widget _buildTopNavTab(String title, IconData icon) {
    bool isSelected = _mainModule == title;
    return InkWell(
      onTap: () => setState(() => _mainModule = title),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isSelected ? Colors.orange : Colors.grey),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? Colors.orange : Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBodyContent(bool isDark) {
    if (_mainModule == "Dashboard") return _buildDashboardGrid(isDark);
    if (_mainModule == "Day Business") return const ShiftManagementScreen();
    // Placeholder for other modules
    return Center(child: Text("Module $_mainModule Loading..."));
  }

  Widget _buildDashboardGrid(bool isDark) {
    final tanksAsync = ref.watch(tankListProvider);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 7,
            child: Column(
              children: [
                // Tanks navigation logic (2 at a time)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white10 : Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: tanksAsync.when(
                    data: (tanks) {
                      var sorted = List.from(tanks)
                        ..sort(
                          (a, b) => (a.currentStock / a.capacity).compareTo(
                            b.currentStock / b.capacity,
                          ),
                        );
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: sorted.skip(_tankStartIndex).take(2).map((t) {
                          return _buildHorizontalTank(
                            t.name,
                            t.name,
                            t.currentStock / t.capacity,
                          );
                        }).toList(),
                      );
                    },
                    loading: () => const CircularProgressIndicator(),
                    error: (e, s) => Text("Error: $e"),
                  ),
                ),
                const SizedBox(height: 20),
                // Graph placeholder
                Container(
                  height: 300,
                  color: Colors.white,
                  child: const Center(child: Text("Sales Trend Graph")),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 3,
            child: Column(
              children: [
                _buildSidebarPanel("Today Sale", Icons.payments),
                const SizedBox(height: 20),
                const SizedBox(
                  height: 200,
                  child: WorkingNoteWidget(userId: 1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarPanel(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, size: 16),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const Divider(),
          const Text(
            "₹ 0.00",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreadcrumb(bool isDark) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(15),
    child: Text(
      "$_mainModule / $_subModule",
      style: const TextStyle(color: Colors.grey),
    ),
  );
  Widget _buildFooter(bool isDark) => Container(
    height: 30,
    width: double.infinity,
    color: const Color(0xFF1F3C88),
    child: const Center(
      child: Text(
        "Fuelmate Pro 360 © 2026",
        style: TextStyle(color: Colors.white, fontSize: 10),
      ),
    ),
  );
}
