import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/auth/presentation/controllers/auth_controller.dart';

final sessionServiceProvider = Provider((ref) => SessionService(ref));

class SessionService {
  final Ref _ref;
  Timer? _timer;
  static const int _timeoutDuration = 15; // Minutes

  SessionService(this._ref);

  void startSession() {
    _resetTimer();
  }

  void stopSession() {
    _timer?.cancel();
    _timer = null;
  }

  void _resetTimer() {
    _timer?.cancel();
    _timer = Timer(const Duration(minutes: _timeoutDuration), _handleTimeout);
  }

  void _handleTimeout() {
    print("Session Timed Out due to Inactivity");
    _ref.read(authControllerProvider.notifier).logout();
  }

  void userActivityDetected() {
    // Only reset if session is active (user is logged in)
    if (_ref.read(currentUserProvider) != null) {
      _resetTimer();
    }
  }
}
