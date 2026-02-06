import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/alert_model.dart';
import '../../../../data/repositories/alert_repository.dart';

// Repository Provider
final alertRepositoryProvider = Provider<AlertRepository>((ref) {
  return AlertRepository();
});

// Alert List Provider
final alertListProvider = StreamProvider<List<AlertModel>>((ref) async* {
  final repository = ref.watch(alertRepositoryProvider);
  
  while (true) {
    final alerts = await repository.getActiveAlerts();
    yield alerts;
    await Future.delayed(const Duration(seconds: 30)); // Refresh every 30 seconds
  }
});

// Unread Count Provider
final unreadAlertCountProvider = StreamProvider<int>((ref) async* {
  final repository = ref.watch(alertRepositoryProvider);
  
  while (true) {
    final count = await repository.getUnreadCount();
    yield count;
    await Future.delayed(const Duration(seconds: 30)); // Refresh every 30 seconds
  }
});

// Alert Controller
class AlertController extends StateNotifier<AsyncValue<void>> {
  final AlertRepository _repository;

  AlertController(this._repository) : super(const AsyncValue.data(null));

  Future<void> markAsRead(int id) async {
    state = const AsyncValue.loading();
    try {
      await _repository.markAsRead(id);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> markAllAsRead() async {
    state = const AsyncValue.loading();
    try {
      await _repository.markAllAsRead();
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteAlert(int id) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteAlert(id);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> checkAndGenerateAlerts() async {
    try {
      await _repository.checkAndGenerateAlerts();
    } catch (e) {
      // Silent fail for background task
    }
  }
}

final alertControllerProvider = StateNotifierProvider<AlertController, AsyncValue<void>>((ref) {
  final repository = ref.watch(alertRepositoryProvider);
  return AlertController(repository);
});
