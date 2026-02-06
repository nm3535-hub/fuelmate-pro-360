import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/license_model.dart';
import '../../features/license/domain/license_state.dart';
import '../../features/license/domain/activation_code_validator.dart';

class LicenseManager {
  static final LicenseManager _instance = LicenseManager._internal();
  factory LicenseManager() => _instance;
  LicenseManager._internal();

  final _storage = const FlutterSecureStorage();
  final _uuid = const Uuid();

  // Storage Keys
  static const String keyAppId = "app_id";
  static const String keyLicenseData = "license_data";
  static const String keyLastValidated = "last_validated_timestamp";

  /// Get or generate App ID (UUID-based, auto-generated on first launch)
  Future<String> getAppId() async {
    String? appId = await _storage.read(key: keyAppId);
    if (appId == null) {
      appId = 'FM360-${_uuid.v4()}';
      await _storage.write(key: keyAppId, value: appId);
    }
    return appId;
  }

  /// Get current license state
  Future<LicenseModel> getLicense() async {
    final appId = await getAppId();
    final licenseJson = await _storage.read(key: keyLicenseData);
    
    if (licenseJson == null) {
      // First time launch - start trial
      final newLicense = LicenseModel(
        appId: appId,
        state: LicenseState.trial,
        trialStartedAt: DateTime.now(),
        lastValidatedAt: DateTime.now(),
      );
      await _saveLicense(newLicense);
      return newLicense;
    }
    
    final license = LicenseModel.fromMap(json.decode(licenseJson));
    return await _validateLicenseState(license);
  }

  /// Validate and update license state based on current conditions
  Future<LicenseModel> _validateLicenseState(LicenseModel license) async {
    // Check for date rollback
    if (await _detectDateRollback()) {
      // Date tampering detected - invalidate license
      final invalidated = license.copyWith(
        state: LicenseState.expired,
        lastValidatedAt: DateTime.now(),
      );
      await _saveLicense(invalidated);
      return invalidated;
    }

    // Update last validated timestamp
    await _updateLastValidated();

    final now = DateTime.now();
    
    // Check trial expiry
    if (license.state == LicenseState.trial) {
      if (license.trialStartedAt != null) {
        final daysPassed = now.difference(license.trialStartedAt!).inDays;
        if (daysPassed >= 7) {
          final expired = license.copyWith(
            state: LicenseState.trialExpired,
            lastValidatedAt: now,
          );
          await _saveLicense(expired);
          return expired;
        }
      }
    }
    
    // Check active license expiry
    if (license.state == LicenseState.active) {
      if (license.expiresAt != null && license.expiresAt!.isBefore(now)) {
        final expired = license.copyWith(
          state: LicenseState.expired,
          lastValidatedAt: now,
        );
        await _saveLicense(expired);
        return expired;
      }
    }
    
    return license.copyWith(lastValidatedAt: now);
  }

  /// Detect system date rollback (tampering)
  Future<bool> _detectDateRollback() async {
    final prefs = await SharedPreferences.getInstance();
    final lastValidatedStr = prefs.getString(keyLastValidated);
    
    if (lastValidatedStr != null) {
      final lastValidated = DateTime.parse(lastValidatedStr);
      final now = DateTime.now();
      
      // If current time is before last validated time, rollback detected
      if (now.isBefore(lastValidated.subtract(const Duration(minutes: 5)))) {
        return true;
      }
    }
    
    return false;
  }

  /// Update last validated timestamp
  Future<void> _updateLastValidated() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(keyLastValidated, DateTime.now().toIso8601String());
  }

  /// Get trial days remaining
  Future<int> getTrialDaysRemaining() async {
    final license = await getLicense();
    
    if (license.state != LicenseState.trial || license.trialStartedAt == null) {
      return 0;
    }
    
    final daysPassed = DateTime.now().difference(license.trialStartedAt!).inDays;
    final remaining = 7 - daysPassed;
    return remaining > 0 ? remaining : 0;
  }

  /// Record payment (after Razorpay success)
  Future<void> recordPayment({
    required String razorpayPaymentId,
    required String roName,
    required String roCode,
  }) async {
    final license = await getLicense();
    
    final updated = license.copyWith(
      razorpayPaymentId: razorpayPaymentId,
      roName: roName,
      roCode: roCode,
      state: LicenseState.pendingActivation,
      lastValidatedAt: DateTime.now(),
    );
    
    await _saveLicense(updated);
  }

  /// Activate license with activation code
  Future<bool> activateLicense(String activationCode) async {
    final license = await getLicense();
    
    // Validate activation code
    final payload = await ActivationCodeValidator.validateAndParse(
      activationCode,
      license.appId,
    );
    
    if (payload == null) {
      return false;
    }
    
    // Extract data from payload
    final expiresAt = DateTime.parse(payload['expires_at'] as String);
    final roName = payload['ro_name'] as String?;
    final roCode = payload['ro_code'] as String?;
    
    // Update license
    final activated = license.copyWith(
      activationCode: activationCode,
      activatedAt: DateTime.now(),
      expiresAt: expiresAt,
      roName: roName ?? license.roName,
      roCode: roCode ?? license.roCode,
      state: LicenseState.active,
      lastValidatedAt: DateTime.now(),
    );
    
    await _saveLicense(activated);
    return true;
  }

  /// Save license to secure storage
  Future<void> _saveLicense(LicenseModel license) async {
    final licenseJson = json.encode(license.toMap());
    await _storage.write(key: keyLicenseData, value: licenseJson);
  }

  /// Check if app can be used (trial or active)
  Future<bool> canUseApp() async {
    final license = await getLicense();
    return license.state.canUseApp;
  }

  /// Check if in pending activation state
  Future<bool> isPendingActivation() async {
    final license = await getLicense();
    return license.state == LicenseState.pendingActivation;
  }
}
