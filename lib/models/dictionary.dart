class Dictionary {
  final String id;
  final String userId;
  final String name;
  final String sourceLanguage;
  final String targetLanguage;
  final DateTime createdAt;

  const Dictionary({
    required this.id,
    required this.userId,
    required this.name,
    required this.sourceLanguage,
    required this.targetLanguage,
    required this.createdAt,
  });

  factory Dictionary.fromJson(Map<String, dynamic> json) => Dictionary(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        name: json['name'] as String,
        sourceLanguage: json['source_language'] as String,
        targetLanguage: json['target_language'] as String,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'name': name,
        'source_language': sourceLanguage,
        'target_language': targetLanguage,
      };
}
