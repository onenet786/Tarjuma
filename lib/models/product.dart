class Product {
  final String id;
  final String title;
  final String titleUrdu;
  final String description;
  final String descriptionUrdu;
  final String category;
  final String sellerName;
  final String sellerPhone;
  final String? sellerWhatsapp;
  final List<String> images;
  final String? audioUrl;
  final int price;
  final bool negotiable;
  final String location;
  final DateTime createdAt;
  final bool isActive;
  final int? stock;

  Product({
    required this.id,
    required this.title,
    required this.titleUrdu,
    required this.description,
    required this.descriptionUrdu,
    required this.category,
    required this.sellerName,
    required this.sellerPhone,
    this.sellerWhatsapp,
    required this.images,
    this.audioUrl,
    required this.price,
    this.negotiable = true,
    required this.location,
    required this.createdAt,
    this.isActive = true,
    this.stock,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'titleUrdu': titleUrdu,
        'description': description,
        'descriptionUrdu': descriptionUrdu,
        'category': category,
        'sellerName': sellerName,
        'sellerPhone': sellerPhone,
        'sellerWhatsapp': sellerWhatsapp,
        'images': images,
        'audioUrl': audioUrl,
        'price': price,
        'negotiable': negotiable,
        'location': location,
        'createdAt': createdAt.toIso8601String(),
        'isActive': isActive,
        'stock': stock,
      };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        title: json['title'] as String,
        titleUrdu: json['titleUrdu'] as String,
        description: json['description'] as String,
        descriptionUrdu: json['descriptionUrdu'] as String,
        category: json['category'] as String,
        sellerName: json['sellerName'] as String,
        sellerPhone: json['sellerPhone'] as String,
        sellerWhatsapp: json['sellerWhatsapp'] as String?,
        images: (json['images'] as List<dynamic>).cast<String>(),
        audioUrl: json['audioUrl'] as String?,
        price: json['price'] as int,
        negotiable: json['negotiable'] as bool? ?? true,
        location: json['location'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        isActive: json['isActive'] as bool? ?? true,
        stock: json['stock'] as int?,
      );
}
