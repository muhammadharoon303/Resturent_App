import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/order_repository.dart';
import '../../view_models/app_role_view_model.dart';
import '../../core/theme.dart';
import 'home_screen.dart';
import 'pandamart_screen.dart';
import 'orders_history_screen.dart';
import 'profile_screen.dart';
import 'order_tracking_screen.dart';
import '../rider/rider_dashboard_screen.dart';
import '../vendor/vendor_dashboard_screen.dart';
import '../admin/admin_dashboard_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  final List<Widget> _customerPages = const [
    HomeScreen(),
    PandamartScreen(),
    OrdersHistoryScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final roleVM = context.watch<AppRoleViewModel>();
    final orderRepo = context.watch<OrderRepository>();
    final activeOrder = orderRepo.activeOrder;

    // Switch view based on active role
    if (roleVM.isRider) {
      return const RiderDashboardScreen();
    } else if (roleVM.isVendor) {
      return const VendorDashboardScreen();
    } else if (roleVM.isAdmin) {
      return const AdminDashboardScreen();
    }

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: _currentIndex,
            children: _customerPages,
          ),

          // Active Order Floating Status Pill Bar (with safe bottom margin above bottom nav)
          if (activeOrder != null && activeOrder.status != OrderStatus.delivered)
            Positioned(
              left: 16,
              right: 16,
              bottom: 8,
              child: SafeArea(
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(16),
                  color: AppColors.primaryPink,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderTrackingScreen(order: activeOrder),
                        ),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      child: Row(
                        children: [
                          const Icon(Icons.delivery_dining, color: Colors.white, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  activeOrder.status.label,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                Text(
                                  '${activeOrder.restaurantName} • ETA ${activeOrder.estDeliveryMinutes} min',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                          const Text(
                            'Track Map >',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: AppColors.primaryPink,
        unselectedItemColor: AppColors.mutedText,
        type: BottomNavigationBarType.fixed,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.fastfood_outlined), activeIcon: Icon(Icons.fastfood), label: 'Food'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_basket_outlined), activeIcon: Icon(Icons.shopping_basket), label: 'pandamart'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long_outlined), activeIcon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}
