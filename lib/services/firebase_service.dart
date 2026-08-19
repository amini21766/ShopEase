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

  // Auth
  static firebase_auth.FirebaseAuth get auth => _auth;
  static firebase_auth.User? get currentUser => _auth.currentUser;

  // Storage
  static FirebaseStorage get storage => _storage;
}