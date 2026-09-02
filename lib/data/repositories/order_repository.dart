import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import '../services/order_tracking_service.dart';
import '../services/firebase_service.dart';

class OrderRepository extends ChangeNotifier {
  final List<Order> _pastOrders = [];
  Order? _activeOrder;
  final OrderTrackingService _trackingService = OrderTrackingService();

  double _pandaPayBalance = 45.50;

  OrderRepository() {
    _trackingService.activeOrderNotifier.addListener(_onTrackingUpdate);
  }

  double get pandaPayBalance => _pandaPayBalance;
  List<Order> get pastOrders => List.unmodifiable(_pastOrders);
  Order? get activeOrder => _activeOrder;

  void _onTrackingUpdate() {
    final updated = _trackingService.activeOrderNotifier.value;
    if (updated != null) {
      _activeOrder = updated;

      if (updated.status == OrderStatus.delivered) {
        // Move to past orders if not present
        if (!_pastOrders.any((o) => o.id == updated.id)) {
          _pastOrders.insert(0, updated);
        } else {
          final index = _pastOrders.indexWhere((o) => o.id == updated.id);
          _pastOrders[index] = updated;
        }
      }
      notifyListeners();
    }
  }

  Order placeOrder({
    required String restaurantId,
    required String restaurantName,
    required String restaurantImageUrl,
    required List<CartItem> items,
    required double subtotal,
    required double deliveryFee,
    required double tip,
    required double discount,
    required double totalAmount,
    required DeliveryAddress deliveryAddress,
    required PaymentMethod paymentMethod,
    Voucher? voucher,
  }) {
    final orderId = 'ord_${DateTime.now().millisecondsSinceEpoch}';
    final orderNum = 'PD-${(1000 + _pastOrders.length + 1)}';

    if (paymentMethod.type == PaymentMethodType.pandaPay) {
      _pandaPayBalance = (_pandaPayBalance - totalAmount).clamp(0.0, 9999.0);
    }

    final newOrder = Order(
      id: orderId,
      orderNumber: orderNum,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      restaurantImageUrl: restaurantImageUrl,
      items: items,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      tip: tip,
      discount: discount,
      totalAmount: totalAmount,
      status: OrderStatus.placed,
      placedAt: DateTime.now(),
      deliveryAddress: deliveryAddress,
      paymentMethod: paymentMethod,
      voucher: voucher,
      riderLat: 31.5250,
      riderLng: 74.3520,
      estDeliveryMinutes: 30,
    );

    _activeOrder = newOrder;
    notifyListeners();

    // Sync order to Cloud Firestore database
    FirebaseService().syncOrderToFirestore(newOrder);

    // Launch live tracking simulation
    _trackingService.startSimulatedTracking(newOrder);
    return newOrder;
  }

  void topUpPandaPay(double amount) {
    _pandaPayBalance += amount;
    notifyListeners();
  }

  void updateStatusFromVendorOrRider(String orderId, OrderStatus newStatus) {
    if (_activeOrder != null && _activeOrder!.id == orderId) {
      _trackingService.updateOrderStatusManually(orderId, newStatus);
    }
  }

  @override
  void dispose() {
    _trackingService.activeOrderNotifier.removeListener(_onTrackingUpdate);
    super.dispose();
  }
}
