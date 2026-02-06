class NozzleModel {
  final int? id;
  final String name; 
  final int mpdId; // Linked to MPD
  final int? tankId; // Optional (Deprecated/Legacy - Use Mapping)
  final int productId; // Linked to Product
  final double currentReading;
  final double lastClosingReading;
  final bool isOpeningLocked;
  final bool isActive; 

  NozzleModel({
    this.id,
    required this.name,
    required this.mpdId,
    this.tankId,
    required this.productId,
    required this.currentReading,
    this.lastClosingReading = 0.0,
    this.isOpeningLocked = true,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'mpd_id': mpdId,
      'tank_id': tankId,
      'product_id': productId,
      'current_reading': currentReading,
      'last_closing_reading': lastClosingReading,
      'is_opening_locked': isOpeningLocked ? 1 : 0,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory NozzleModel.fromMap(Map<String, dynamic> map) {
    return NozzleModel(
      id: map['id'],
      name: map['name'],
      mpdId: map['mpd_id'],
      tankId: map['tank_id'],
      productId: map['product_id'] ?? 0,
      currentReading: map['current_reading'],
      lastClosingReading: map['last_closing_reading'] ?? 0.0,
      isOpeningLocked: (map['is_opening_locked'] ?? 1) == 1,
      isActive: (map['is_active'] ?? 1) == 1,
    );
  }

  NozzleModel copyWith({
    int? id,
    String? name,
    int? mpdId,
    int? tankId,
    int? productId,
    double? currentReading,
    double? lastClosingReading,
    bool? isOpeningLocked,
    bool? isActive,
  }) {
    return NozzleModel(
      id: id ?? this.id,
      name: name ?? this.name,
      mpdId: mpdId ?? this.mpdId,
      tankId: tankId ?? this.tankId,
      productId: productId ?? this.productId,
      currentReading: currentReading ?? this.currentReading,
      lastClosingReading: lastClosingReading ?? this.lastClosingReading,
      isOpeningLocked: isOpeningLocked ?? this.isOpeningLocked,
      isActive: isActive ?? this.isActive,
    );
  }
}
