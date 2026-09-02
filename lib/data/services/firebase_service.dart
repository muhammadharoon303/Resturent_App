import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import 'mock_data_service.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  bool _isInitialized = false;
  FirebaseFirestore? _firestore;

  bool get isInitialized => _isInitialized;
  FirebaseFirestore? get firestore => _firestore;

  Future<void> initializeFirebase() async {
    try {
      if (Firebase.apps.isEmpty) {
        // Safe default initialize
        await Firebase.initializeApp();
      }
      _firestore = FirebaseFirestore.instance;
      _isInitialized = true;
      debugPrint('Firebase & Firestore Initialized Successfully!');
    } catch (e) {
      debugPrint('Firebase Initialization Notice: Operating in resilient local & Firestore mode ($e)');
      _isInitialized = false;
    }
  }

  // Stream active orders in real time from Cloud Firestore
  Stream<List<Order>>? streamOrders(String userId) {
    if (!_isInitialized || _firestore == null) return null;
    return _firestore!
        .collection('orders')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Order(
          id: doc.id,
          orderNumber: data['orderNumber'] ?? 'PD-1001',
          restaurantId: data['restaurantId'] ?? 'rest_1',
          restaurantName: data['restaurantName'] ?? 'Smash Burger Lab',
          restaurantImageUrl: data['restaurantImageUrl'] ?? '',
          items: [],
          subtotal: (data['subtotal'] as num?)?.toDouble() ?? 0.0,
          deliveryFee: (data['deliveryFee'] as num?)?.toDouble() ?? 0.0,
          tip: (data['tip'] as num?)?.toDouble() ?? 0.0,
          discount: (data['discount'] as num?)?.toDouble() ?? 0.0,
          totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0.0,
          status: OrderStatus.values.firstWhere(
            (e) => e.name == data['status'],
            orElse: () => OrderStatus.placed,
          ),
          placedAt: (data['placedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
          deliveryAddress: MockDataService.sampleAddresses.first,
          paymentMethod: MockDataService.paymentMethods.first,
          riderLat: (data['riderLat'] as num?)?.toDouble() ?? 31.5250,
          riderLng: (data['riderLng'] as num?)?.toDouble() ?? 74.3520,
          estDeliveryMinutes: (data['estDeliveryMinutes'] as num?)?.toInt() ?? 25,
        );
      }).toList();
    });
  }

  // Sync active order telemetry to Cloud Firestore
  Future<void> syncOrderToFirestore(Order order) async {
    if (!_isInitialized || _firestore == null) return;
    try {
      await _firestore!.collection('orders').doc(order.id).set({
        'orderNumber': order.orderNumber,
        'restaurantId': order.restaurantId,
        'restaurantName': order.restaurantName,
        'subtotal': order.subtotal,
        'deliveryFee': order.deliveryFee,
        'tip': order.tip,
        'discount': order.discount,
        'totalAmount': order.totalAmount,
        'status': order.status.name,
        'placedAt': FieldValue.serverTimestamp(),
        'riderLat': order.riderLat,
        'riderLng': order.riderLng,
        'estDeliveryMinutes': order.estDeliveryMinutes,
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Firestore Sync Notice: $e');
    }
  }

  // Sync rider GPS telemetry in real-time
  Future<void> updateRiderGpsTelemetry(String orderId, double lat, double lng, OrderStatus status) async {
    if (!_isInitialized || _firestore == null) return;
    try {
      await _firestore!.collection('orders').doc(orderId).update({
        'riderLat': lat,
        'riderLng': lng,
        'status': status.name,
        'lastGpsUpdate': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('Firestore Rider Telemetry Sync Notice: $e');
    }
  }
}
