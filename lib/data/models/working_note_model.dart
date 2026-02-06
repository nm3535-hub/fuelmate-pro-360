class WorkingNoteModel {
  final int? id;
  final DateTime date;
  final String content;
  final int createdBy;
  final DateTime updatedAt;

  WorkingNoteModel({
    this.id,
    required this.date,
    required this.content,
    required this.createdBy,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'content': content,
      'created_by': createdBy,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  factory WorkingNoteModel.fromMap(Map<String, dynamic> map) {
    return WorkingNoteModel(
      id: map['id'] as int?,
      date: DateTime.parse(map['date'] as String),
      content: map['content'] as String,
      createdBy: map['created_by'] as int,
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  WorkingNoteModel copyWith({
    int? id,
    DateTime? date,
    String? content,
    int? createdBy,
    DateTime? updatedAt,
  }) {
    return WorkingNoteModel(
      id: id ?? this.id,
      date: date ?? this.date,
      content: content ?? this.content,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
