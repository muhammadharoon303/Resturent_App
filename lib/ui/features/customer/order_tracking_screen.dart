import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../core/theme.dart';
import '../../core/widgets/interactive_map_widget.dart';

class OrderTrackingScreen extends StatelessWidget {
  final Order order;

  const OrderTrackingScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final orderRepo = context.watch<OrderRepository>();
    final active = orderRepo.activeOrder ?? order;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Track Order #${active.orderNumber}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(active.restaurantName, style: TextStyle(color: AppColors.mutedText, fontSize: 12)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Interactive GPS Vector Map Widget
            InteractiveMapWidget(
              riderLat: active.riderLat,
              riderLng: active.riderLng,
              statusText: active.status.label,
              estTimeText: active.status == OrderStatus.delivered ? 'Delivered' : '${active.estDeliveryMinutes} mins',
            ),
            const SizedBox(height: 20),

            // Step Progress Indicator Card
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      active.status.description,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.primaryPink),
                    ),
                    const SizedBox(height: 16),
                    _buildStepProgress(active.status.stepIndex),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Rider Contact Info Card
            if (active.status == OrderStatus.onTheWay || active.status == OrderStatus.preparing)
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundImage: NetworkImage(active.riderAvatarUrl),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(active.riderName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            Text(active.vehicleNumber, style: TextStyle(color: AppColors.mutedText, fontSize: 12)),
                          ],
                        ),
                      ),
                      IconButton(
                        style: IconButton.styleFrom(backgroundColor: AppColors.primaryPinkLight),
                        icon: const Icon(Icons.phone, color: AppColors.primaryPink),
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Calling rider at ${active.riderPhone}...')),
                          );
                        },
                      ),
                      const SizedBox(width: 6),
                      IconButton(
                        style: IconButton.styleFrom(backgroundColor: AppColors.primaryPinkLight),
                        icon: const Icon(Icons.message, color: AppColors.primaryPink),
                        onPressed: () {
                          _showChatDialog(context, active.riderName);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Delivery Details Accordion
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: ExpansionTile(
                initiallyExpanded: true,
                title: const Text('Delivery Details', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: AppColors.primaryPink, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                active.deliveryAddress.fullAddress,
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        ...active.items.map((item) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${item.quantity}x ${item.menuItem.name}', style: const TextStyle(fontSize: 13)),
                                Text('Rs. ${item.itemTotal.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              ],
                            ),
                          );
                        }),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total Paid', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('Rs. ${active.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryPink)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepProgress(int currentStep) {
    final steps = ['Placed', 'Accepted', 'Preparing', 'On Way', 'Delivered'];

    return Row(
      children: List.generate(steps.length, (index) {
        final isPassed = index <= currentStep;
        final isCurrent = index == currentStep;

        return Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 4,
                      color: index == 0 ? Colors.transparent : (index <= currentStep ? AppColors.primaryPink : Colors.grey.shade300),
                    ),
                  ),
                  Container(
                    width: isCurrent ? 24 : 16,
                    height: isCurrent ? 24 : 16,
                    decoration: BoxDecoration(
                      color: isPassed ? AppColors.primaryPink : Colors.grey.shade300,
                      shape: BoxShape.circle,
                      border: isCurrent ? Border.all(color: Colors.white, width: 3) : null,
                      boxShadow: isCurrent ? [const BoxShadow(color: Colors.black26, blurRadius: 4)] : null,
                    ),
                    child: isPassed
                        ? const Icon(Icons.check, size: 12, color: Colors.white)
                        : null,
                  ),
                  Expanded(
                    child: Container(
                      height: 4,
                      color: index == steps.length - 1 ? Colors.transparent : (index < currentStep ? AppColors.primaryPink : Colors.grey.shade300),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  steps[index],
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    color: isPassed ? AppColors.primaryPink : AppColors.mutedText,
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  void _showChatDialog(BuildContext context, String riderName) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Message $riderName', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                hintText: 'Type your message (e.g. Please leave at front gate)...',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Message sent to rider!')),
                );
              },
              child: const Text('Send Message'),
            ),
          ],
        ),
      ),
    );
  }
}
