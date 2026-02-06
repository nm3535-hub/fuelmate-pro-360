enum AlertType {
  lowStock,
  pendingReading,
  dsrDifference,
  unsettledDay,
  expiry,
  other,
}

enum AlertSeverity {
  info,
  warning,
  critical,
}

class AlertModel {
  final int? id;
  final AlertType type;
  final String title;
  final String message;
  final AlertSeverity severity;
  final DateTime createdAt;
  final bool isRead;

  AlertModel({
    this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.severity,
    required this.createdAt,
    this.isRead = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'title': title,
      'message': message,
      'severity': severity.name,
      'created_at': createdAt.toIso8601String(),
      'is_read': isRead ? 1 : 0,
    };
  }

  factory AlertModel.fromMap(Map<String, dynamic> map) {
    return AlertModel(
      id: map['id'] as int?,
      type: AlertType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => AlertType.lowStock,
      ),
      title: map['title'] as String,
      message: map['message'] as String,
      severity: AlertSeverity.values.firstWhere(
        (e) => e.name == map['severity'],
        orElse: () => AlertSeverity.info,
      ),
      createdAt: DateTime.parse(map['created_at'] as String),
      isRead: map['is_read'] == 1,
    );
  }

  AlertModel copyWith({
    int? id,
    AlertType? type,
    String? title,
    String? message,
    AlertSeverity? severity,
    DateTime? createdAt,
    bool? isRead,
  }) {
    return AlertModel(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      severity: severity ?? this.severity,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
    );
  }
}
