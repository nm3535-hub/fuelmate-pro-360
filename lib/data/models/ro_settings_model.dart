class ROSettingsModel {
  final int? id;
  final String roName;
  final String? companyName; // Keeping for legacy, UI will hide
  final String? sapCode;
  
  // Tax & Compliance
  final String? gstNumber;
  final String? vatNumber;
  final String? taxType; // GST, VAT, NONE
  final String country;
  
  final String? address;
  final String? city;
  final String? state;
  final String? pincode;
  final String? location;
  final String? phone;
  final String? email;
  
  // Expiry Tracking
  final DateTime? explosiveLicenseExpiry;
  final String? explosiveLicenseNumber;
  final DateTime? fireSafetyExpiry;
  final DateTime? legalMetrologyExpiry;
  
  final double? latitude;
  final double? longitude;
  final String? oilCompany;
  final DateTime? updatedAt;

  ROSettingsModel({
    this.id,
    required this.roName,
    this.companyName,
    this.sapCode,
    this.gstNumber,
    this.vatNumber,
    this.taxType = 'GST',
    this.country = 'India',
    this.address,
    this.city,
    this.state,
    this.pincode,
    this.location,
    this.phone,
    this.email,
    this.latitude,
    this.longitude,
    this.oilCompany,
    this.updatedAt,
    this.explosiveLicenseExpiry,
    this.explosiveLicenseNumber,
    this.fireSafetyExpiry,
    this.legalMetrologyExpiry,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ro_name': roName,
      'company_name': companyName,
      'sap_code': sapCode,
      'gst_number': gstNumber,
      'vat_number': vatNumber,
      'tax_type': taxType,
      'country': country,
      'address': address,
      'city': city,
      'state': state,
      'pincode': pincode,
      'location': location,
      'phone': phone,
      'email': email,
      'latitude': latitude,
      'longitude': longitude,
      'oil_company': oilCompany,
      'updated_at': updatedAt?.toIso8601String() ?? DateTime.now().toIso8601String(),
      'explosive_license_expiry': explosiveLicenseExpiry?.toIso8601String(),
      'explosive_license_number': explosiveLicenseNumber,
      'fire_safety_expiry': fireSafetyExpiry?.toIso8601String(),
      'legal_metrology_expiry': legalMetrologyExpiry?.toIso8601String(),
    };
  }

  factory ROSettingsModel.fromMap(Map<String, dynamic> map) {
    return ROSettingsModel(
      id: map['id'] as int?,
      roName: map['ro_name'] as String,
      companyName: map['company_name'] as String?,
      sapCode: map['sap_code'] as String?,
      gstNumber: map['gst_number'] as String?,
      vatNumber: map['vat_number'] as String?,
      taxType: map['tax_type'] as String? ?? 'GST',
      country: map['country'] as String? ?? 'India',
      address: map['address'] as String?,
      city: map['city'] as String?,
      state: map['state'] as String?,
      pincode: map['pincode'] as String?,
      location: map['location'] as String?,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      latitude: map['latitude'] as double?,
      longitude: map['longitude'] as double?,
      oilCompany: map['oil_company'] as String?,
      updatedAt: map['updated_at'] != null 
          ? DateTime.parse(map['updated_at'] as String)
          : null,
      explosiveLicenseExpiry: map['explosive_license_expiry'] != null
          ? DateTime.parse(map['explosive_license_expiry'] as String)
          : null,
      explosiveLicenseNumber: map['explosive_license_number'] as String?,
      fireSafetyExpiry: map['fire_safety_expiry'] != null
          ? DateTime.parse(map['fire_safety_expiry'] as String)
          : null,
      legalMetrologyExpiry: map['legal_metrology_expiry'] != null
          ? DateTime.parse(map['legal_metrology_expiry'] as String)
          : null,
    );
  }

  ROSettingsModel copyWith({
    int? id,
    String? roName,
    String? companyName,
    String? sapCode,
    String? gstNumber,
    String? vatNumber,
    String? taxType,
    String? country,
    String? address,
    String? city,
    String? state,
    String? pincode,
    String? location,
    String? phone,
    String? email,
    double? latitude,
    double? longitude,
    String? oilCompany,
    DateTime? updatedAt,
    DateTime? explosiveLicenseExpiry,
    String? explosiveLicenseNumber,
    DateTime? fireSafetyExpiry,
    DateTime? legalMetrologyExpiry,
  }) {
    return ROSettingsModel(
      id: id ?? this.id,
      roName: roName ?? this.roName,
      companyName: companyName ?? this.companyName,
      sapCode: sapCode ?? this.sapCode,
      gstNumber: gstNumber ?? this.gstNumber,
      vatNumber: vatNumber ?? this.vatNumber,
      taxType: taxType ?? this.taxType,
      country: country ?? this.country,
      address: address ?? this.address,
      city: city ?? this.city,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      location: location ?? this.location,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      oilCompany: oilCompany ?? this.oilCompany,
      updatedAt: updatedAt ?? this.updatedAt,
      explosiveLicenseExpiry: explosiveLicenseExpiry ?? this.explosiveLicenseExpiry,
      explosiveLicenseNumber: explosiveLicenseNumber ?? this.explosiveLicenseNumber,
      fireSafetyExpiry: fireSafetyExpiry ?? this.fireSafetyExpiry,
      legalMetrologyExpiry: legalMetrologyExpiry ?? this.legalMetrologyExpiry,
    );
  }
}
