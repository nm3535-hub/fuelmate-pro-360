import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/session_service.dart';

class SessionDetector extends ConsumerWidget {
  final Widget child;

  const SessionDetector({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _notifyActivity(ref),
      onPointerMove: (_) => _notifyActivity(ref),
      onPointerUp: (_) => _notifyActivity(ref),
      child: child,
    );
  }

  void _notifyActivity(WidgetRef ref) {
    ref.read(sessionServiceProvider).userActivityDetected();
  }
}
