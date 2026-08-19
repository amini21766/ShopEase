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

  // Add Product
  static Future<void> addProduct(Product product) async {
    try {
      await FirebaseService.productsCollection.doc(product.id).set(product.toJson());
    } catch (e) {
      print('Error adding product: $e');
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
}