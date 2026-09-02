import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/location_repository.dart';
import '../../../data/services/mock_data_service.dart';
import '../../view_models/cart_view_model.dart';
import '../../core/theme.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/location_selector_dialog.dart';
import 'order_tracking_screen.dart';

class CartCheckoutScreen extends StatefulWidget {
  const CartCheckoutScreen({super.key});

  @override
  State<CartCheckoutScreen> createState() => _CartCheckoutScreenState();
}

class _CartCheckoutScreenState extends State<CartCheckoutScreen> {
  final TextEditingController _voucherController = TextEditingController();
  PaymentMethod _selectedPayment = MockDataService.paymentMethods.first;

  @override
  void dispose() {
    _voucherController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartVM = context.watch<CartViewModel>();
    final orderRepo = context.read<OrderRepository>();
    final locationRepo = context.watch<LocationRepository>();
    final activeAddress = locationRepo.activeAddress;

    if (cartVM.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Cart')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shopping_bag_outlined, size: 80, color: AppColors.mutedText),
              const SizedBox(height: 16),
              const Text('Your cart is empty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Explore delicious food from nearby restaurants', style: TextStyle(color: AppColors.mutedText)),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Browse Restaurants'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Checkout', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text(cartVM.currentRestaurantName ?? '', style: TextStyle(color: AppColors.mutedText, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => cartVM.clearCart(),
            child: const Text('Clear', style: TextStyle(color: AppColors.primaryPink)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Order Items List Card
            const Text('Order Summary', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.shade200),
              ),
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                itemCount: cartVM.items.length,
                separatorBuilder: (_, _) => const Divider(height: 20),
                itemBuilder: (context, index) {
                  final item = cartVM.items[index];
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Quantity controls
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.backgroundLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () => cartVM.updateQuantity(item.id, -1),
                              child: const Padding(
                                padding: EdgeInsets.all(4.0),
                                child: Icon(Icons.remove, size: 16),
                              ),
                            ),
                            Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                            InkWell(
                              onTap: () => cartVM.updateQuantity(item.id, 1),
                              child: const Padding(
                                padding: EdgeInsets.all(4.0),
                                child: Icon(Icons.add, size: 16, color: AppColors.primaryPink),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.menuItem.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            if (item.selectedOptions.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 2.0),
                                child: Text(
                                  item.selectedOptions.map((o) => '${o.groupTitle}: ${o.optionName}').join(', '),
                                  style: TextStyle(color: AppColors.mutedText, fontSize: 11),
                                ),
                              ),
                            if (item.specialInstructions != null)
                              Text('Note: ${item.specialInstructions}', style: const TextStyle(color: AppColors.accentTeal, fontSize: 11, fontStyle: FontStyle.italic)),
                          ],
                        ),
                      ),
                      Text('Rs. ${item.itemTotal.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 20),

            // 2. Voucher & Promo Section
            const Text('Voucher & Promo Code', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _voucherController,
                    decoration: InputDecoration(
                      hintText: 'Enter code e.g. PANDA50',
                      errorText: cartVM.voucherError,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    if (_voucherController.text.isNotEmpty) {
                      cartVM.applyVoucherCode(_voucherController.text);
                    }
                  },
                  child: const Text('Apply'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Quick Code Pills
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: MockDataService.sampleVouchers.map((v) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: ActionChip(
                      label: Text(v.code),
                      backgroundColor: cartVM.appliedVoucher?.code == v.code ? AppColors.primaryPinkLight : Colors.grey.shade100,
                      labelStyle: TextStyle(
                        color: cartVM.appliedVoucher?.code == v.code ? AppColors.primaryPink : AppColors.darkText,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                      onPressed: () {
                        _voucherController.text = v.code;
                        cartVM.applyVoucherCode(v.code);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),

            // 3. Delivery Address Selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Delivery Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                TextButton.icon(
                  icon: const Icon(Icons.edit_location_alt, size: 16, color: AppColors.primaryPink),
                  label: const Text('Customize', style: TextStyle(color: AppColors.primaryPink)),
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
            const SizedBox(height: 10),
            ...locationRepo.savedAddresses.map((addr) {
              final isSelected = activeAddress.id == addr.id;
              return Card(
                elevation: 0,
                color: isSelected ? AppColors.primaryPinkLight.withValues(alpha: 0.4) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: isSelected ? AppColors.primaryPink : Colors.grey.shade200),
                ),
                child: ListTile(
                  leading: Icon(
                    addr.label == 'Home' ? Icons.home : (addr.label == 'Work' ? Icons.work : Icons.location_on),
                    color: isSelected ? AppColors.primaryPink : AppColors.mutedText,
                  ),
                  title: Text(addr.fullAddress, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text('${addr.area} • GPS: (${addr.latitude.toStringAsFixed(3)}, ${addr.longitude.toStringAsFixed(3)})', style: const TextStyle(fontSize: 12)),
                  trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primaryPink) : null,
                  onTap: () => locationRepo.selectAddress(addr),
                ),
              );
            }),
            const SizedBox(height: 20),

            // 4. Driver Tip Selector
            const Text('Rider Tip', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text('100% of the tip goes directly to your delivery partner.', style: TextStyle(color: AppColors.mutedText, fontSize: 12)),
            const SizedBox(height: 10),
            Row(
              children: [0.0, 50.0, 100.0, 200.0].map((tip) {
                final isSelected = cartVM.tipAmount == tip;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4.0),
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: isSelected ? AppColors.primaryPink : Colors.white,
                        foregroundColor: isSelected ? Colors.white : AppColors.darkText,
                        side: BorderSide(color: isSelected ? AppColors.primaryPink : Colors.grey.shade300),
                      ),
                      onPressed: () => cartVM.setTip(tip),
                      child: Text(tip == 0.0 ? 'None' : 'Rs. ${tip.toInt()}'),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),

            // 5. Payment Method Selector
            const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            ...MockDataService.paymentMethods.map((pay) {
              final isSelected = _selectedPayment.id == pay.id;
              return Card(
                elevation: 0,
                color: isSelected ? AppColors.primaryPinkLight.withValues(alpha: 0.4) : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: isSelected ? AppColors.primaryPink : Colors.grey.shade200),
                ),
                child: ListTile(
                  leading: Icon(
                    pay.type == PaymentMethodType.pandaPay ? Icons.account_balance_wallet : (pay.type == PaymentMethodType.cashOnDelivery ? Icons.payments : Icons.credit_card),
                    color: isSelected ? AppColors.primaryPink : AppColors.mutedText,
                  ),
                  title: Text(pay.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  subtitle: Text(pay.subtitle, style: const TextStyle(fontSize: 12)),
                  trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primaryPink) : null,
                  onTap: () => setState(() => _selectedPayment = pay),
                ),
              );
            }),
            const SizedBox(height: 20),

            // 6. Detailed Price Calculation Card
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildSummaryRow('Subtotal', 'Rs. ${cartVM.subtotal.toStringAsFixed(0)}'),
                    _buildSummaryRow('Standard Delivery Fee', 'Rs. ${cartVM.deliveryFee.toStringAsFixed(0)}'),
                    if (cartVM.tipAmount > 0)
                      _buildSummaryRow('Rider Tip', 'Rs. ${cartVM.tipAmount.toStringAsFixed(0)}'),
                    if (cartVM.discount > 0)
                      _buildSummaryRow('Voucher Discount', '-Rs. ${cartVM.discount.toStringAsFixed(0)}', color: AppColors.accentTeal),
                    const Divider(height: 24),
                    _buildSummaryRow('Total (Incl. Taxes)', 'Rs. ${cartVM.totalAmount.toStringAsFixed(0)}', isBold: true, fontSize: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),

      // Floating Place Order Bar
      bottomSheet: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -4))],
          ),
          child: CustomButton(
            text: 'Place Order • Rs. ${cartVM.totalAmount.toStringAsFixed(0)}',
            onPressed: !cartVM.meetsMinOrder
                ? null
                : () {
                    final createdOrder = orderRepo.placeOrder(
                      restaurantId: cartVM.currentRestaurantId!,
                      restaurantName: cartVM.currentRestaurantName!,
                      restaurantImageUrl: cartVM.currentRestaurantImageUrl!,
                      items: List.from(cartVM.items),
                      subtotal: cartVM.subtotal,
                      deliveryFee: cartVM.deliveryFee,
                      tip: cartVM.tipAmount,
                      discount: cartVM.discount,
                      totalAmount: cartVM.totalAmount,
                      deliveryAddress: activeAddress,
                      paymentMethod: _selectedPayment,
                      voucher: cartVM.appliedVoucher,
                    );

                    cartVM.clearCart();

                    // Navigate to Live Order Tracking Screen
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderTrackingScreen(order: createdOrder),
                      ),
                      (route) => route.isFirst,
                    );
                  },
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String val, {bool isBold = false, double fontSize = 14, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: fontSize, color: color)),
          Text(val, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.w600, fontSize: fontSize, color: color ?? AppColors.darkText)),
        ],
      ),
    );
  }
}
