import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../core/theme.dart';
import 'order_tracking_screen.dart';

class OrdersHistoryScreen extends StatelessWidget {
  const OrdersHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderRepo = context.watch<OrderRepository>();
    final active = orderRepo.activeOrder;
    final past = orderRepo.pastOrders;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Orders', style: TextStyle(fontWeight: FontWeight.bold)),
          bottom: const TabBar(
            labelColor: AppColors.primaryPink,
            indicatorColor: AppColors.primaryPink,
            tabs: [
              Tab(text: 'Active Order'),
              Tab(text: 'Order History'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Active Order Tab
            active == null || active.status == OrderStatus.delivered
                ? _buildEmptyState('No active orders right now', 'Place an order to see live real-time GPS tracking.')
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: _buildOrderCard(context, active, isActive: true),
                  ),

            // History Tab
            past.isEmpty
                ? _buildEmptyState('No past orders yet', 'Your completed food deliveries will show up here.')
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: past.length,
                    itemBuilder: (context, index) {
                      return _buildOrderCard(context, past[index], isActive: false);
                    },
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.receipt_long, size: 80, color: AppColors.mutedText),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: AppColors.mutedText)),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Order order, {required bool isActive}) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: isActive ? AppColors.primaryPink : Colors.grey.shade200, width: isActive ? 1.5 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    order.restaurantImageUrl,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(width: 48, height: 48, color: Colors.grey.shade200),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.restaurantName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text('Order #${order.orderNumber}', style: TextStyle(color: AppColors.mutedText, fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.primaryPinkLight : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status.label,
                    style: TextStyle(
                      color: isActive ? AppColors.primaryPink : AppColors.darkText,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Text(
              order.items.map((i) => '${i.quantity}x ${i.menuItem.name}').join(', '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Rs. ${order.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryPink)),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => OrderTrackingScreen(order: order)),
                    );
                  },
                  child: Text(isActive ? 'Track Live Map' : 'View Order Details'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
