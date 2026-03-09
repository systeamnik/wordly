class Word {
  final String id;
  final String dictionaryId;
  final String original;
  final String translation;
  final String? example;
  final DateTime createdAt;

  const Word({
    required this.id,
    required this.dictionaryId,
    required this.original,
    required this.translation,
    this.example,
    required this.createdAt,
  });

  factory Word.fromJson(Map<String, dynamic> json) => Word(
        id: json['id'] as String,
        dictionaryId: json['dictionary_id'] as String,
        original: json['original'] as String,
        translation: json['translation'] as String,
        example: json['example'] as String?,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'dictionary_id': dictionaryId,
        'original': original,
        'translation': translation,
        if (example != null) 'example': example,
      };
}
