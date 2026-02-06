import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../data/models/employee_model.dart';

// --- Provider ---
final employeeListProvider = FutureProvider<List<EmployeeModel>>((ref) async {
  final repository = ref.watch(masterRepositoryProvider);
  return repository.getEmployees();
});

// --- Controller ---
class EmployeeController extends StateNotifier<AsyncValue<void>> {
  final Ref ref;

  EmployeeController(this.ref) : super(const AsyncValue.data(null));

  Future<void> addEmployee({
    required String name,
    String? mobile,
    String role = 'Attendant',
  }) async {
    state = const AsyncValue.loading();
    try {
      final repository = ref.read(masterRepositoryProvider);
      final employee = EmployeeModel(
        name: name,
        mobile: mobile,
        role: role,
      );
      await repository.addEmployee(employee);
      ref.invalidate(employeeListProvider);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final employeeControllerProvider = StateNotifierProvider<EmployeeController, AsyncValue<void>>((ref) {
  return EmployeeController(ref);
});
