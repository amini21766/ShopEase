import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import 'firebase_service.dart';

class ProductService {
  // Get All Products
  static Stream<List<Product>> getProducts() {
    return FirebaseService.productsCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Product.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  // Get Products by Category
  static Stream<List<Product>> getProductsByCategory(String category) {
    return FirebaseService.productsCollection
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Product.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  // Get Products by Seller
  static Stream<List<Product>> getProductsBySeller(String sellerId) {
    return FirebaseService.productsCollection
        .where('sellerId', isEqualTo: sellerId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Product.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  // Search Products
  static Future<List<Product>> searchProducts(String query) async {
    try {
      final result = await FirebaseService.productsCollection
          .where('name', isGreaterThanOrEqualTo: query)
          .where('name', isLessThanOrEqualTo: '$query\uf8ff')
          .get();

      return result.docs
          .map((doc) => Product.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error searching products: $e');
      return [];
    }
  }

  // Add Product (simple version)
  static Future<void> addProduct(Product product) async {
    try {
      await FirebaseService.productsCollection.doc(product.id).set(product.toJson());
    } catch (e) {
      print('Error adding product: $e');
      rethrow;
    }
  }

  // Add Product with additional data (seller info, timestamps)
  static Future<void> addProductWithData(String productId, Map<String, dynamic> productData) async {
    try {
      await FirebaseService.productsCollection.doc(productId).set(productData);
    } catch (e) {
      print('Error adding product with data: $e');
      rethrow;
    }
  }

  // Update Product
  static Future<void> updateProduct(Product product) async {
    try {
      await FirebaseService.productsCollection.doc(product.id).update(product.toJson());
    } catch (e) {
      print('Error updating product: $e');
      rethrow;
    }
  }

  // Update Product with custom data
  static Future<void> updateProductData(String productId, Map<String, dynamic> data) async {
    try {
      await FirebaseService.productsCollection.doc(productId).update(data);
    } catch (e) {
      print('Error updating product data: $e');
      rethrow;
    }
  }

  // Delete Product
  static Future<void> deleteProduct(String productId) async {
    try {
      await FirebaseService.productsCollection.doc(productId).delete();
    } catch (e) {
      print('Error deleting product: $e');
      rethrow;
    }
  }

  // Get Single Product
  static Future<Product?> getProduct(String productId) async {
    try {
      final doc = await FirebaseService.productsCollection.doc(productId).get();
      if (doc.exists) {
        return Product.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting product: $e');
      return null;
    }
  }

  // Get Products with Pagination (for future use)
  static Future<List<Product>> getProductsPaginated({
    int limit = 10,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      var query = FirebaseService.productsCollection
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      final result = await query.get();

      return result.docs
          .map((doc) => Product.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting paginated products: $e');
      return [];
    }
  }

  // Update Product Stock
  static Future<void> updateStock(String productId, int newStock) async {
    try {
      await FirebaseService.productsCollection.doc(productId).update({
        'stockQuantity': newStock,
        'inStock': newStock > 0,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error updating stock: $e');
      rethrow;
    }
  }

  // Get Total Products Count
  static Future<int> getTotalProductsCount() async {
    try {
      final snapshot = await FirebaseService.productsCollection.count().get();
      return snapshot.count ?? 0;
    } catch (e) {
      print('Error getting products count: $e');
      return 0;
    }
  }

  // Get Products Count by Seller
  static Future<int> getSellerProductsCount(String sellerId) async {
    try {
      final snapshot = await FirebaseService.productsCollection
          .where('sellerId', isEqualTo: sellerId)
          .count()
          .get();
      return snapshot.count ?? 0;
    } catch (e) {
      print('Error getting seller products count: $e');
      return 0;
    }
  }

  // Get Products with real-time updates for a specific seller
  static Stream<List<Product>> getSellerProductsStream(String sellerId) {
    return FirebaseService.productsCollection
        .where('sellerId', isEqualTo: sellerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Product.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  // Delete Product Image from Storage
  static Future<void> deleteProductImage(String imageUrl) async {
    try {
      final ref = FirebaseService.storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      print('Error deleting product image: $e');
    }
  }

  // Update Product Rating
  static Future<void> updateProductRating(String productId, double newRating, int newReviews) async {
    try {
      await FirebaseService.productsCollection.doc(productId).update({
        'rating': newRating,
        'reviews': newReviews,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print('Error updating product rating: $e');
      rethrow;
    }
  }
}