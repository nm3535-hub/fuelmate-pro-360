import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/machine_id_service.dart';
import '../services/license_validator.dart';
import 'app_state_enum.dart';

// Provider for AppStateManager
final appStateManagerProvider = StateNotifierProvider<AppStateManager, AppState>((ref) {
  return AppStateManager(ref);
});

// License Status Enum for activation flow
enum LicenseStatus {
  valid,
  invalid,
  expired,
  machineMismatch,
  error,
}

class AppStateManager extends StateNotifier<AppState> {
  final Ref ref;
  static const String _trialStartDateKey = 'fuelmate_trial_start_date';
  static const String _licenseKey = 'fuelmate_license_data';
  static const int _trialDays = 7;

  AppStateManager(this.ref) : super(AppState.loading) {
    _init();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. Check for License
    final licenseData = prefs.getString(_licenseKey);
    if (licenseData != null) {
      final machineId = await ref.read(machineIdServiceProvider).getMachineId();
      final validator = ref.read(licenseValidatorProvider);
      if (validator.validateLicenseSignature(licenseData, machineId)) {
        state = AppState.licensedActive;
        return;
      }
    }

    // 2. Check for Trial
    final trialStartDateStr = prefs.getString(_trialStartDateKey);
    
    if (trialStartDateStr == null) {
      // First run ever
      state = AppState.firstRunTrial;
    } else {
      final trialStartDate = DateTime.parse(trialStartDateStr);
      final now = DateTime.now();
      final difference = now.difference(trialStartDate).inDays;

      if (difference < _trialDays) {
        state = AppState.trialActive;
      } else {
        state = AppState.trialExpired;
      }
    }
  }

  /// Called when user clicks "Start Trial"
  Future<void> startTrial() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_trialStartDateKey, DateTime.now().toIso8601String());
    state = AppState.trialActive;
  }

  /// Call after license upload
  Future<LicenseStatus> activateLicense(String licenseContent) async {
    try {
       final machineId = await ref.read(machineIdServiceProvider).getMachineId();
       final validator = ref.read(licenseValidatorProvider);
       
       if (validator.validateLicenseSignature(licenseContent, machineId)) {
         // Save license
         final prefs = await SharedPreferences.getInstance();
         await prefs.setString(_licenseKey, licenseContent);
         
         state = AppState.licensedActive;
         return LicenseStatus.valid;
       } else {
         return LicenseStatus.invalid;
       }
    } catch (e) {
      return LicenseStatus.error;
    }
  }

  /// Helper to get remaining days for the banner
  Future<int> getTrialDaysRemaining() async {
    final prefs = await SharedPreferences.getInstance();
    final trialStartDateStr = prefs.getString(_trialStartDateKey);
    if (trialStartDateStr == null) return 0;
    
    final trialStartDate = DateTime.parse(trialStartDateStr);
    final now = DateTime.now();
    final used = now.difference(trialStartDate).inDays;
    return (_trialDays - used).clamp(0, _trialDays);
  }

  /// Call after license upload
  void refreshAfterActivation() {
    state = AppState.licensedActive;
  }
}
