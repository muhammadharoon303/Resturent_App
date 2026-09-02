import 'package:flutter_test/flutter_test.dart';
import 'package:delivery_app/data/models/restaurant_model.dart';
import 'package:delivery_app/ui/view_models/cart_view_model.dart';

void main() {
  group('CartViewModel Tests', () {
    late CartViewModel cart;
    late Restaurant dummyRest;
    late MenuItem dummyItem;

    setUp(() {
      cart = CartViewModel();
      dummyRest = const Restaurant(
        id: 'rest_test',
        name: 'Test Burger Lab',
        tagLine: 'Best burgers',
        imageUrl: '',
        logoUrl: '',
        rating: 4.8,
        ratingCount: 100,
        deliveryTime: '20 min',
        deliveryFee: 2.00,
        minOrderValue: 10.00,
        distance: '1 km',
        cuisines: ['Burgers'],
        latitude: 31.5,
        longitude: 74.3,
        menuItems: [],
      );

      dummyItem = const MenuItem(
        id: 'item_1',
        restaurantId: 'rest_test',
        name: 'Classic Smash Burger',
        description: 'Beef patty & cheese',
        price: 8.00,
        imageUrl: '',
        categoryName: 'Burgers',
      );
    });

    test('Add item updates quantity and subtotal correctly', () {
      expect(cart.isEmpty, true);

      final added = cart.addItem(
        restaurant: dummyRest,
        menuItem: dummyItem,
        quantity: 2,
      );

      expect(added, true);
      expect(cart.totalItemCount, 2);
      expect(cart.subtotal, 16.00);
      expect(cart.meetsMinOrder, true);
    });

    test('Voucher PANDA50 applies 50% discount on subtotal', () {
      cart.addItem(
        restaurant: dummyRest,
        menuItem: dummyItem,
        quantity: 2, // Subtotal = $16.00
      );

      final applied = cart.applyVoucherCode('PANDA50'); // 50% off above $12 (max discount calculation)
      expect(applied, true);
      expect(cart.appliedVoucher?.code, 'PANDA50');
      expect(cart.discount, 8.00);
      expect(cart.totalAmount, (16.00 + 2.00 + 1.00 - 8.00)); // Subtotal + Delivery + Tip - Discount
    });

    test('Voucher FREEDEL waives delivery fee', () {
      cart.addItem(
        restaurant: dummyRest,
        menuItem: dummyItem,
        quantity: 2,
      );

      final applied = cart.applyVoucherCode('FREEDEL');
      expect(applied, true);
      expect(cart.deliveryFee, 0.0);
    });
  });
}
