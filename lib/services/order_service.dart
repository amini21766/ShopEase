import '../models/order.dart' as app_models;
import '../models/cart_item.dart';
import 'firebase_service.dart';

class OrderService {
  // Create Order
  static Future<app_models.Order?> createOrder({
    required String userId,
    required List<CartItem> cartItems,
    required double totalAmount,
    required String shippingAddress,
    required String paymentMethod,
    String? customerEmail,
  }) async {
    try {
      final orderRef = FirebaseService.ordersCollection.doc();
      final order = app_models.Order(
        id: orderRef.id,
        userId: userId,
        items: cartItems,
        totalAmount: totalAmount,
        status: 'Pending',
        orderDate: DateTime.now(),
        shippingAddress: shippingAddress,
        paymentMethod: paymentMethod,
        customerEmail: customerEmail,
      );

      await orderRef.set(order.toJson());
      return order;
    } catch (e) {
      print('Error creating order: $e');
      return null;
    }
  }

  // Get User Orders
  static Stream<List<app_models.Order>> getUserOrders(String userId) {
    return FirebaseService.ordersCollection
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => app_models.Order.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  // Get Orders by Email (for guest users)
  static Stream<List<app_models.Order>> getOrdersByEmail(String email) {
    return FirebaseService.ordersCollection
        .where('customerEmail', isEqualTo: email)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => app_models.Order.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  // Update Order Status
  static Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await FirebaseService.ordersCollection.doc(orderId).update({
        'status': status,
      });
    } catch (e) {
      print('Error updating order status: $e');
      rethrow;
    }
  }

  // Cancel Order
  static Future<void> cancelOrder(String orderId) async {
    try {
      await FirebaseService.ordersCollection.doc(orderId).update({
        'status': 'Cancelled',
        'cancelledAt': DateTime.now(),
      });
    } catch (e) {
      print('Error cancelling order: $e');
      rethrow;
    }
  }
}