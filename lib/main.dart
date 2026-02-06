import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fuelmate_pro_360/features/dashboard/dashboard_page.dart';
import 'package:fuelmate_pro_360/features/master/presentation/screens/credit_party_master_screen.dart';
import 'package:fuelmate_pro_360/features/settings/presentation/screens/settings_hub_screen.dart';

import 'core/app_state/app_state_provider.dart';

import 'features/auth/presentation/screens/login_page.dart';
import 'features/auth/presentation/screens/welcome_screen.dart';
import 'features/license/presentation/screens/activation_screen.dart';
import 'features/invoicing/presentation/screens/invoice_hub_screen.dart';
import 'features/invoicing/presentation/screens/invoice_hub_screen.dart';
import 'features/invoicing/presentation/screens/consolidated_invoice_screen.dart';
import 'features/day_business/presentation/screens/daily_price_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: FuelmateApp()));
}

class FuelmateApp extends StatelessWidget {
  const FuelmateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fuelmate Pro 360',
      debugShowCheckedModeBanner: false,
      routes: {
        '/dashboard': (_) => const DashboardPage(),
        '/settings': (_) => const SettingsHubScreen(),
        '/credit-party-master': (_) => const CreditPartyMasterScreen(),
        '/invoice-hub': (_) => const InvoiceHubScreen(),
        '/invoice-hub': (_) => const InvoiceHubScreen(),
        '/consolidated': (_) => const ConsolidatedInvoiceScreen(),
        '/daily_price_update': (_) => const DailyPriceUpdateScreen(),
      },
      home: Consumer(
        builder: (context, ref, _) {
          final appState = ref.watch(appStateProvider);
          switch (appState) {
            case AppState.loading:
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            case AppState.firstRunTrial:
              return const WelcomeScreen();
            case AppState.trialActive:
            case AppState.licensedActive:
              return const LoginPage();
            case AppState.trialExpired:
            case AppState.licenseInvalid:
            case AppState.machineMismatch:
              return const ActivationScreen();
          }
        },
      ),
    );
  }
}
