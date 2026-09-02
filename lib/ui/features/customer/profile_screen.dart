import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/repositories/order_repository.dart';
import '../../../data/repositories/location_repository.dart';
import '../../../data/services/mock_data_service.dart';
import '../../../data/services/firebase_auth_service.dart';
import '../../view_models/app_role_view_model.dart';
import '../../core/theme.dart';
import '../../core/widgets/location_selector_dialog.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orderRepo = context.watch<OrderRepository>();
    final roleVM = context.watch<AppRoleViewModel>();
    final locationRepo = context.watch<LocationRepository>();
    final activeAddress = locationRepo.activeAddress;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile & Wallet', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User Header Profile Card
            Builder(
              builder: (context) {
                final authService = context.watch<FirebaseAuthService>();
                final email = authService.loggedInUserEmail ?? authService.currentUser?.email ?? 'haroon@example.com';
                final name = authService.loggedInUserName ?? email.split('@').first;

                return Row(
                  children: [
                    const CircleAvatar(
                      radius: 36,
                      backgroundImage: NetworkImage('https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200'),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(email, style: const TextStyle(color: AppColors.mutedText, fontSize: 13, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // PandaPay Wallet Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryPink, Color(0xFFAD1457)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('QuickGo Pay Wallet', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                      Icon(Icons.account_balance_wallet, color: Colors.white, size: 24),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Rs. ${orderRepo.pandaPayBalance.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryPink,
                        ),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Top Up Rs. 1000'),
                        onPressed: () {
                          orderRepo.topUpPandaPay(1000.0);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Added Rs. 1000 to PandaPay Wallet!')),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Switch Operational App Mode Card
            const Text('App Mode Switcher', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            Text('Switch experience between Customer, Delivery Rider, Vendor, and Admin Console.', style: TextStyle(color: AppColors.mutedText, fontSize: 12)),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildRoleButton(context, roleVM, AppRole.customer, 'Customer', Icons.person),
                const SizedBox(width: 6),
                _buildRoleButton(context, roleVM, AppRole.rider, 'Rider', Icons.two_wheeler),
                const SizedBox(width: 6),
                _buildRoleButton(context, roleVM, AppRole.vendor, 'Vendor', Icons.storefront),
                const SizedBox(width: 6),
                _buildRoleButton(context, roleVM, AppRole.admin, 'Admin', Icons.admin_panel_settings),
              ],
            ),
            const SizedBox(height: 24),

            // Vouchers & Offers Section
            const Text('My Promo Vouchers', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            ...MockDataService.sampleVouchers.map((v) {
              return Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.primaryPinkLight, borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.local_offer, color: AppColors.primaryPink),
                  ),
                  title: Text(v.code, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  subtitle: Text(v.description, style: const TextStyle(fontSize: 12)),
                ),
              );
            }),
            const SizedBox(height: 24),

            // Saved Addresses & Custom GPS Locations
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Saved Addresses & Custom GPS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                IconButton(
                  icon: const Icon(Icons.add_location_alt, color: AppColors.primaryPink),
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
                  subtitle: Text('${addr.area} • GPS: (${addr.latitude.toStringAsFixed(4)}, ${addr.longitude.toStringAsFixed(4)})', style: const TextStyle(fontSize: 12)),
                  trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primaryPink) : null,
                  onTap: () => locationRepo.selectAddress(addr),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRoleButton(BuildContext context, AppRoleViewModel vm, AppRole role, String label, IconData icon) {
    final isSelected = vm.currentRole == role;
    return Expanded(
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: isSelected ? AppColors.primaryPink : Colors.white,
          foregroundColor: isSelected ? Colors.white : AppColors.darkText,
          side: BorderSide(color: isSelected ? AppColors.primaryPink : Colors.grey.shade300),
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onPressed: () => vm.switchRole(role),
        child: Column(
          children: [
            Icon(icon, size: 20),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
