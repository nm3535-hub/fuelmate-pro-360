import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

// --- IMPORTS (Ensure these exist in your project) ---
import '../license/presentation/widgets/trial_banner_widget.dart';
import 'presentation/widgets/alert_drawer.dart';
import 'presentation/controllers/alert_controller.dart';
import '../../core/providers/theme_provider.dart';
import '../invoicing/presentation/screens/invoice_hub_screen.dart'; 
import '../invoicing/presentation/screens/consolidated_invoice_screen.dart'; 
import '../invoicing/presentation/screens/pending_sales_screen.dart'; 
import '../invoicing/presentation/screens/invoice_register_screen.dart'; 
import '../settings/presentation/screens/settings_hub_screen.dart'; // [UPDATED] Point to Hub
import '../day_business/presentation/widgets/fuel_sale_widget.dart'; // [NEW] Real Fuel Logic
import '../auth/presentation/screens/user_management_screen.dart'; // [NEW] For Profile Menu
import '../auth/presentation/controllers/auth_controller.dart'; // Need auth for logout/user info

// --- MOCK PROVIDERS REMOVED ---

class DashboardPage extends ConsumerStatefulWidget {
  final String userRole;
  const DashboardPage({super.key, this.userRole = "Admin"});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  // --- HYBRID NAVIGATION STATE ---
  String _mainModule = "Dashboard"; // Top Bar Selection
  String _subModule = "Overview"; // Left Sidebar Selection

  // Colors
  final Color brandBlue = const Color(0xFF1F3C88);
  final Color brandGold = const Color(0xFFF9A825);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(alertControllerProvider.notifier).checkAndGenerateAlerts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      backgroundColor: isDark
          ? const Color(0xFF121212)
          : const Color(0xFFF0F2F5),
      endDrawer: const AlertDrawer(),
      body: Column(
        children: [
          const TrialBannerWidget(),
          // 1. TOP HEADER (Modules)
          _buildTopHeader(isDark),

          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 2. DYNAMIC SIDEBAR (Based on Top Selection)
                _buildSidebar(isDark),

                // 3. DYNAMIC CONTENT BODY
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
          _buildFooter(isDark),
        ],
      ),
    );
  }

  // ==========================================
  // 1. TOP HEADER (MAIN MODULES)
  // ==========================================
  Widget _buildTopHeader(bool isDark) {
    return Container(
      height: 70,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border(
          bottom: BorderSide(
            color: isDark ? Colors.white12 : const Color(0xFFE0E0E0),
          ),
        ),
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/logo_fuelmate_pro_360_white.png',
            height: 40,
            errorBuilder: (c, e, s) =>
                Icon(Icons.local_gas_station, size: 35, color: brandBlue),
          ),
          const SizedBox(width: 15),
          Text(
            "Fuelmate Pro",
            style: TextStyle(
              color: brandBlue,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const Spacer(),

          // --- TOP NAVIGATION TABS ---
          _buildTopNavTab("Dashboard", Icons.dashboard, isDark),
          _buildTopNavTab(
            "Day Business",
            Icons.sunny,
            isDark,
          ), 
          
          if (["Admin", "Manager", "Accountant"].contains(widget.userRole))
             _buildTopNavTab("Invoices", Icons.receipt_long, isDark),

          _buildTopNavTab("Accounts", Icons.account_balance_wallet, isDark),
          _buildTopNavTab("Reports", Icons.bar_chart, isDark),
          
          // [REMOVED] Master Data from Top Bar as per Strict ERP Rules

          const SizedBox(width: 20),
          _buildProfileMenu(isDark), // [UPDATED] Profile Menu
        ],
      ),
    );
  }

  Widget _buildTopNavTab(String title, IconData icon, bool isDark) {
    bool isSelected = _mainModule == title;
    return InkWell(
      onTap: () {
        setState(() {
          _mainModule = title;
          // Reset Submodule based on Main Module
          if (title == "Day Business") {
            _subModule = "Fuel Sales";
          } else if (title == "Accounts") {
            _subModule = "Credit Sales";
          } else if (title == "Invoices") { 
            _subModule = "Invoice Hub";
          } else {
            _subModule = "Overview";
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 22),
        decoration: BoxDecoration(
          border: isSelected
              ? Border(bottom: BorderSide(color: brandBlue, width: 3))
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: isSelected ? brandBlue : Colors.grey),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                color: isSelected ? brandBlue : Colors.grey[700],
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // 2. DYNAMIC SIDEBAR (SUB MODULES)
  // ==========================================
  Widget _buildSidebar(bool isDark) {
    List<Widget> items = [];

    // LOGIC: Sidebar items change based on _mainModule
    if (_mainModule == "Dashboard") {
      items = [
        _sidebarItem("Overview", Icons.dashboard, isDark),
        _sidebarItem("Notifications", Icons.notifications, isDark),
      ];
    } else if (_mainModule == "Day Business") {
      items = [
        _sectionTitle("Shift Operations"),
        _sidebarItem(
          "Fuel Sales",
          Icons.local_gas_station,
          isDark,
        ),
        _sidebarItem("Lubricant Sales", Icons.water_drop, isDark),
        _sidebarItem("Stock Entry", Icons.input, isDark),
        _sectionTitle("Collections"),
        _sidebarItem("Credit Sales", Icons.credit_score, isDark),
        _sidebarItem("Card / Swipe", Icons.payment, isDark),
        _sidebarItem("Expense", Icons.money_off, isDark),
        _sidebarItem("Emp Recovery", Icons.badge, isDark),
        _sidebarItem("Recovery", Icons.undo, isDark),
      ];
    } else if (_mainModule == "Accounts") {
      items = [
        _sidebarItem("Ledger", Icons.menu_book, isDark),
        _sidebarItem("Credit Sales", Icons.credit_score, isDark),
        _sidebarItem("Payments", Icons.payment, isDark),
      ];
    } else if (_mainModule == "Invoices") { 
      items = [
         _sidebarItem("Pending Sales", Icons.pending_actions, isDark),
         _sidebarItem("Consolidated Inv", Icons.receipt, isDark),
         _sidebarItem("Direct Invoice", Icons.description, isDark),
         _sidebarItem("Invoice Register", Icons.list_alt, isDark),
      ];
    } 
    // [REMOVED] Master Data Sidebar logic

    return Container(
      width: 220,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        border: Border(
          right: BorderSide(
            color: isDark ? Colors.white12 : const Color(0xFFE0E0E0),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        children: [
          ...items,
          // [REMOVED] Settings from Sidebar as per Strict ERP Rules
        ],
      ),
    );
  }

  Widget _sidebarItem(
    String title,
    IconData icon,
    bool isDark, {
    VoidCallback? onTap,
  }) {
    bool isActive = _subModule == title;
    return ListTile(
      leading: Icon(icon, size: 20, color: isActive ? brandBlue : Colors.grey),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          color: isActive
              ? brandBlue
              : (isDark ? Colors.white : Colors.black87),
          fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      tileColor: isActive ? brandBlue.withOpacity(0.05) : null,
      onTap: onTap ?? () => setState(() => _subModule = title),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          color: Colors.grey,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ==========================================
  // 3. BODY CONTENT ROUTER
  // ==========================================
  Widget _buildBodyContent(bool isDark) {
    // 1. DASHBOARD OVERVIEW
    if (_mainModule == "Dashboard") {
      return _buildDashboardWidget(isDark);
    }

    // 2. DAY BUSINESS TILES (Overview)
    if (_mainModule == "Day Business" && _subModule == "Overview") {
      return _buildDayBusinessTiles(); 
    }

    // 3. FUEL SALES
    if (_mainModule == "Day Business" && _subModule == "Fuel Sales") {
      return const FuelSaleWidget(); // [UPDATED] Real Logic
    }

    // 4. INVOICE HUB WIRING
    if (_mainModule == "Invoices") {
      if (_subModule == "Pending Sales") return const PendingSalesScreen();
      if (_subModule == "Consolidated Inv") return const ConsolidatedInvoiceScreen();
      if (_subModule == "Direct Invoice") return const InvoiceHubScreen();
      if (_subModule == "Invoice Register") return const InvoiceRegisterScreen();
      return const InvoiceHubScreen(); 
    }

    // 5. OTHER PLACEHOLDERS
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.construction, size: 60, color: Colors.grey[300]),
          const SizedBox(height: 20),
          Text(
            "Module: $_mainModule > $_subModule",
            style: const TextStyle(fontSize: 18, color: Colors.grey),
          ),
          const Text(
            "Coming Soon in Next Update",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }

  // --- EXISTING DASHBOARD WIDGET ---
  Widget _buildDashboardWidget(bool isDark) {
    return Center(
      child: Text("Dashboard Overview (Your existing tanks & charts)"),
    );
  }

  Widget _buildBreadcrumb(bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      color: isDark ? Colors.white10 : Colors.grey[100],
      child: Text(
        "$_mainModule  /  $_subModule",
        style: TextStyle(color: brandBlue, fontWeight: FontWeight.bold),
      ),
    );
  }

  // --- [UPDATED] PROFILE MENU ---
  Widget _buildProfileMenu(bool isDark) {
    return PopupMenuButton<String>(
      offset: const Offset(0, 50),
      child: CircleAvatar(
        radius: 18,
        backgroundColor: Colors.grey[200],
        child: const Icon(Icons.person, color: Colors.grey),
      ),
      onSelected: (value) {
        if (value == "Settings") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsHubScreen()),
          );
        } else if (value == "UserManagement") {
            Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const UserManagementScreen()),
          );
        } else if (value == "Logout") {
           // Implement Logout Logic
           ref.read(authControllerProvider.notifier).logout();
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          enabled: false,
          child: Text("USER PROFILE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey)),
        ),
         const PopupMenuItem(
          value: "Profile",
          child: Row(
            children: [
              Icon(Icons.person, size: 18, color: Colors.blue),
              SizedBox(width: 8),
              Text("My Profile"),
            ],
          ),
        ),
        const PopupMenuItem(
          value: "Settings", // The ONLY entry point for configuration
          child: Row(
             children: [
               Icon(Icons.settings, size: 18, color: Colors.grey),
               SizedBox(width: 8),
               Text("Settings"),
             ],
           ),
        ),
        if (widget.userRole == "Admin")
          const PopupMenuItem(
            value: "UserManagement", // Point to Admin
            child: Row(
              children: [
                Icon(Icons.admin_panel_settings, size: 18, color: Colors.orange),
                SizedBox(width: 8),
                Text("User Management"),
              ],
            ),
          ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: "Logout",
          child: Row(
            children: [
              Icon(Icons.logout, size: 18, color: Colors.red),
              SizedBox(width: 8),
              Text("Logout"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(bool isDark) {
    return Container(
      height: 25,
      width: double.infinity,
      color: brandBlue,
      alignment: Alignment.center,
      child: const Text(
        "Fuelmate Pro 360 © 2026",
        style: TextStyle(color: Colors.white, fontSize: 10),
      ),
    );
  }

  // ==========================================
  // 4. DAY BUSINESS TILES
  // ==========================================
  Widget _buildDayBusinessTiles() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Day Business Operations", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          Expanded(
             child: GridView.count(
               crossAxisCount: 3, 
               crossAxisSpacing: 20,
               mainAxisSpacing: 20,
               childAspectRatio: 1.5,
               children: [
                 _buildTile("Fuel Entry", Icons.local_gas_station, Colors.orange, () => setState(() => _subModule = "Fuel Sales")),
                 _buildTile("Credit Sales", Icons.credit_score, Colors.purple, () => setState(() => _subModule = "Credit Sales")), 
                 _buildTile("Expenses", Icons.money_off, Colors.red, () => setState(() => _subModule = "Expense")),
                 _buildTile("Stock Entry", Icons.input, Colors.teal, () => setState(() => _subModule = "Stock Entry")),
                 _buildTile("Payments", Icons.payment, Colors.green, () => setState(() => _subModule = "Card / Swipe")),
               ],
             ),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(String title, IconData icon, Color color, VoidCallback onTap) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
             Container(
               padding: const EdgeInsets.all(16),
               decoration: BoxDecoration(
                 color: color.withOpacity(0.1),
                 shape: BoxShape.circle,
               ),
               child: Icon(icon, color: color, size: 32),
             ),
             const SizedBox(height: 12),
             Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
//  NEW WIDGET: FUEL SALE ENTRY (The "6th Image" UI Logic)
//  This handles Date, Shift, Nozzle Loading, Calc, and Recent Trans.
// =============================================================================




