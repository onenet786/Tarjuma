class Phrase {
  final String id;
  final String urdu;
  final String english;
  final String romanUrdu;
  final String? audioUrdu;
  final String? audioEnglish;
  final String? image;
  final String category;
  final List<String> tags;

  Phrase({
    required this.id,
    required this.urdu,
    required this.english,
    required this.romanUrdu,
    this.audioUrdu,
    this.audioEnglish,
    this.image,
    required this.category,
    this.tags = const [],
  });

  factory Phrase.fromJson(Map<String, dynamic> json) => Phrase(
        id: json['id'] as String,
        urdu: json['urdu'] as String,
        english: json['english'] as String,
        romanUrdu: json['romanUrdu'] as String,
        audioUrdu: json['audioUrdu'] as String?,
        audioEnglish: json['audioEnglish'] as String?,
        image: json['image'] as String?,
        category: json['category'] as String,
        tags: (json['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'urdu': urdu,
        'english': english,
        'romanUrdu': romanUrdu,
        'audioUrdu': audioUrdu,
        'audioEnglish': audioEnglish,
        'image': image,
        'category': category,
        'tags': tags,
      };
}
