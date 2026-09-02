import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/restaurant_model.dart';
import '../../../data/services/mock_data_service.dart';
import '../../view_models/cart_view_model.dart';
import '../../core/theme.dart';
import 'cart_checkout_screen.dart';

class PandamartScreen extends StatefulWidget {
  const PandamartScreen({super.key});

  @override
  State<PandamartScreen> createState() => _PandamartScreenState();
}

class _PandamartScreenState extends State<PandamartScreen> {
  String _selectedCat = 'All';

  @override
  Widget build(BuildContext context) {
    final cartVM = context.watch<CartViewModel>();
    final allItems = MockDataService.getPandamartItems();

    final filtered = _selectedCat == 'All'
        ? allItems
        : allItems.where((i) => i.categoryName == _selectedCat).toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFD81B60),
        title: Row(
          children: const [
            Icon(Icons.shopping_basket, color: Colors.white),
            SizedBox(width: 8),
            Text('pandamart', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
          ],
        ),
      ),
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              // Hero Store Banner
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.all(20),
                  color: const Color(0xFFFCE4EC),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('15 min Delivery ⚡', style: TextStyle(color: AppColors.primaryPink, fontWeight: FontWeight.bold, fontSize: 16)),
                            SizedBox(height: 4),
                            Text('Fresh Groceries, Snacks & Essentials delivered to your doorstep instantly.', style: TextStyle(fontSize: 12, color: AppColors.darkText)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(Icons.flash_on, size: 50, color: AppColors.primaryPink),
                    ],
                  ),
                ),
              ),

              // Category Filter Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['All', 'Dairy & Eggs', 'Snacks & Munchies', 'Beverages', 'Fresh Fruits & Veg', 'Bakery & Spreads'].map((cat) {
                        final isSelected = _selectedCat == cat;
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
                            onSelected: (_) => setState(() => _selectedCat = cat),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),

              // Items Grid
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.66,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = filtered[index];
                      return _buildGroceryCard(context, item, cartVM);
                    },
                    childCount: filtered.length,
                  ),
                ),
              ),

              const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
            ],
          ),

          // Bottom Cart View Button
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
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8)],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                          child: Text('${cartVM.totalItemCount}', style: const TextStyle(color: AppColors.primaryPink, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 12),
                        const Text('View Basket', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                        const Spacer(),
                        Text('Rs. ${cartVM.totalAmount.toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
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

  Widget _buildGroceryCard(BuildContext context, MenuItem item, CartViewModel cartVM) {
    const mockStore = Restaurant(
      id: 'pandamart_store',
      name: 'pandamart Superstore',
      tagLine: 'Fast 15-min delivery',
      imageUrl: '',
      logoUrl: '',
      rating: 4.9,
      ratingCount: 500,
      deliveryTime: '15 min',
      deliveryFee: 0.99,
      minOrderValue: 5.00,
      distance: '0.5 km',
      cuisines: ['Groceries'],
      latitude: 31.5200,
      longitude: 74.3500,
      menuItems: [],
    );

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    item.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(color: Colors.grey.shade200),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Rs. ${item.price.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.primaryPink, fontWeight: FontWeight.bold, fontSize: 14)),
                InkWell(
                  onTap: () {
                    cartVM.addItem(
                      restaurant: mockStore,
                      menuItem: item,
                      quantity: 1,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: AppColors.primaryPink,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
