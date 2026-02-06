import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/working_note_model.dart';
import '../../../../data/repositories/working_note_repository.dart';

// Repository Provider
final workingNoteRepositoryProvider = Provider<WorkingNoteRepository>((ref) {
  return WorkingNoteRepository();
});

// Today's Note Provider
final todayNoteProvider = FutureProvider<WorkingNoteModel?>((ref) async {
  final repository = ref.watch(workingNoteRepositoryProvider);
  return await repository.getTodayNote();
});

// Working Note Controller
class WorkingNoteController extends StateNotifier<AsyncValue<void>> {
  final WorkingNoteRepository _repository;

  WorkingNoteController(this._repository) : super(const AsyncValue.data(null));

  Future<void> saveNote(String content, int userId) async {
    state = const AsyncValue.loading();
    try {
      final note = WorkingNoteModel(
        date: DateTime.now(),
        content: content,
        createdBy: userId,
        updatedAt: DateTime.now(),
      );
      await _repository.saveNote(note);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> deleteNote(int id) async {
    state = const AsyncValue.loading();
    try {
      await _repository.deleteNote(id);
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

final workingNoteControllerProvider = StateNotifierProvider<WorkingNoteController, AsyncValue<void>>((ref) {
  final repository = ref.watch(workingNoteRepositoryProvider);
  return WorkingNoteController(repository);
});
