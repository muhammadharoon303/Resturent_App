import 'restaurant_model.dart';

enum OrderStatus {
  placed,
  accepted,
  preparing,
  onTheWay,
  delivered,
  cancelled;

  String get label {
    switch (this) {
      case OrderStatus.placed:
        return 'Order Placed';
      case OrderStatus.accepted:
        return 'Confirmed by Restaurant';
      case OrderStatus.preparing:
        return 'Preparing your meal';
      case OrderStatus.onTheWay:
        return 'Rider on the way';
      case OrderStatus.delivered:
        return 'Delivered';
      case OrderStatus.cancelled:
        return 'Cancelled';
    }
  }

  String get description {
    switch (this) {
      case OrderStatus.placed:
        return 'Waiting for restaurant confirmation';
      case OrderStatus.accepted:
        return 'Restaurant accepted your order';
      case OrderStatus.preparing:
        return 'Kitchen is cooking your food';
      case OrderStatus.onTheWay:
        return 'Rider has picked up & is heading to you';
      case OrderStatus.delivered:
        return 'Enjoy your meal!';
      case OrderStatus.cancelled:
        return 'Order was cancelled';
    }
  }

  int get stepIndex {
    switch (this) {
      case OrderStatus.placed:
        return 0;
      case OrderStatus.accepted:
        return 1;
      case OrderStatus.preparing:
        return 2;
      case OrderStatus.onTheWay:
        return 3;
      case OrderStatus.delivered:
        return 4;
      case OrderStatus.cancelled:
        return -1;
    }
  }
}

class DeliveryAddress {
  final String id;
  final String label; // Home, Work, Partner
  final String fullAddress;
  final String area;
  final String? buildingOrApartment;
  final String? instructions;
  final double latitude;
  final double longitude;

  const DeliveryAddress({
    required this.id,
    required this.label,
    required this.fullAddress,
    required this.area,
    this.buildingOrApartment,
    this.instructions,
    required this.latitude,
    required this.longitude,
  });
}

enum PaymentMethodType { cashOnDelivery, pandaPay, creditCard, digitalWallet }

class PaymentMethod {
  final String id;
  final PaymentMethodType type;
  final String title;
  final String subtitle;
  final String iconName;

  const PaymentMethod({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.iconName,
  });
}

class Voucher {
  final String id;
  final String code;
  final String title;
  final String description;
  final double? discountPercentage;
  final double? fixedDiscount;
  final double minSpend;
  final bool isFreeDelivery;

  const Voucher({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    this.discountPercentage,
    this.fixedDiscount,
    this.minSpend = 0.0,
    this.isFreeDelivery = false,
  });

  double calculateDiscount(double subtotal, double deliveryFee) {
    if (subtotal < minSpend) return 0.0;
    double discount = 0.0;
    if (isFreeDelivery) {
      discount += deliveryFee;
    }
    if (fixedDiscount != null) {
      discount += fixedDiscount!;
    } else if (discountPercentage != null) {
      discount += (subtotal * (discountPercentage! / 100));
    }
    return discount;
  }
}

class SelectedOptionInfo {
  final String groupTitle;
  final String optionName;
  final double optionPrice;

  const SelectedOptionInfo({
    required this.groupTitle,
    required this.optionName,
    required this.optionPrice,
  });
}

class CartItem {
  final String id;
  final MenuItem menuItem;
  final int quantity;
  final List<SelectedOptionInfo> selectedOptions;
  final String? specialInstructions;

  const CartItem({
    required this.id,
    required this.menuItem,
    required this.quantity,
    this.selectedOptions = const [],
    this.specialInstructions,
  });

  double get unitPrice {
    double total = menuItem.price;
    for (final opt in selectedOptions) {
      total += opt.optionPrice;
    }
    return total;
  }

  double get itemTotal => unitPrice * quantity;

  CartItem copyWith({
    int? quantity,
    List<SelectedOptionInfo>? selectedOptions,
    String? specialInstructions,
  }) {
    return CartItem(
      id: id,
      menuItem: menuItem,
      quantity: quantity ?? this.quantity,
      selectedOptions: selectedOptions ?? this.selectedOptions,
      specialInstructions: specialInstructions ?? this.specialInstructions,
    );
  }
}

class Order {
  final String id;
  final String orderNumber;
  final String restaurantId;
  final String restaurantName;
  final String restaurantImageUrl;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double tip;
  final double discount;
  final double totalAmount;
  final OrderStatus status;
  final DateTime placedAt;
  final DeliveryAddress deliveryAddress;
  final PaymentMethod paymentMethod;
  final Voucher? voucher;
  final String riderName;
  final String riderPhone;
  final String riderAvatarUrl;
  final String vehicleNumber;
  final double riderLat;
  final double riderLng;
  final int estDeliveryMinutes;

  const Order({
    required this.id,
    required this.orderNumber,
    required this.restaurantId,
    required this.restaurantName,
    required this.restaurantImageUrl,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.tip,
    required this.discount,
    required this.totalAmount,
    required this.status,
    required this.placedAt,
    required this.deliveryAddress,
    required this.paymentMethod,
    this.voucher,
    this.riderName = 'Tariq Mahmood',
    this.riderPhone = '+92 300 1234567',
    this.riderAvatarUrl = 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=150',
    this.vehicleNumber = 'LEA-4892 (Honda CG125)',
    required this.riderLat,
    required this.riderLng,
    required this.estDeliveryMinutes,
  });

  Order copyWith({
    OrderStatus? status,
    double? riderLat,
    double? riderLng,
    int? estDeliveryMinutes,
  }) {
    return Order(
      id: id,
      orderNumber: orderNumber,
      restaurantId: restaurantId,
      restaurantName: restaurantName,
      restaurantImageUrl: restaurantImageUrl,
      items: items,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      tip: tip,
      discount: discount,
      totalAmount: totalAmount,
      status: status ?? this.status,
      placedAt: placedAt,
      deliveryAddress: deliveryAddress,
      paymentMethod: paymentMethod,
      voucher: voucher,
      riderName: riderName,
      riderPhone: riderPhone,
      riderAvatarUrl: riderAvatarUrl,
      vehicleNumber: vehicleNumber,
      riderLat: riderLat ?? this.riderLat,
      riderLng: riderLng ?? this.riderLng,
      estDeliveryMinutes: estDeliveryMinutes ?? this.estDeliveryMinutes,
    );
  }
}
