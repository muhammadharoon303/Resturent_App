import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/restaurant_model.dart';
import '../../../data/repositories/restaurant_repository.dart';
import '../../../data/repositories/location_repository.dart';
import '../../../data/services/mock_data_service.dart';
import '../../core/theme.dart';
import '../../core/widgets/badge_pill.dart';
import '../../core/widgets/location_selector_dialog.dart';
import '../../core/widgets/interactive_gps_map_picker.dart';
import '../../core/widgets/auto_animated_offer_carousel.dart';
import 'restaurant_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final restRepo = context.watch<RestaurantRepository>();
    final locationRepo = context.watch<LocationRepository>();
    final activeLocation = locationRepo.activeAddress;
    final topPadding = MediaQuery.of(context).padding.top;

    return CustomScrollView(
      slivers: [
        // App Bar / Header
        SliverToBoxAdapter(
          child: Container(
            padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 16),
            decoration: const BoxDecoration(
              color: AppColors.primaryPink,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header Row (Location & Role Indicator)
                InkWell(
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const LocationSelectorDialog(),
                    );
                  },
                  child: Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.white, size: 24),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Deliver to ${activeLocation.label}',
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 20),
                              ],
                            ),
                            Text(
                              '${activeLocation.fullAddress} (${activeLocation.latitude.toStringAsFixed(3)}, ${activeLocation.longitude.toStringAsFixed(3)})',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white70, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.map_rounded, color: Colors.white),
                        tooltip: 'Open Interactive GPS Map',
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const InteractiveGpsMapPicker(),
                            ),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.tune, color: Colors.white),
                        onPressed: () {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) => const LocationSelectorDialog(),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Search Bar Input
                TextField(
                  onChanged: (val) => restRepo.setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Search for food, burgers, sushi or restaurants...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.mutedText),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Main Body Sections
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Auto-Animated & Scrollable Promo Banners Carousel
                const AutoAnimatedOfferCarousel(),
                const SizedBox(height: 24),

                // Cuisine Categories Section
                const Text('What are you craving?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 100,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: MockDataService.cuisineCategories.length,
                    itemBuilder: (context, index) {
                      final cat = MockDataService.cuisineCategories[index];
                      final isSelected = restRepo.selectedCuisineId == cat.id;

                      return InkWell(
                        onTap: () => restRepo.setSelectedCuisine(cat.id),
                        child: Container(
                          width: 80,
                          margin: const EdgeInsets.only(right: 12),
                          child: Column(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: isSelected ? AppColors.primaryPinkLight : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isSelected ? AppColors.primaryPink : Colors.grey.shade200,
                                    width: isSelected ? 2 : 1,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.network(
                                    cat.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade200),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                cat.name,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                  color: isSelected ? AppColors.primaryPink : AppColors.darkText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // Top Featured Restaurants Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Top Rated Restaurants', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    TextButton(
                      onPressed: () => restRepo.setSelectedCuisine(null),
                      child: const Text('View All', style: TextStyle(color: AppColors.primaryPink)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),

        // Restaurant Cards Grid / List
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final restaurant = restRepo.filteredRestaurants[index];
              return _buildRestaurantCard(context, restaurant, restRepo);
            },
            childCount: restRepo.filteredRestaurants.length,
          ),
        ),

        const SliverPadding(padding: EdgeInsets.only(bottom: 120)),
      ],
    );
  }

  Widget _buildRestaurantCard(BuildContext context, Restaurant r, RestaurantRepository repo) {
    final isBookmarked = repo.isBookmarked(r.id);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RestaurantDetailScreen(restaurant: r),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Stack
            Stack(
              children: [
                Hero(
                  tag: 'restaurant_image_${r.id}',
                  child: Image.network(
                    r.imageUrl,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(height: 160, color: Colors.grey.shade300),
                  ),
                ),
                // Top Right Bookmark Heart
                Positioned(
                  top: 10,
                  right: 10,
                  child: InkWell(
                    onTap: () => repo.toggleBookmark(r.id),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                      ),
                      child: Icon(
                        isBookmarked ? Icons.favorite : Icons.favorite_border,
                        color: isBookmarked ? AppColors.primaryPink : AppColors.darkText,
                        size: 20,
                      ),
                    ),
                  ),
                ),
                // Delivery Time Badge Bottom Left
                Positioned(
                  bottom: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer, size: 14, color: AppColors.primaryPink),
                        const SizedBox(width: 4),
                        Text(r.deliveryTime, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Card Body Info
            Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          r.name,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ),
                      BadgePill.rating(r.rating, count: r.ratingCount),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${r.cuisines.join(' • ')} • ${r.distance}',
                    style: TextStyle(color: AppColors.mutedText, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (r.isFreeDelivery) ...[
                        BadgePill.freeDelivery(),
                        const SizedBox(width: 8),
                      ],
                      if (r.dealDiscountText != null)
                        BadgePill.deal(r.dealDiscountText!),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
