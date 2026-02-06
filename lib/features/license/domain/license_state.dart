enum LicenseState {
  trial,              // 7-day trial active
  trialExpired,       // Trial ended, needs purchase
  pendingActivation,  // Payment done, waiting for admin approval
  active,             // Fully activated
  expired,            // License expired, needs renewal
}

extension LicenseStateExtension on LicenseState {
  String get displayName {
    switch (this) {
      case LicenseState.trial:
        return 'Trial Mode';
      case LicenseState.trialExpired:
        return 'Trial Expired';
      case LicenseState.pendingActivation:
        return 'Activation Pending';
      case LicenseState.active:
        return 'Active';
      case LicenseState.expired:
        return 'Expired';
    }
  }

  bool get isBlocked => this == LicenseState.trialExpired || this == LicenseState.expired;
  bool get isPending => this == LicenseState.pendingActivation;
  bool get canUseApp => this == LicenseState.trial || this == LicenseState.active;
}
