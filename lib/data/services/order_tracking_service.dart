import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import 'firebase_service.dart';

class OrderTrackingService {
  static final OrderTrackingService _instance = OrderTrackingService._internal();
  factory OrderTrackingService() => _instance;
  OrderTrackingService._internal();

  final Map<String, Timer> _activeTimers = {};
  final ValueNotifier<Order?> activeOrderNotifier = ValueNotifier<Order?>(null);

  void startSimulatedTracking(Order initialOrder) {
    activeOrderNotifier.value = initialOrder;
    _cancelTimer(initialOrder.id);

    int elapsedSeconds = 0;

    final timer = Timer.periodic(const Duration(seconds: 3), (t) {
      elapsedSeconds += 3;
      final current = activeOrderNotifier.value;
      if (current == null || current.id != initialOrder.id) {
        t.cancel();
        return;
      }

      if (elapsedSeconds < 6) {
        // Step 1: Accepted
        if (current.status != OrderStatus.accepted) {
          final updated = current.copyWith(
            status: OrderStatus.accepted,
            estDeliveryMinutes: 25,
          );
          activeOrderNotifier.value = updated;
          FirebaseService().updateRiderGpsTelemetry(current.id, current.riderLat, current.riderLng, OrderStatus.accepted);
        }
      } else if (elapsedSeconds < 14) {
        // Step 2: Preparing
        if (current.status != OrderStatus.preparing) {
          final updated = current.copyWith(
            status: OrderStatus.preparing,
            estDeliveryMinutes: 20,
          );
          activeOrderNotifier.value = updated;
          FirebaseService().updateRiderGpsTelemetry(current.id, current.riderLat, current.riderLng, OrderStatus.preparing);
        }
      } else if (elapsedSeconds < 30) {
        // Step 3: On The Way (Rider Moving)
        final progress = ((elapsedSeconds - 14) / 16.0).clamp(0.0, 1.0);

        // Interpolate position from restaurant to delivery address
        final startLat = 31.5250;
        final startLng = 74.3520;
        final endLat = current.deliveryAddress.latitude;
        final endLng = current.deliveryAddress.longitude;

        final currentLat = startLat + (endLat - startLat) * progress;
        final currentLng = startLng + (endLng - startLng) * progress;
        final remainingMins = ((1.0 - progress) * 15).round() + 1;

        final updated = current.copyWith(
          status: OrderStatus.onTheWay,
          riderLat: currentLat,
          riderLng: currentLng,
          estDeliveryMinutes: remainingMins,
        );
        activeOrderNotifier.value = updated;
        FirebaseService().updateRiderGpsTelemetry(current.id, currentLat, currentLng, OrderStatus.onTheWay);
      } else {
        // Step 4: Delivered
        final updated = current.copyWith(
          status: OrderStatus.delivered,
          riderLat: current.deliveryAddress.latitude,
          riderLng: current.deliveryAddress.longitude,
          estDeliveryMinutes: 0,
        );
        activeOrderNotifier.value = updated;
        FirebaseService().updateRiderGpsTelemetry(current.id, current.deliveryAddress.latitude, current.deliveryAddress.longitude, OrderStatus.delivered);
        t.cancel();
      }
    });

    _activeTimers[initialOrder.id] = timer;
  }

  void updateOrderStatusManually(String orderId, OrderStatus newStatus) {
    final current = activeOrderNotifier.value;
    if (current != null && current.id == orderId) {
      activeOrderNotifier.value = current.copyWith(status: newStatus);
    }
  }

  void _cancelTimer(String orderId) {
    _activeTimers[orderId]?.cancel();
    _activeTimers.remove(orderId);
  }

  void dispose() {
    for (final t in _activeTimers.values) {
      t.cancel();
    }
    _activeTimers.clear();
  }
}
