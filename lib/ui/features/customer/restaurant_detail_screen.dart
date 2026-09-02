import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/restaurant_model.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/restaurant_repository.dart';
import '../../view_models/cart_view_model.dart';
import '../../core/theme.dart';
import '../../core/widgets/badge_pill.dart';
import 'item_customization_dialog.dart';
import 'cart_checkout_screen.dart';

class RestaurantDetailScreen extends StatefulWidget {
  final Restaurant restaurant;

  const RestaurantDetailScreen({super.key, required this.restaurant});

  @override
  State<RestaurantDetailScreen> createState() => _RestaurantDetailScreenState();
}

class _RestaurantDetailScreenState extends State<RestaurantDetailScreen> {
  String _selectedCategory = 'Popular';
  String _menuSearchQuery = '';

  @override
  Widget build(BuildContext context) {
    final restRepo = context.watch<RestaurantRepository>();
    final cartVM = context.watch<CartViewModel>();
    final isBookmarked = restRepo.isBookmarked(widget.restaurant.id);
    final currentRest = restRepo.getRestaurantById(widget.restaurant.id) ?? widget.restaurant;

    final categories = currentRest.categories;
    final filteredItems = currentRest.menuItems.where((item) {
      final isAvailable = item.isAvailable;
      final matchesSearch = _menuSearchQuery.isEmpty || item.name.toLowerCase().contains(_menuSearchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'Popular' ? true : item.categoryName == _selectedCategory;
      return isAvailable && matchesSearch && matchesCategory;
    }).toList();

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Cover Image Header
              SliverAppBar(
                expandedHeight: 200.0,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        widget.restaurant.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade300),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.black45, Colors.transparent, Colors.black54],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      isBookmarked ? Icons.favorite : Icons.favorite_border,
                      color: isBookmarked ? AppColors.primaryPink : Colors.white,
                    ),
                    onPressed: () => restRepo.toggleBookmark(widget.restaurant.id),
                  ),
                ],
              ),

              // Restaurant Info & Details Card
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              widget.restaurant.name,
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                            ),
                          ),
                          BadgePill.rating(widget.restaurant.rating, count: widget.restaurant.ratingCount),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.restaurant.tagLine,
                        style: TextStyle(color: AppColors.mutedText, fontSize: 13),
                      ),
                      const SizedBox(height: 12),

                      // Delivery Meta Row
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.backgroundLight,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildMetaCol(Icons.timer, widget.restaurant.deliveryTime, 'Delivery Time'),
                            _buildMetaCol(Icons.two_wheeler, '\$${widget.restaurant.deliveryFee.toStringAsFixed(2)}', 'Delivery Fee'),
                            _buildMetaCol(Icons.shopping_bag_outlined, '\$${widget.restaurant.minOrderValue.toStringAsFixed(2)}', 'Min Order'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Deal Discount Pill if any
                      if (widget.restaurant.dealDiscountText != null)
                        BadgePill.deal(widget.restaurant.dealDiscountText!),

                      const SizedBox(height: 16),

                      // Menu Search Bar
                      TextField(
                        onChanged: (val) => setState(() => _menuSearchQuery = val),
                        decoration: InputDecoration(
                          hintText: 'Search in menu...',
                          prefixIcon: const Icon(Icons.search, color: AppColors.mutedText),
                          filled: true,
                          fillColor: Colors.grey.shade100,
                          contentPadding: const EdgeInsets.symmetric(vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Category Filter Tabs
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: categories.map((cat) {
                            final isSelected = _selectedCategory == cat;
                            return Padding(
                              padding: const EdgeInsets.only(right: 8.0),
                              child: ChoiceChip(
                                label: Text(cat),
                                selected: isSelected,
                                selectedColor: AppColors.primaryPink,
                                labelStyle: TextStyle(
                                  color: isSelected ? Colors.white : AppColors.darkText,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                ),
                                onSelected: (_) {
                                  setState(() => _selectedCategory = cat);
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _selectedCategory,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),

              // Menu Items List
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = filteredItems[index];
                    return _buildMenuItemTile(context, item, cartVM);
                  },
                  childCount: filteredItems.length,
                ),
              ),

              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),

          // Bottom Persistent Cart Button
          if (!cartVM.isEmpty)
            Positioned(
              bottom: 12,
              left: 16,
              right: 16,
              child: SafeArea(
                child: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartCheckoutScreen()),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primaryPink,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${cartVM.totalItemCount}',
                            style: const TextStyle(color: AppColors.primaryPink, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'View your cart',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const Spacer(),
                        Text(
                          'Rs. ${cartVM.totalAmount.toStringAsFixed(0)}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMetaCol(IconData icon, String val, String label) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.primaryPink),
            const SizedBox(width: 4),
            Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
        Text(label, style: TextStyle(color: AppColors.mutedText, fontSize: 11)),
      ],
    );
  }

  Widget _buildMenuItemTile(BuildContext context, MenuItem item, CartViewModel cartVM) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                      if (item.isPopular) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text('POPULAR', style: TextStyle(color: Colors.orange, fontSize: 9, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: AppColors.mutedText, fontSize: 12),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Rs. ${item.price.toStringAsFixed(0)}',
                    style: const TextStyle(color: AppColors.primaryPink, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    item.imageUrl,
                    height: 80,
                    width: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(height: 80, width: 80, color: Colors.grey.shade200),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: InkWell(
                    onTap: () {
                      if (!item.isAvailable) return;

                      if (item.optionGroups.isNotEmpty) {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => ItemCustomizationDialog(
                            menuItem: item,
                            onAddToCart: (qty, options, instructions) {
                              _handleAddToCart(context, item, qty, options, instructions);
                            },
                          ),
                        );
                      } else {
                        _handleAddToCart(context, item, 1, [], null);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.primaryPink,
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
                      ),
                      child: const Icon(Icons.add, color: Colors.white, size: 20),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _handleAddToCart(BuildContext context, MenuItem item, int qty, List<SelectedOptionInfo> options, String? instructions) {
    final cartVM = context.read<CartViewModel>();
    final success = cartVM.addItem(
      restaurant: widget.restaurant,
      menuItem: item,
      quantity: qty,
      selectedOptions: options,
      specialInstructions: instructions,
    );

    if (!success) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Start new basket?'),
          content: Text('Your basket already contains items from ${cartVM.currentRestaurantName}. Would you like to clear your basket and add items from ${widget.restaurant.name}?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                cartVM.clearCart();
                cartVM.addItem(
                  restaurant: widget.restaurant,
                  menuItem: item,
                  quantity: qty,
                  selectedOptions: options,
                  specialInstructions: instructions,
                );
                Navigator.pop(context);
              },
              child: const Text('Start New Basket'),
            ),
          ],
        ),
      );
    }
  }
}
