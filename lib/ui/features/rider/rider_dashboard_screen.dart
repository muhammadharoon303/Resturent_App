import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../view_models/app_role_view_model.dart';
import '../../core/theme.dart';

class RiderDashboardScreen extends StatefulWidget {
  const RiderDashboardScreen({super.key});

  @override
  State<RiderDashboardScreen> createState() => _RiderDashboardScreenState();
}

class _RiderDashboardScreenState extends State<RiderDashboardScreen> {
  bool _isOnline = true;

  @override
  Widget build(BuildContext context) {
    final orderRepo = context.watch<OrderRepository>();
    final roleVM = context.watch<AppRoleViewModel>();
    final active = orderRepo.activeOrder;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          tooltip: 'Back to Customer App',
          onPressed: () => roleVM.switchRole(AppRole.customer),
        ),
        title: Row(
          children: const [
            Icon(Icons.two_wheeler, color: AppColors.primaryPink),
            SizedBox(width: 8),
            Text('Rider Partner Portal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
        actions: [
          Switch(
            value: _isOnline,
            activeTrackColor: AppColors.accentTeal,
            onChanged: (val) => setState(() => _isOnline = val),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Header Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _isOnline ? AppColors.accentTeal : Colors.grey.shade600,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(_isOnline ? Icons.check_circle : Icons.do_not_disturb_on, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isOnline ? 'You are ONLINE' : 'You are OFFLINE',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          _isOnline ? 'Ready to receive nearby delivery requests' : 'Go online to accept orders',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Daily Rider Earnings Metrics Grid
            const Text('Today\'s Performance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildStatMetric('Earnings Today', 'Rs. 4,500', Icons.payments, AppColors.accentTeal),
                const SizedBox(width: 10),
                _buildStatMetric('Completed Trips', '12', Icons.task_alt, AppColors.primaryPink),
                const SizedBox(width: 10),
                _buildStatMetric('Rider Rating', '4.95 ★', Icons.star, Colors.orange),
              ],
            ),
            const SizedBox(height: 24),

            // Active Assigned Delivery Request Card
            const Text('Current Assigned Order', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            active == null
                ? Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
                    child: const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(
                        child: Text('No active delivery requests right now. Waiting for new customer orders...'),
                      ),
                    ),
                  )
                : Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.primaryPink, width: 1.5)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Order #${active.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: AppColors.primaryPinkLight, borderRadius: BorderRadius.circular(12)),
                                child: Text(active.status.label, style: const TextStyle(color: AppColors.primaryPink, fontWeight: FontWeight.bold, fontSize: 12)),
                              ),
                            ],
                          ),
                          const Divider(height: 24),

                          // Pickup Vendor Info
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.store, color: AppColors.primaryPink),
                            title: Text('Pickup: ${active.restaurantName}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: const Text('Gulberg Commercial Area, Block B'),
                          ),

                          // Drop-off Customer Info
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.location_on, color: AppColors.accentTeal),
                            title: Text('Deliver to: ${active.deliveryAddress.fullAddress}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: Text('Instructions: ${active.deliveryAddress.instructions ?? "None"}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.directions, color: AppColors.primaryPink, size: 28),
                              tooltip: 'Navigate in Google Maps',
                              onPressed: () async {
                                final lat = active.deliveryAddress.latitude;
                                final lng = active.deliveryAddress.longitude;
                                final Uri mapsUrl = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');
                                if (await canLaunchUrl(mapsUrl)) {
                                  await launchUrl(mapsUrl, mode: LaunchMode.externalApplication);
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accentTeal,
                              minimumSize: const Size(double.infinity, 42),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            icon: const Icon(Icons.navigation, color: Colors.white, size: 18),
                            label: const Text('🗺️ Start Voice Navigation in Google Maps', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                            onPressed: () async {
                              final lat = active.deliveryAddress.latitude;
                              final lng = active.deliveryAddress.longitude;
                              final Uri mapsUrl = Uri.parse('https://www.google.com/maps/dir/?api=1&destination=$lat,$lng');
                              if (await canLaunchUrl(mapsUrl)) {
                                await launchUrl(mapsUrl, mode: LaunchMode.externalApplication);
                              }
                            },
                          ),
                          const Divider(height: 24),

                          // Rider Lifecycle Action Control Buttons
                          const Text('Update Delivery Status:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _buildStatusActionBtn(context, orderRepo, active.id, OrderStatus.accepted, 'Accept Order'),
                              _buildStatusActionBtn(context, orderRepo, active.id, OrderStatus.preparing, 'Kitchen Preparing'),
                              _buildStatusActionBtn(context, orderRepo, active.id, OrderStatus.onTheWay, 'Picked Up & On The Way'),
                              _buildStatusActionBtn(context, orderRepo, active.id, OrderStatus.delivered, 'Complete Delivery!'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatMetric(String title, String val, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 8),
            Text(val, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: color)),
            Text(title, style: TextStyle(color: AppColors.mutedText, fontSize: 10)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusActionBtn(BuildContext context, OrderRepository repo, String orderId, OrderStatus status, String label) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.darkText,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      onPressed: () {
        repo.updateStatusFromVendorOrRider(orderId, status);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Updated order status to: ${status.label}')),
        );
      },
      child: Text(label, style: const TextStyle(fontSize: 11)),
    );
  }
}
