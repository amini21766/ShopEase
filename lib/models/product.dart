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
    };
  }
}