import 'dart:io';
import '../models/user.dart' as app_models;
import 'firebase_service.dart';

class UserService {
  // Create or Update User Profile
  static Future<void> saveUserProfile(app_models.User user) async {
    try {
      await FirebaseService.usersCollection.doc(user.id).set(user.toJson());
    } catch (e) {
      print('Error saving user: $e');
      rethrow;
    }
  }

  // Get User Profile
  static Future<app_models.User?> getUserProfile(String userId) async {
    try {
      final doc = await FirebaseService.usersCollection.doc(userId).get();
      if (doc.exists) {
        return app_models.User.fromJson(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  // Update User Profile
  static Future<void> updateUserProfile(String userId, Map<String, dynamic> data) async {
    try {
      await FirebaseService.usersCollection.doc(userId).update(data);
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }

  // Upload Profile Image
  static Future<String> uploadProfileImage(String userId, File imageFile) async {
    try {
      final ref = FirebaseService.storage
          .ref()
          .child('profile_images')
          .child('$userId.jpg');

      await ref.putFile(imageFile);
      final downloadUrl = await ref.getDownloadURL();

      // Update user profile with image URL
      await updateUserProfile(userId, {'profileImage': downloadUrl});

      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      rethrow;
    }
  }

  // Update User Role
  static Future<void> updateUserRole(String userId, String newRole) async {
    try {
      await updateUserProfile(userId, {
        'role': newRole,
        'updatedAt': DateTime.now(),
      });
    } catch (e) {
      print('Error updating user role: $e');
      rethrow;
    }
  }

  // Update Shop Information
  static Future<void> updateShopInfo({
    required String userId,
    required String shopName,
    String? shopDescription,
    String? shopLogo,
  }) async {
    try {
      await updateUserProfile(userId, {
        'shopName': shopName,
        'shopDescription': shopDescription,
        'shopLogo': shopLogo,
        'updatedAt': DateTime.now(),
      });
    } catch (e) {
      print('Error updating shop info: $e');
      rethrow;
    }
  }

  // Get All Sellers
  static Future<List<app_models.User>> getSellers() async {
    try {
      final snapshot = await FirebaseService.usersCollection
          .where('role', isEqualTo: 'seller')
          .get();

      return snapshot.docs
          .map((doc) => app_models.User.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting sellers: $e');
      return [];
    }
  }

  // Get All Buyers
  static Future<List<app_models.User>> getBuyers() async {
    try {
      final snapshot = await FirebaseService.usersCollection
          .where('role', isEqualTo: 'buyer')
          .get();

      return snapshot.docs
          .map((doc) => app_models.User.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error getting buyers: $e');
      return [];
    }
  }
}