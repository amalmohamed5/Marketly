class Product {
  final String id;
  final String productCode;
  final String name;
  final String description;
  final String arabicName;
  final String arabicDescription;
  final String coverPictureUrl;
  final List<String> productPictures;
  final double price;
  final int stock;
  final double weight;
  final String color;
  final double rating;
  final int reviewsCount;
  final double discountPercentage;
  final String sellerId;
  final List<String> categories;

  Product({
    required this.id,
    required this.productCode,
    required this.name,
    required this.description,
    required this.arabicName,
    required this.arabicDescription,
    required this.coverPictureUrl,
    required this.productPictures,
    required this.price,
    required this.stock,
    required this.weight,
    required this.color,
    required this.rating,
    required this.reviewsCount,
    required this.discountPercentage,
    required this.sellerId,
    required this.categories,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final rawId = json['id']?.toString() ?? '';
    final name = json['title']?.toString() ?? json['name']?.toString() ?? '';
    final code =
        json['sku']?.toString() ??
        json['productCode']?.toString() ??
        'PRD-$rawId';
    final desc = json['description']?.toString() ?? '';
    final thumb =
        json['thumbnail']?.toString() ??
        json['coverPictureUrl']?.toString() ??
        '';

    List<String> pics = [];
    if (json['images'] != null && json['images'] is List) {
      pics = List<String>.from(
        (json['images'] as List).map((e) => e.toString()),
      );
    } else if (json['productPictures'] != null &&
        json['productPictures'] is List) {
      pics = List<String>.from(
        (json['productPictures'] as List).map((e) => e.toString()),
      );
    }

    List<String> cats = [];
    if (json['category'] != null) {
      cats = [json['category'].toString()];
    } else if (json['categories'] != null && json['categories'] is List) {
      cats = List<String>.from(
        (json['categories'] as List).map((e) => e.toString()),
      );
    }

    int revCount = 0;
    if (json['reviews'] != null && json['reviews'] is List) {
      revCount = (json['reviews'] as List).length;
    } else {
      revCount = (json['reviewsCount'] ?? 0) as int;
    }

    return Product(
      id: rawId,
      productCode: code,
      name: name,
      description: desc,
      arabicName: json['arabicName']?.toString() ?? '',
      arabicDescription: json['arabicDescription']?.toString() ?? '',
      coverPictureUrl: thumb,
      productPictures: pics,
      price: (json['price'] ?? 0).toDouble(),
      stock: (json['stock'] ?? 0) as int,
      weight: (json['weight'] ?? 0).toDouble(),
      color: json['brand']?.toString() ?? json['color']?.toString() ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      reviewsCount: revCount,
      discountPercentage: (json['discountPercentage'] ?? 0).toDouble(),
      sellerId: json['sellerId']?.toString() ?? 'seller_dummyjson',
      categories: cats,
    );
  }

  double get discountedPrice {
    if (discountPercentage <= 0) return price;
    return price * (1 - discountPercentage / 100);
  }

  bool get isInStock => stock > 0;
}
