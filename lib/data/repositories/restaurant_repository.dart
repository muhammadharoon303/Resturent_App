import 'package:flutter/foundation.dart';
import '../models/restaurant_model.dart';
import '../services/mock_data_service.dart';

class RestaurantRepository extends ChangeNotifier {
  List<Restaurant> _restaurants = [];
  final Set<String> _bookmarkedIds = {};
  String _searchQuery = '';
  String? _selectedCuisineId;

  RestaurantRepository() {
    _loadData();
  }

  void _loadData() {
    _restaurants = MockDataService.getSampleRestaurants();
    notifyListeners();
  }

  List<Restaurant> get allRestaurants => _restaurants;
  Set<String> get bookmarkedIds => _bookmarkedIds;
  String get searchQuery => _searchQuery;
  String? get selectedCuisineId => _selectedCuisineId;

  List<Restaurant> get filteredRestaurants {
    return _restaurants.where((r) {
      final matchesSearch = _searchQuery.isEmpty ||
          r.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          r.cuisines.any((c) => c.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          r.menuItems.any((m) => m.name.toLowerCase().contains(_searchQuery.toLowerCase()));

      final matchesCuisine = _selectedCuisineId == null ||
          _selectedCuisineId == 'all' ||
          r.cuisines.any((c) {
            final categoryObj = MockDataService.cuisineCategories.firstWhere(
              (cat) => cat.id == _selectedCuisineId,
              orElse: () => const CuisineCategory(id: '', name: '', iconAsset: '', imageUrl: ''),
            );
            return c.toLowerCase().contains(categoryObj.name.toLowerCase());
          });

      return matchesSearch && matchesCuisine;
    }).toList();
  }

  List<Restaurant> get featuredRestaurants {
    return _restaurants.where((r) => r.isFeatured).toList();
  }

  List<Restaurant> get dealsRestaurants {
    return _restaurants.where((r) => r.dealDiscountText != null || r.isFreeDelivery).toList();
  }

  Restaurant? getRestaurantById(String id) {
    try {
      return _restaurants.firstWhere((r) => r.id == id);
    } catch (_) {
      return null;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedCuisine(String? cuisineId) {
    if (_selectedCuisineId == cuisineId) {
      _selectedCuisineId = null;
    } else {
      _selectedCuisineId = cuisineId;
    }
    notifyListeners();
  }

  void toggleBookmark(String restaurantId) {
    if (_bookmarkedIds.contains(restaurantId)) {
      _bookmarkedIds.remove(restaurantId);
    } else {
      _bookmarkedIds.add(restaurantId);
    }
    notifyListeners();
  }

  bool isBookmarked(String restaurantId) {
    return _bookmarkedIds.contains(restaurantId);
  }

  void toggleMenuItemAvailability(String restaurantId, String menuItemId) {
    final restIndex = _restaurants.indexWhere((r) => r.id == restaurantId);
    if (restIndex != -1) {
      final rest = _restaurants[restIndex];
      final itemIndex = rest.menuItems.indexWhere((m) => m.id == menuItemId);
      if (itemIndex != -1) {
        final currentItem = rest.menuItems[itemIndex];
        final updatedItem = MenuItem(
          id: currentItem.id,
          restaurantId: currentItem.restaurantId,
          name: currentItem.name,
          description: currentItem.description,
          price: currentItem.price,
          imageUrl: currentItem.imageUrl,
          categoryName: currentItem.categoryName,
          isPopular: currentItem.isPopular,
          isAvailable: !currentItem.isAvailable,
          optionGroups: currentItem.optionGroups,
        );

        final updatedMenuItems = List<MenuItem>.from(rest.menuItems);
        updatedMenuItems[itemIndex] = updatedItem;

        _restaurants[restIndex] = Restaurant(
          id: rest.id,
          name: rest.name,
          tagLine: rest.tagLine,
          imageUrl: rest.imageUrl,
          logoUrl: rest.logoUrl,
          rating: rest.rating,
          ratingCount: rest.ratingCount,
          deliveryTime: rest.deliveryTime,
          deliveryFee: rest.deliveryFee,
          minOrderValue: rest.minOrderValue,
          distance: rest.distance,
          cuisines: rest.cuisines,
          isFeatured: rest.isFeatured,
          isFreeDelivery: rest.isFreeDelivery,
          dealDiscountText: rest.dealDiscountText,
          isOpen: rest.isOpen,
          latitude: rest.latitude,
          longitude: rest.longitude,
          menuItems: updatedMenuItems,
          reviews: rest.reviews,
        );
        notifyListeners();
      }
    }
  }
}
