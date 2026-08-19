import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/order_service.dart';

class OrderProvider extends ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;

  Future<Order?> createOrder({
    required List<CartItem> cartItems,
    required double totalAmount,
    required String shippingAddress,
    required String paymentMethod,
    String? customerEmail,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final currentUser = firebase_auth.FirebaseAuth.instance.currentUser;

      // If user is not logged in, create order as guest
      String userId;
      if (currentUser != null) {
        userId = currentUser.uid;
      } else {
        // Generate a guest user ID
        userId = 'guest_${DateTime.now().millisecondsSinceEpoch}';
      }

      final order = await OrderService.createOrder(
        userId: userId,
        cartItems: cartItems,
        totalAmount: totalAmount,
        shippingAddress: shippingAddress,
        paymentMethod: paymentMethod,
        customerEmail: customerEmail,
      );

      if (order != null) {
        _orders.insert(0, order);
      }

      _isLoading = false;
      notifyListeners();
      return order;
    } catch (e) {
      print('Error creating order: $e');
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  void cancelOrder(String orderId) {
    _orders = _orders.map((order) {
      if (order.id == orderId) {
        return Order(
          id: order.id,
          userId: order.userId,
          items: order.items,
          totalAmount: order.totalAmount,
          status: 'Cancelled',
          orderDate: order.orderDate,
          shippingAddress: order.shippingAddress,
          paymentMethod: order.paymentMethod,
          cancelledAt: DateTime.now(),
          customerEmail: order.customerEmail,
        );
      }
      return order;
    }).toList();
    notifyListeners();
  }
}