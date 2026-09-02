import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../data/models/order_model.dart';
import '../../../data/repositories/location_repository.dart';
import '../theme.dart';
import 'custom_button.dart';
import 'interactive_gps_map_picker.dart';

class LocationSelectorDialog extends StatefulWidget {
  const LocationSelectorDialog({super.key});

  @override
  State<LocationSelectorDialog> createState() => _LocationSelectorDialogState();
}

class _LocationSelectorDialogState extends State<LocationSelectorDialog> {
  bool _isAddingNew = false;
  String _selectedLabel = 'Home';

  final TextEditingController _fullAddressController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _buildingController = TextEditingController();
  final TextEditingController _instructionsController = TextEditingController();
  final TextEditingController _latController = TextEditingController(text: '31.5204');
  final TextEditingController _lngController = TextEditingController(text: '74.3587');

  @override
  void dispose() {
    _fullAddressController.dispose();
    _areaController.dispose();
    _buildingController.dispose();
    _instructionsController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locationRepo = context.watch<LocationRepository>();
    final active = locationRepo.activeAddress;

    return SafeArea(
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 12,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag Handle
            Center(
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _isAddingNew ? 'Add Custom Location & GPS' : 'Select Delivery Location',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: Icon(_isAddingNew ? Icons.close : Icons.add_location_alt, color: AppColors.primaryPink),
                  onPressed: () => setState(() => _isAddingNew = !_isAddingNew),
                ),
              ],
            ),
            const Divider(height: 20),

            Expanded(
              child: SingleChildScrollView(
                child: _isAddingNew
                    ? _buildAddCustomForm(context, locationRepo)
                    : _buildSavedAddressList(context, locationRepo, active),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedAddressList(BuildContext context, LocationRepository repo, DeliveryAddress active) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Direct Real Map Picker Launch Button
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryPink,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 2,
            ),
            icon: const Icon(Icons.map_rounded, size: 20),
            label: const Text(
              '🗺️ Open Real GPS Map Picker (Tap to Pin)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const InteractiveGpsMapPicker(),
                ),
              );
            },
          ),
        ),

        ...repo.savedAddresses.map((addr) {
          final isSelected = active.id == addr.id;
          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            color: isSelected ? AppColors.primaryPinkLight.withValues(alpha: 0.5) : Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(color: isSelected ? AppColors.primaryPink : Colors.grey.shade200),
            ),
            child: ListTile(
              leading: Icon(
                addr.label == 'Home' ? Icons.home : (addr.label == 'Work' ? Icons.work : Icons.location_on),
                color: isSelected ? AppColors.primaryPink : AppColors.mutedText,
              ),
              title: Row(
                children: [
                  Text(addr.label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(width: 8),
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: AppColors.primaryPink, borderRadius: BorderRadius.circular(4)),
                      child: const Text('ACTIVE', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(addr.fullAddress, style: const TextStyle(fontSize: 12)),
                  Text('GPS: (${addr.latitude.toStringAsFixed(4)}, ${addr.longitude.toStringAsFixed(4)})', style: TextStyle(color: AppColors.accentTeal, fontSize: 10, fontWeight: FontWeight.w600)),
                ],
              ),
              trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primaryPink) : null,
              onTap: () {
                repo.selectAddress(addr);
                Navigator.pop(context);
              },
            ),
          );
        }),
        const SizedBox(height: 12),
        CustomButton(
          text: '+ Add New Custom Address / GPS Pin',
          isOutlined: true,
          onPressed: () => setState(() => _isAddingNew = true),
        ),
      ],
    );
  }

  Widget _buildAddCustomForm(BuildContext context, LocationRepository repo) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tag selector
        const Text('Location Label', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              {'label': 'Home', 'icon': Icons.home_rounded},
              {'label': 'Work', 'icon': Icons.work_rounded},
              {'label': 'Campus', 'icon': Icons.school_rounded},
              {'label': 'Gym', 'icon': Icons.fitness_center_rounded},
              {'label': 'Custom', 'icon': Icons.location_on_rounded},
            ].map((item) {
              final tag = item['label'] as String;
              final icon = item['icon'] as IconData;
              final isSelected = _selectedLabel == tag;
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: FilterChip(
                  showCheckmark: false,
                  avatar: Icon(
                    icon,
                    size: 16,
                    color: isSelected ? Colors.white : AppColors.primaryPink,
                  ),
                  label: Text(
                    tag,
                    style: TextStyle(
                      color: isSelected ? Colors.white : AppColors.darkText,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: AppColors.primaryPink,
                  backgroundColor: AppColors.primaryPinkLight.withValues(alpha: 0.3),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color: isSelected ? AppColors.primaryPink : Colors.grey.shade300,
                      width: 1.2,
                    ),
                  ),
                  onSelected: (_) => setState(() => _selectedLabel = tag),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 14),

        // Full Address Input
        const Text('Street Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 4),
        TextField(
          controller: _fullAddressController,
          decoration: InputDecoration(
            hintText: 'e.g. House #14, St 5, Phase 5 DHA',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
        const SizedBox(height: 14),

        // Area Input
        const Text('Area / City', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 4),
        TextField(
          controller: _areaController,
          decoration: InputDecoration(
            hintText: 'e.g. DHA, Lahore',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
        const SizedBox(height: 14),

        // Custom GPS Coordinates Input (Latitude & Longitude)
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Latitude', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _latController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      hintText: '31.5204',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                  const Text('Longitude', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: _lngController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      hintText: '74.3587',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Delivery Instructions Input
        const Text('Delivery Instructions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
        const SizedBox(height: 4),
        TextField(
          controller: _instructionsController,
          decoration: InputDecoration(
            hintText: 'e.g. Ring doorbell twice, leave with guard',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
        const SizedBox(height: 20),

        // Save & Set Active Location Button
        CustomButton(
          text: 'Save & Set Active Location',
          onPressed: () {
            final fullAddr = _fullAddressController.text.trim().isEmpty ? 'Custom Pinned Location' : _fullAddressController.text.trim();
            final areaStr = _areaController.text.trim().isEmpty ? 'Lahore, Pakistan' : _areaController.text.trim();
            final latVal = double.tryParse(_latController.text.trim()) ?? 31.5204;
            final lngVal = double.tryParse(_lngController.text.trim()) ?? 74.3587;

            repo.addCustomAddress(
              label: _selectedLabel,
              fullAddress: fullAddr,
              area: areaStr,
              instructions: _instructionsController.text.trim().isEmpty ? null : _instructionsController.text.trim(),
              latitude: latVal,
              longitude: lngVal,
            );

            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Set active location to $fullAddr (GPS: $latVal, $lngVal)')),
            );
          },
        ),
      ],
    );
  }
}
