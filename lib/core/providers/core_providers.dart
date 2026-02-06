import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_helper.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/master/data/master_repository.dart';
import '../../features/day_business/data/day_business_repository.dart';
import '../../features/audit/data/audit_repository.dart';
import '../../data/repositories/nozzle_reading_repository.dart';
import '../../data/repositories/working_note_repository.dart';
import '../../data/repositories/alert_repository.dart';
import '../../data/repositories/ro_settings_repository.dart';

// --- Database Provider ---
final databaseHelperProvider = Provider<DatabaseHelper>((ref) {
  return DatabaseHelper();
});

// --- Repository Providers ---

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return AuthRepository(db);
});

final masterRepositoryProvider = Provider<MasterRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return MasterRepository(db);
});

final dayBusinessRepositoryProvider = Provider<DayBusinessRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return DayBusinessRepository(db);
});

final auditRepositoryProvider = Provider<AuditRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return AuditRepository(db);
});

final nozzleReadingRepositoryProvider = Provider<NozzleReadingRepository>((ref) {
  return NozzleReadingRepository();
});

final workingNoteRepositoryProvider = Provider<WorkingNoteRepository>((ref) {
  return WorkingNoteRepository();
});

final alertRepositoryProvider = Provider<AlertRepository>((ref) {
  return AlertRepository();
});

final roSettingsRepositoryProvider = Provider<ROSettingsRepository>((ref) {
  final db = ref.watch(databaseHelperProvider);
  return ROSettingsRepository(db);
});
