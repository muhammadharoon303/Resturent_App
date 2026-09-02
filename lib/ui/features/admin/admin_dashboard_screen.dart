import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/restaurant_repository.dart';
import '../../view_models/app_role_view_model.dart';
import '../../core/theme.dart';
import '../../core/widgets/interactive_map_widget.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final roleVM = context.watch<AppRoleViewModel>();
    final orderRepo = context.watch<OrderRepository>();
    final restRepo = context.watch<RestaurantRepository>();
    final activeOrder = orderRepo.activeOrder;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E1B4B), // Deep Admin Indigo
          foregroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            tooltip: 'Back to Customer App',
            onPressed: () => roleVM.switchRole(AppRole.customer),
          ),
          title: Row(
            children: const [
              Icon(Icons.admin_panel_settings, color: AppColors.accentTeal),
              SizedBox(width: 8),
              Text('Platform Admin Console', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.white)),
            ],
          ),
          bottom: const TabBar(
            labelColor: AppColors.accentTeal,
            unselectedLabelColor: Colors.white70,
            indicatorColor: AppColors.accentTeal,
            tabs: [
              Tab(text: 'Fleet GPS Map'),
              Tab(text: 'Live Dispatch'),
              Tab(text: 'System Metrics'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Live Fleet GPS Map
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF312E81),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: const [
                        Icon(Icons.radar, color: AppColors.accentTeal),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Real-Time Rider GPS Fleet Monitoring Console',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  InteractiveMapWidget(
                    riderLat: activeOrder?.riderLat ?? 31.5250,
                    riderLng: activeOrder?.riderLng ?? 74.3520,
                    statusText: activeOrder != null ? 'Rider #${activeOrder.riderName} (${activeOrder.status.label})' : '18 Active Riders On Fleet',
                    estTimeText: activeOrder != null ? '${activeOrder.estDeliveryMinutes} min ETA' : 'GPS Connected',
                  ),
                  const SizedBox(height: 20),

                  const Text('Active Fleet Telemetry', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.primaryPinkLight,
                        child: Icon(Icons.two_wheeler, color: AppColors.primaryPink),
                      ),
                      title: Text(activeOrder?.riderName ?? 'Tariq Mahmood (Rider #104)', style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(activeOrder != null ? 'Delivering Order #${activeOrder.orderNumber} to ${activeOrder.deliveryAddress.area}' : 'Available • Near Gulberg Sector B'),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.green.shade100, borderRadius: BorderRadius.circular(12)),
                        child: const Text('ONLINE', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 10)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Tab 2: Live Dispatch Queue
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Platform Orders Dispatch Control', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  activeOrder == null
                      ? const Card(
                          child: Padding(
                            padding: EdgeInsets.all(32),
                            child: Center(child: Text('No active orders currently processing.')),
                          ),
                        )
                      : Card(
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
                                    Text('Order #${activeOrder.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    Chip(
                                      label: Text(activeOrder.status.label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                      backgroundColor: AppColors.primaryPink,
                                    ),
                                  ],
                                ),
                                const Divider(height: 20),
                                Text('Customer: ${activeOrder.deliveryAddress.fullAddress}', style: const TextStyle(fontSize: 13)),
                                Text('Vendor: ${activeOrder.restaurantName}', style: const TextStyle(fontSize: 13)),
                                Text('Total Amount: \$${activeOrder.totalAmount.toStringAsFixed(2)} (${activeOrder.paymentMethod.title})', style: const TextStyle(fontWeight: FontWeight.bold)),
                                const Divider(height: 20),
                                const Text('Admin Force Actions:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    ElevatedButton(
                                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.accentTeal),
                                      onPressed: () {
                                        orderRepo.updateStatusFromVendorOrRider(activeOrder.id, OrderStatus.onTheWay);
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Admin dispatches rider to delivery route.')));
                                      },
                                      child: const Text('Force Dispatch Rider'),
                                    ),
                                    OutlinedButton(
                                      onPressed: () {
                                        orderRepo.updateStatusFromVendorOrRider(activeOrder.id, OrderStatus.delivered);
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Admin force completed delivery.')));
                                      },
                                      child: const Text('Force Mark Delivered'),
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

            // Tab 3: System Overview Metrics
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('System Health & Performance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildAdminStat('Daily Gross GMV', 'Rs. 415,000', Icons.payments, Colors.green),
                      const SizedBox(width: 10),
                      _buildAdminStat('Total Orders Today', '142', Icons.shopping_bag, AppColors.primaryPink),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildAdminStat('Active Fleet', '18 Riders', Icons.two_wheeler, AppColors.accentTeal),
                      const SizedBox(width: 10),
                      _buildAdminStat('Active Vendors', '${restRepo.allRestaurants.length} Stores', Icons.storefront, Colors.amber.shade800),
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

  Widget _buildAdminStat(String title, String val, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 10),
            Text(val, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color)),
            const SizedBox(height: 2),
            Text(title, style: TextStyle(color: AppColors.mutedText, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
