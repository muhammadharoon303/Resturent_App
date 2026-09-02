class CustomizationOption {
  final String id;
  final String name;
  final double price;
  final bool isDefault;

  const CustomizationOption({
    required this.id,
    required this.name,
    required this.price,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'price': price,
        'isDefault': isDefault,
      };

  factory CustomizationOption.fromJson(Map<String, dynamic> json) => CustomizationOption(
        id: json['id'],
        name: json['name'],
        price: (json['price'] as num).toDouble(),
        isDefault: json['isDefault'] ?? false,
      );
}

class OptionGroup {
  final String id;
  final String title;
  final bool isRequired;
  final bool allowMultiple;
  final int minSelections;
  final int maxSelections;
  final List<CustomizationOption> options;

  const OptionGroup({
    required this.id,
    required this.title,
    required this.isRequired,
    this.allowMultiple = false,
    this.minSelections = 0,
    this.maxSelections = 1,
    required this.options,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isRequired': isRequired,
        'allowMultiple': allowMultiple,
        'minSelections': minSelections,
        'maxSelections': maxSelections,
        'options': options.map((e) => e.toJson()).toList(),
      };

  factory OptionGroup.fromJson(Map<String, dynamic> json) => OptionGroup(
        id: json['id'],
        title: json['title'],
        isRequired: json['isRequired'],
        allowMultiple: json['allowMultiple'] ?? false,
        minSelections: json['minSelections'] ?? 0,
        maxSelections: json['maxSelections'] ?? 1,
        options: (json['options'] as List).map((e) => CustomizationOption.fromJson(e)).toList(),
      );
}

class MenuItem {
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String categoryName;
  final bool isPopular;
  final bool isAvailable;
  final List<OptionGroup> optionGroups;

  const MenuItem({
    required this.id,
    required this.restaurantId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.categoryName,
    this.isPopular = false,
    this.isAvailable = true,
    this.optionGroups = const [],
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'restaurantId': restaurantId,
        'name': name,
        'description': description,
        'price': price,
        'imageUrl': imageUrl,
        'categoryName': categoryName,
        'isPopular': isPopular,
        'isAvailable': isAvailable,
        'optionGroups': optionGroups.map((e) => e.toJson()).toList(),
      };

  factory MenuItem.fromJson(Map<String, dynamic> json) => MenuItem(
        id: json['id'],
        restaurantId: json['restaurantId'],
        name: json['name'],
        description: json['description'],
        price: (json['price'] as num).toDouble(),
        imageUrl: json['imageUrl'],
        categoryName: json['categoryName'],
        isPopular: json['isPopular'] ?? false,
        isAvailable: json['isAvailable'] ?? true,
        optionGroups: (json['optionGroups'] as List?)?.map((e) => OptionGroup.fromJson(e)).toList() ?? [],
      );
}

class Review {
  final String id;
  final String userName;
  final String userAvatarUrl;
  final double rating;
  final String comment;
  final DateTime date;

  const Review({
    required this.id,
    required this.userName,
    required this.userAvatarUrl,
    required this.rating,
    required this.comment,
    required this.date,
  });

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        id: json['id'],
        userName: json['userName'],
        userAvatarUrl: json['userAvatarUrl'],
        rating: (json['rating'] as num).toDouble(),
        comment: json['comment'],
        date: DateTime.parse(json['date']),
      );
}

class Restaurant {
  final String id;
  final String name;
  final String tagLine;
  final String imageUrl;
  final String logoUrl;
  final double rating;
  final int ratingCount;
  final String deliveryTime;
  final double deliveryFee;
  final double minOrderValue;
  final String distance;
  final List<String> cuisines;
  final bool isFeatured;
  final bool isFreeDelivery;
  final String? dealDiscountText;
  final bool isOpen;
  final double latitude;
  final double longitude;
  final List<MenuItem> menuItems;
  final List<Review> reviews;

  const Restaurant({
    required this.id,
    required this.name,
    required this.tagLine,
    required this.imageUrl,
    required this.logoUrl,
    required this.rating,
    required this.ratingCount,
    required this.deliveryTime,
    required this.deliveryFee,
    required this.minOrderValue,
    required this.distance,
    required this.cuisines,
    this.isFeatured = false,
    this.isFreeDelivery = false,
    this.dealDiscountText,
    this.isOpen = true,
    required this.latitude,
    required this.longitude,
    required this.menuItems,
    this.reviews = const [],
  });

  List<String> get categories {
    final set = <String>{'Popular'};
    for (final item in menuItems) {
      set.add(item.categoryName);
    }
    return set.toList();
  }
}

class CuisineCategory {
  final String id;
  final String name;
  final String iconAsset;
  final String imageUrl;

  const CuisineCategory({
    required this.id,
    required this.name,
    required this.iconAsset,
    required this.imageUrl,
  });
}
