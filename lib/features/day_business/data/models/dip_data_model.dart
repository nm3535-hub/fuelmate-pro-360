class DipDataModel {
  final int? id;
  final DateTime date;
  final int tankId;
  final String tankName; // Derived/Display field
  final int productId;
  final String productName; // Derived/Display field
  final double dipMm;
  final double tempC;
  final double densityObs;
  final double density15c;
  final double volumeObs;
  final double volumeCorrected;
  final int createdBy;
  final DateTime createdAt;

  DipDataModel({
    this.id,
    required this.date,
    required this.tankId,
    required this.tankName,
    required this.productId,
    required this.productName,
    required this.dipMm,
    required this.tempC,
    required this.densityObs,
    required this.density15c,
    required this.volumeObs,
    required this.volumeCorrected,
    required this.createdBy,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'tank_id': tankId,
      'product_id': productId,
      'dip_mm': dipMm,
      'temp_c': tempC,
      'density_obs': densityObs,
      'density_15c': density15c,
      'volume_obs': volumeObs,
      'volume_corrected': volumeCorrected,
      'created_by': createdBy,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory DipDataModel.fromMap(Map<String, dynamic> map, {String tankName = '', String productName = ''}) {
    return DipDataModel(
      id: map['id'],
      date: DateTime.parse(map['date']),
      tankId: map['tank_id'],
      tankName: map['tank_name'] ?? tankName, // Allow passing joined fields
      productId: map['product_id'],
      productName: map['product_name'] ?? productName, // Allow passing joined fields
      dipMm: map['dip_mm'],
      tempC: map['temp_c'],
      densityObs: map['density_obs'],
      density15c: map['density_15c'],
      volumeObs: map['volume_obs'],
      volumeCorrected: map['volume_corrected'],
      createdBy: map['created_by'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }
}
