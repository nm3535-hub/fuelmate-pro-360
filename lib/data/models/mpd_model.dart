class MpdModel {
  final int? id;
  final String name;
  final String? code;
  final bool isActive;

  MpdModel({
    this.id,
    required this.name,
    this.code,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'is_active': isActive ? 1 : 0,
    };
  }

  factory MpdModel.fromMap(Map<String, dynamic> map) {
    return MpdModel(
      id: map['id'],
      name: map['name'],
      code: map['code'],
      isActive: map['is_active'] == 1,
    );
  }
}
