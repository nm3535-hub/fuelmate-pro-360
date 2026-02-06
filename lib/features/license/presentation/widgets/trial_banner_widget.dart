import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/app_state/app_state_provider.dart';

class TrialBannerWidget extends ConsumerWidget {
  const TrialBannerWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appStateProvider);
    
    // Only show if trial is active
    if (appState != AppState.trialActive) {
      return const SizedBox.shrink();
    }
    
    // We can fetch days remaining from a provider or just calculate in build slightly dirty
    // Better to use a FutureBuilder or helper in manager
    final manager = ref.watch(appStateManagerProvider.notifier);
    
    return FutureBuilder<int>(
      future: manager.getTrialDaysRemaining(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        
        final days = snapshot.data!;
        
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
          color: days <= 2 ? Colors.redAccent : Colors.orangeAccent,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.info_outline, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Text(
                "Trial Version: $days Days Remaining",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 16),
              Text(
                "Activate anytime from Settings to remove this banner.",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
