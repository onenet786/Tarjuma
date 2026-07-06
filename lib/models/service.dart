class ServiceListing {
  final String id;
  final String title;
  final String titleUrdu;
  final String description;
  final String descriptionUrdu;
  final String category;
  final String providerName;
  final String providerPhone;
  final String? providerWhatsapp;
  final String? imageUrl;
  final String? audioUrl;
  final int price;
  final String priceUnit;
  final String location;
  final DateTime createdAt;
  final bool isActive;
  final double? rating;

  ServiceListing({
    required this.id,
    required this.title,
    required this.titleUrdu,
    required this.description,
    required this.descriptionUrdu,
    required this.category,
    required this.providerName,
    required this.providerPhone,
    this.providerWhatsapp,
    this.imageUrl,
    this.audioUrl,
    required this.price,
    this.priceUnit = 'fixed',
    required this.location,
    required this.createdAt,
    this.isActive = true,
    this.rating,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'titleUrdu': titleUrdu,
        'description': description,
        'descriptionUrdu': descriptionUrdu,
        'category': category,
        'providerName': providerName,
        'providerPhone': providerPhone,
        'providerWhatsapp': providerWhatsapp,
        'imageUrl': imageUrl,
        'audioUrl': audioUrl,
        'price': price,
        'priceUnit': priceUnit,
        'location': location,
        'createdAt': createdAt.toIso8601String(),
        'isActive': isActive,
        'rating': rating,
      };

  factory ServiceListing.fromJson(Map<String, dynamic> json) => ServiceListing(
        id: json['id'] as String,
        title: json['title'] as String,
        titleUrdu: json['titleUrdu'] as String,
        description: json['description'] as String,
        descriptionUrdu: json['descriptionUrdu'] as String,
        category: json['category'] as String,
        providerName: json['providerName'] as String,
        providerPhone: json['providerPhone'] as String,
        providerWhatsapp: json['providerWhatsapp'] as String?,
        imageUrl: json['imageUrl'] as String?,
        audioUrl: json['audioUrl'] as String?,
        price: json['price'] as int,
        priceUnit: json['priceUnit'] as String? ?? 'fixed',
        location: json['location'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        isActive: json['isActive'] as bool? ?? true,
        rating: json['rating'] as double?,
      );
}
