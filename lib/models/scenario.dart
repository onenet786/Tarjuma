import 'phrase.dart';

class Scenario {
  final String id;
  final String title;
  final String titleUrdu;
  final String icon;
  final String color;
  final List<Phrase> phrases;
  final String description;
  final String descriptionUrdu;

  Scenario({
    required this.id,
    required this.title,
    required this.titleUrdu,
    required this.icon,
    required this.color,
    required this.phrases,
    required this.description,
    required this.descriptionUrdu,
  });

  factory Scenario.fromJson(Map<String, dynamic> json) => Scenario(
        id: json['id'] as String,
        title: json['title'] as String,
        titleUrdu: json['titleUrdu'] as String,
        icon: json['icon'] as String,
        color: json['color'] as String,
        phrases: (json['phrases'] as List<dynamic>)
            .map((e) => Phrase.fromJson(e as Map<String, dynamic>))
            .toList(),
        description: json['description'] as String,
        descriptionUrdu: json['descriptionUrdu'] as String,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'titleUrdu': titleUrdu,
        'icon': icon,
        'color': color,
        'phrases': phrases.map((e) => e.toJson()).toList(),
        'description': description,
        'descriptionUrdu': descriptionUrdu,
      };
}
