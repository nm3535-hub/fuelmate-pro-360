class UserGuideModel {
  final String id;
  final String title;
  final String purpose;
  final List<String> steps;
  final List<String> warnings;
  final List<String> relatedTopicIds;
  final String category; // Dashboard, Operations, Master, etc.

  const UserGuideModel({
    required this.id,
    required this.title,
    required this.purpose,
    required this.steps,
    this.warnings = const [],
    this.relatedTopicIds = const [],
    required this.category,
  });
}
