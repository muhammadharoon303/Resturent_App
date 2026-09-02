import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/restaurant_repository.dart';
import '../../view_models/app_role_view_model.dart';
import '../../core/theme.dart';

class VendorDashboardScreen extends StatefulWidget {
  const VendorDashboardScreen({super.key});

  @override
  State<VendorDashboardScreen> createState() => _VendorDashboardScreenState();
}

class _VendorDashboardScreenState extends State<VendorDashboardScreen> {
  bool _isOpen = true;

  @override
  Widget build(BuildContext context) {
    final orderRepo = context.watch<OrderRepository>();
    final restRepo = context.watch<RestaurantRepository>();
    final roleVM = context.watch<AppRoleViewModel>();
    final active = orderRepo.activeOrder;
    final myRest = restRepo.allRestaurants.first; // Default active store: The Smash Burger Lab

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            tooltip: 'Back to Customer App',
            onPressed: () => roleVM.switchRole(AppRole.customer),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(myRest.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const Text('Vendor Partner Portal', style: TextStyle(color: AppColors.mutedText, fontSize: 12)),
            ],
          ),
          actions: [
            Switch(
              value: _isOpen,
              activeTrackColor: AppColors.accentTeal,
              onChanged: (val) => setState(() => _isOpen = val),
            ),
          ],
          bottom: const TabBar(
            labelColor: AppColors.primaryPink,
            indicatorColor: AppColors.primaryPink,
            tabs: [
              Tab(text: 'Kitchen Orders'),
              Tab(text: 'Menu Management'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Kitchen Orders Feed
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Today Sales Summary
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.darkText,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildSummaryItem('Today Revenue', 'Rs. 38,500', Colors.green),
                        _buildSummaryItem('Total Orders', '28', Colors.white),
                        _buildSummaryItem('Avg Prep Time', '14 min', AppColors.primaryPink),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  const Text('Live Kitchen Queue', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  active == null
                      ? const Center(child: Padding(padding: EdgeInsets.all(32), child: Text('No active kitchen orders.')))
                      : Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: const BorderSide(color: AppColors.primaryPink, width: 1.5),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Order #${active.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    Chip(
                                      label: Text(active.status.label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                      backgroundColor: AppColors.primaryPink,
                                    ),
                                  ],
                                ),
                                const Divider(height: 24),
                                const Text('Items to prepare:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                const SizedBox(height: 6),
                                ...active.items.map((i) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 2.0),
                                    child: Text('• ${i.quantity}x ${i.menuItem.name}', style: const TextStyle(fontSize: 14)),
                                  );
                                }),
                                const Divider(height: 24),
                                Row(
                                  children: [
                                    ElevatedButton(
                                      onPressed: () {
                                        orderRepo.updateStatusFromVendorOrRider(active.id, OrderStatus.preparing);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Accepted order! Kitchen started cooking.')),
                                        );
                                      },
                                      child: const Text('Accept & Cook'),
                                    ),
                                    const SizedBox(width: 8),
                                    OutlinedButton(
                                      onPressed: () {
                                        orderRepo.updateStatusFromVendorOrRider(active.id, OrderStatus.onTheWay);
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Marked ready for rider pickup.')),
                                        );
                                      },
                                      child: const Text('Mark Ready'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                ],
              ),
            ),

            // Tab 2: Menu Items Availability Manager
            ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: myRest.menuItems.length,
              itemBuilder: (context, index) {
                final item = myRest.menuItems[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: SwitchListTile(
                    title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: Text('\$${item.price.toStringAsFixed(2)} • ${item.categoryName}'),
                    value: item.isAvailable,
                    activeTrackColor: AppColors.primaryPink,
                    onChanged: (val) {
                      restRepo.toggleMenuItemAvailability(myRest.id, item.id);
                    },
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String val, Color color) {
    return Column(
      children: [
        Text(val, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}
