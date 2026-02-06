import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/app_state/app_state_manager.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  bool _isLoading = false;

  Future<void> _startTrial() async {
    setState(() => _isLoading = true);
    // Simulate a small delay for better UX
    await Future.delayed(const Duration(milliseconds: 800));

    await ref.read(appStateManagerProvider.notifier).startTrial();

    // Navigation is handled by main.dart listening to state changes
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(40),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Logo
              Image.asset(
                'assets/image/logo_fuelmate_pro_360_white.png',
                height: 80,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.local_gas_station,
                  size: 80,
                  color: Color(0xFF1F3C88),
                ),
              ),
              const SizedBox(height: 24),

              const Text(
                "Welcome to Fuelmate Pro 360",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F3C88),
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                "Smart Fuel Management System",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),

              const SizedBox(height: 40),

              // Features List
              _buildFeatureItem(
                Icons.analytics,
                "Complete Day Business & Accounting",
              ),
              _buildFeatureItem(
                Icons.local_gas_station,
                "Tank & Nozzle Management",
              ),
              _buildFeatureItem(Icons.receipt_long, "GST Invoicing & Reports"),
              _buildFeatureItem(
                Icons.lock_clock,
                "7-Day Full Feature Free Trial",
              ),

              const SizedBox(height: 40),

              // CTA
              if (_isLoading)
                const CircularProgressIndicator()
              else
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _startTrial,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1F3C88),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 4,
                    ),
                    child: const Text(
                      "Start 7-Day Free Trial",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 20),
              const Text(
                "No credit card required. No data lock-in.",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.green, size: 20),
          const SizedBox(width: 12),
          Text(
            text,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
