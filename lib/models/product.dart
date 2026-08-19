class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double originalPrice;
  final String imageUrl;
  final List<String> images;
  final String category;
  final double rating;
  final int reviews;
  final bool inStock;
  final int stockQuantity;
  final String brand;
  final List<String> sizes;
  final List<String> colors;
  final String? sellerId; // Add seller ID
  final String? sellerName; // Add seller name
  final DateTime? createdAt; // Add creation timestamp
  final DateTime? updatedAt; // Add update timestamp

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.originalPrice,
    required this.imageUrl,
    required this.images,
    required this.category,
    required this.rating,
    required this.reviews,
    required this.inStock,
    required this.stockQuantity,
    required this.brand,
    required this.sizes,
    required this.colors,
    this.sellerId,
    this.sellerName,
    this.createdAt,
    this.updatedAt,
  });

  double get discountPercentage {
    if (originalPrice > 0) {
      return ((originalPrice - price) / originalPrice) * 100;
    }
    return 0;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num? ?? 0).toDouble(),
      originalPrice: (json['originalPrice'] as num? ?? 0).toDouble(),
      imageUrl: json['imageUrl'] as String? ?? '',
      images: List<String>.from(json['images'] as List? ?? []),
      category: json['category'] as String? ?? '',
      rating: (json['rating'] as num? ?? 0).toDouble(),
      reviews: json['reviews'] as int? ?? 0,
      inStock: json['inStock'] as bool? ?? true,
      stockQuantity: json['stockQuantity'] as int? ?? 0,
      brand: json['brand'] as String? ?? '',
      sizes: List<String>.from(json['sizes'] as List? ?? []),
      colors: List<String>.from(json['colors'] as List? ?? []),
      sellerId: json['sellerId'] as String?,
      sellerName: json['sellerName'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'originalPrice': originalPrice,
      'imageUrl': imageUrl,
      'images': images,
      'category': category,
      'rating': rating,
      'reviews': reviews,
      'inStock': inStock,
      'stockQuantity': stockQuantity,
      'brand': brand,
      'sizes': sizes,
      'colors': colors,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Copy with method for updating product
  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    double? originalPrice,
    String? imageUrl,
    List<String>? images,
    String? category,
    double? rating,
    int? reviews,
    bool? inStock,
    int? stockQuantity,
    String? brand,
    List<String>? sizes,
    List<String>? colors,
    String? sellerId,
    String? sellerName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      imageUrl: imageUrl ?? this.imageUrl,
      images: images ?? this.images,
      category: category ?? this.category,
      rating: rating ?? this.rating,
      reviews: reviews ?? this.reviews,
      inStock: inStock ?? this.inStock,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      brand: brand ?? this.brand,
      sizes: sizes ?? this.sizes,
      colors: colors ?? this.colors,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}