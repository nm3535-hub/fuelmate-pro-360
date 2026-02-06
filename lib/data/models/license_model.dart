import '../../features/license/domain/license_state.dart';

class LicenseModel {
  final String appId;
  final String? roName;
  final String? roCode;
  final DateTime? trialStartedAt;
  final DateTime? activatedAt;
  final DateTime? expiresAt;
  final String? razorpayPaymentId;
  final String? activationCode;
  final LicenseState state;
  final DateTime? lastValidatedAt; // For date rollback detection

  LicenseModel({
    required this.appId,
    this.roName,
    this.roCode,
    this.trialStartedAt,
    this.activatedAt,
    this.expiresAt,
    this.razorpayPaymentId,
    this.activationCode,
    required this.state,
    this.lastValidatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'app_id': appId,
      'ro_name': roName,
      'ro_code': roCode,
      'trial_started_at': trialStartedAt?.toIso8601String(),
      'activated_at': activatedAt?.toIso8601String(),
      'expires_at': expiresAt?.toIso8601String(),
      'razorpay_payment_id': razorpayPaymentId,
      'activation_code': activationCode,
      'state': state.name,
      'last_validated_at': lastValidatedAt?.toIso8601String(),
    };
  }

  factory LicenseModel.fromMap(Map<String, dynamic> map) {
    return LicenseModel(
      appId: map['app_id'] as String,
      roName: map['ro_name'] as String?,
      roCode: map['ro_code'] as String?,
      trialStartedAt: map['trial_started_at'] != null 
          ? DateTime.parse(map['trial_started_at'] as String) 
          : null,
      activatedAt: map['activated_at'] != null 
          ? DateTime.parse(map['activated_at'] as String) 
          : null,
      expiresAt: map['expires_at'] != null 
          ? DateTime.parse(map['expires_at'] as String) 
          : null,
      razorpayPaymentId: map['razorpay_payment_id'] as String?,
      activationCode: map['activation_code'] as String?,
      state: LicenseState.values.firstWhere(
        (e) => e.name == map['state'],
        orElse: () => LicenseState.trial,
      ),
      lastValidatedAt: map['last_validated_at'] != null 
          ? DateTime.parse(map['last_validated_at'] as String) 
          : null,
    );
  }

  LicenseModel copyWith({
    String? appId,
    String? roName,
    String? roCode,
    DateTime? trialStartedAt,
    DateTime? activatedAt,
    DateTime? expiresAt,
    String? razorpayPaymentId,
    String? activationCode,
    LicenseState? state,
    DateTime? lastValidatedAt,
  }) {
    return LicenseModel(
      appId: appId ?? this.appId,
      roName: roName ?? this.roName,
      roCode: roCode ?? this.roCode,
      trialStartedAt: trialStartedAt ?? this.trialStartedAt,
      activatedAt: activatedAt ?? this.activatedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      razorpayPaymentId: razorpayPaymentId ?? this.razorpayPaymentId,
      activationCode: activationCode ?? this.activationCode,
      state: state ?? this.state,
      lastValidatedAt: lastValidatedAt ?? this.lastValidatedAt,
    );
  }
}
