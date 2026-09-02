import 'package:flutter/foundation.dart';
import '../../data/models/restaurant_model.dart';
import '../../data/models/order_model.dart';
import '../../data/services/mock_data_service.dart';

class CartViewModel extends ChangeNotifier {
  String? _currentRestaurantId;
  String? _currentRestaurantName;
  String? _currentRestaurantImageUrl;
  double _currentRestaurantDeliveryFee = 1.49;
  double _currentRestaurantMinOrder = 8.00;

  final List<CartItem> _items = [];
  Voucher? _appliedVoucher;
  double _tipAmount = 1.00;
  String? _voucherError;

  String? get currentRestaurantId => _currentRestaurantId;
  String? get currentRestaurantName => _currentRestaurantName;
  String? get currentRestaurantImageUrl => _currentRestaurantImageUrl;
  List<CartItem> get items => List.unmodifiable(_items);
  Voucher? get appliedVoucher => _appliedVoucher;
  double get tipAmount => _tipAmount;
  String? get voucherError => _voucherError;

  bool get isEmpty => _items.isEmpty;
  int get totalItemCount => _items.fold(0, (sum, i) => sum + i.quantity);

  double get subtotal {
    return _items.fold(0.0, (sum, item) => sum + item.itemTotal);
  }

  double get deliveryFee {
    if (isEmpty) return 0.0;
    if (_appliedVoucher != null && _appliedVoucher!.isFreeDelivery) {
      return 0.0;
    }
    return _currentRestaurantDeliveryFee;
  }

  double get discount {
    if (_appliedVoucher == null || isEmpty) return 0.0;
    return _appliedVoucher!.calculateDiscount(subtotal, _currentRestaurantDeliveryFee);
  }

  double get totalAmount {
    if (isEmpty) return 0.0;
    final total = subtotal + deliveryFee + _tipAmount - discount;
    return total < 0 ? 0.0 : total;
  }

  bool get meetsMinOrder => subtotal >= _currentRestaurantMinOrder;
  double get minOrderShortfall => (_currentRestaurantMinOrder - subtotal).clamp(0.0, 999.0);

  bool addItem({
    required Restaurant restaurant,
    required MenuItem menuItem,
    int quantity = 1,
    List<SelectedOptionInfo> selectedOptions = const [],
    String? specialInstructions,
  }) {
    // If cart has items from another restaurant, return false to ask confirmation
    if (_items.isNotEmpty && _currentRestaurantId != restaurant.id) {
      return false;
    }

    _currentRestaurantId = restaurant.id;
    _currentRestaurantName = restaurant.name;
    _currentRestaurantImageUrl = restaurant.imageUrl;
    _currentRestaurantDeliveryFee = restaurant.deliveryFee;
    _currentRestaurantMinOrder = restaurant.minOrderValue;

    final cartItemId = 'ci_${DateTime.now().millisecondsSinceEpoch}_${_items.length}';
    _items.add(CartItem(
      id: cartItemId,
      menuItem: menuItem,
      quantity: quantity,
      selectedOptions: selectedOptions,
      specialInstructions: specialInstructions,
    ));

    notifyListeners();
    return true;
  }

  void updateQuantity(String cartItemId, int delta) {
    final index = _items.indexWhere((i) => i.id == cartItemId);
    if (index != -1) {
      final item = _items[index];
      final newQty = item.quantity + delta;
      if (newQty <= 0) {
        _items.removeAt(index);
        if (_items.isEmpty) {
          clearCart();
          return;
        }
      } else {
        _items[index] = item.copyWith(quantity: newQty);
      }
      notifyListeners();
    }
  }

  void setTip(double amount) {
    _tipAmount = amount;
    notifyListeners();
  }

  bool applyVoucherCode(String code) {
    _voucherError = null;
    final cleanCode = code.trim().toUpperCase();

    final found = MockDataService.sampleVouchers.firstWhere(
      (v) => v.code == cleanCode,
      orElse: () => const Voucher(id: '', code: '', title: '', description: ''),
    );

    if (found.id.isEmpty) {
      _voucherError = 'Invalid promo code. Try PANDA50 or FREEDEL';
      notifyListeners();
      return false;
    }

    if (subtotal < found.minSpend) {
      _voucherError = 'Minimum spend of \$${found.minSpend.toStringAsFixed(2)} required for this voucher.';
      notifyListeners();
      return false;
    }

    _appliedVoucher = found;
    notifyListeners();
    return true;
  }

  void removeVoucher() {
    _appliedVoucher = null;
    _voucherError = null;
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _currentRestaurantId = null;
    _currentRestaurantName = null;
    _currentRestaurantImageUrl = null;
    _appliedVoucher = null;
    _voucherError = null;
    _tipAmount = 1.00;
    notifyListeners();
  }
}
