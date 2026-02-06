class NozzleReadingModel {
  final int? id;
  final int nozzleId;
  final DateTime date;
  final int shiftId;
  final double openingReading;
  final double closingReading;
  final double testQty;
  final bool isOpeningManual;
  final String? manualOpeningReason;
  final int? approvedBy;

  NozzleReadingModel({
    this.id,
    required this.nozzleId,
    required this.date,
    required this.shiftId,
    required this.openingReading,
    required this.closingReading,
    this.testQty = 0.0,
    this.isOpeningManual = false,
    this.manualOpeningReason,
    this.approvedBy,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nozzle_id': nozzleId,
      'date': date.toIso8601String(),
      'shift_id': shiftId,
      'opening_reading': openingReading,
      'closing_reading': closingReading,
      'test_qty': testQty,
      'is_opening_manual': isOpeningManual ? 1 : 0,
      'manual_opening_reason': manualOpeningReason,
      'approved_by': approvedBy,
    };
  }

  factory NozzleReadingModel.fromMap(Map<String, dynamic> map) {
    return NozzleReadingModel(
      id: map['id'] as int?,
      nozzleId: map['nozzle_id'] as int,
      date: DateTime.parse(map['date'] as String),
      shiftId: map['shift_id'] as int,
      openingReading: map['opening_reading'] as double,
      closingReading: map['closing_reading'] as double,
      testQty: map['test_qty'] as double? ?? 0.0,
      isOpeningManual: map['is_opening_manual'] == 1,
      manualOpeningReason: map['manual_opening_reason'] as String?,
      approvedBy: map['approved_by'] as int?,
    );
  }

  double get saleQty => (closingReading - openingReading) - testQty;

  NozzleReadingModel copyWith({
    int? id,
    int? nozzleId,
    DateTime? date,
    int? shiftId,
    double? openingReading,
    double? closingReading,
    double? testQty,
    bool? isOpeningManual,
    String? manualOpeningReason,
    int? approvedBy,
  }) {
    return NozzleReadingModel(
      id: id ?? this.id,
      nozzleId: nozzleId ?? this.nozzleId,
      date: date ?? this.date,
      shiftId: shiftId ?? this.shiftId,
      openingReading: openingReading ?? this.openingReading,
      closingReading: closingReading ?? this.closingReading,
      testQty: testQty ?? this.testQty,
      isOpeningManual: isOpeningManual ?? this.isOpeningManual,
      manualOpeningReason: manualOpeningReason ?? this.manualOpeningReason,
      approvedBy: approvedBy ?? this.approvedBy,
    );
  }
}
