import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../data/models/expense_model.dart';

class ExpenseController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  ExpenseController(this.ref) : super(const AsyncValue.data(null));

  Future<void> addExpense({
    required int shiftId,
    required String category,
    required double amount,
    required int employeeId,
    String? description,
  }) async {
    state = const AsyncValue.loading();
    try {
      final expense = ExpenseModel(
        shiftId: shiftId,
        category: category,
        amount: amount,
        employeeId: employeeId,
        description: description,
      );

      final repo = ref.read(dayBusinessRepositoryProvider);
      await repo.addExpense(expense);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final expenseControllerProvider = StateNotifierProvider<ExpenseController, AsyncValue<void>>((ref) {
  return ExpenseController(ref);
});
