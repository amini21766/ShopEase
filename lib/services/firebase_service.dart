import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_storage/firebase_storage.dart';

class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // Firestore Collections
  static CollectionReference get usersCollection => _firestore.collection('users');
  static CollectionReference get productsCollection => _firestore.collection('products');
  static CollectionReference get ordersCollection => _firestore.collection('orders');
  static CollectionReference get cartCollection => _firestore.collection('cart');
  static CollectionReference get categoriesCollection => _firestore.collection('categories');
  static CollectionReference get reviewsCollection => _firestore.collection('reviews');
  static CollectionReference get wishlistCollection => _firestore.collection('wishlist');
  static CollectionReference get notificationsCollection => _firestore.collection('notifications');

  // Auth
  static firebase_auth.FirebaseAuth get auth => _auth;
  static firebase_auth.User? get currentUser => _auth.currentUser;

  // Storage
  static FirebaseStorage get storage => _storage;

  // Storage References
  static Reference get productImagesRef => _storage.ref().child('products');
  static Reference get profileImagesRef => _storage.ref().child('profile_images');
  static Reference get shopLogosRef => _storage.ref().child('shop_logos');

  // Helper method to get product image reference
  static Reference getProductImageRef(String productId, String fileName) {
    return productImagesRef.child(productId).child(fileName);
  }

  // Helper method to get profile image reference
  static Reference getProfileImageRef(String userId) {
    return profileImagesRef.child('$userId.jpg');
  }

  // Helper method to get shop logo reference
  static Reference getShopLogoRef(String sellerId) {
    return shopLogosRef.child('$sellerId.jpg');
  }

  // Get current user ID (returns 'guest' if not logged in)
  static String get currentUserId {
    return _auth.currentUser?.uid ?? 'guest_${DateTime.now().millisecondsSinceEpoch}';
  }

  // Check if user is logged in
  static bool get isUserLoggedIn => _auth.currentUser != null;

  // Create a new document reference with auto-generated ID
  static DocumentReference getNewDocumentRef(CollectionReference collection) {
    return collection.doc();
  }

  // Get server timestamp
  static FieldValue get serverTimestamp => FieldValue.serverTimestamp();
}