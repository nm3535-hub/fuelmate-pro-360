import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../data/repositories/financial_repository.dart';

final financialRepositoryProvider = Provider<FinancialRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return FinancialRepository(db);
});
