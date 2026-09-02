import 'package:flutter/material.dart';
import '../../../data/models/restaurant_model.dart';
import '../../../data/models/order_model.dart';
import '../../core/theme.dart';
import '../../core/widgets/custom_button.dart';

class ItemCustomizationDialog extends StatefulWidget {
  final MenuItem menuItem;
  final Function(int quantity, List<SelectedOptionInfo> selectedOptions, String? instructions) onAddToCart;

  const ItemCustomizationDialog({
    super.key,
    required this.menuItem,
    required this.onAddToCart,
  });

  @override
  State<ItemCustomizationDialog> createState() => _ItemCustomizationDialogState();
}

class _ItemCustomizationDialogState extends State<ItemCustomizationDialog> {
  int _quantity = 1;
  final Map<String, CustomizationOption> _selectedRadioOptions = {};
  final Map<String, Set<CustomizationOption>> _selectedCheckboxOptions = {};
  final TextEditingController _instructionsController = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Initialize defaults for required option groups
    for (final group in widget.menuItem.optionGroups) {
      if (!group.allowMultiple) {
        final defaultOpt = group.options.firstWhere(
          (o) => o.isDefault,
          orElse: () => group.options.first,
        );
        _selectedRadioOptions[group.id] = defaultOpt;
      } else {
        _selectedCheckboxOptions[group.id] = {};
      }
    }
  }

  double get calculateTotalPrice {
    double base = widget.menuItem.price;

    for (final group in widget.menuItem.optionGroups) {
      if (!group.allowMultiple) {
        final opt = _selectedRadioOptions[group.id];
        if (opt != null) base += opt.price;
      } else {
        final set = _selectedCheckboxOptions[group.id];
        if (set != null) {
          for (final opt in set) {
            base += opt.price;
          }
        }
      }
    }

    return base * _quantity;
  }

  List<SelectedOptionInfo> get compileSelectedOptions {
    final list = <SelectedOptionInfo>[];

    for (final group in widget.menuItem.optionGroups) {
      if (!group.allowMultiple) {
        final opt = _selectedRadioOptions[group.id];
        if (opt != null) {
          list.add(SelectedOptionInfo(groupTitle: group.title, optionName: opt.name, optionPrice: opt.price));
        }
      } else {
        final set = _selectedCheckboxOptions[group.id];
        if (set != null) {
          for (final opt in set) {
            list.add(SelectedOptionInfo(groupTitle: group.title, optionName: opt.name, optionPrice: opt.price));
          }
        }
      }
    }

    return list;
  }

  @override
  void dispose() {
    _instructionsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header Drag Handle & Title
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 8),
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              children: [
                // Item Header Image & Info
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    widget.menuItem.imageUrl,
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(height: 180, color: Colors.grey.shade200, child: const Icon(Icons.fastfood, size: 50)),
                  ),
                ),
                const SizedBox(height: 16),
                Text(widget.menuItem.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(widget.menuItem.description, style: TextStyle(color: AppColors.mutedText, fontSize: 13)),
                const SizedBox(height: 8),
                Text('\$${widget.menuItem.price.toStringAsFixed(2)}', style: const TextStyle(color: AppColors.primaryPink, fontSize: 18, fontWeight: FontWeight.bold)),
                const Divider(height: 32),

                // Option Groups
                ...widget.menuItem.optionGroups.map((group) => _buildOptionGroup(group)),

                // Special Instructions
                const SizedBox(height: 12),
                const Text('Special Instructions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text('Note any allergies or specific preparation requests.', style: TextStyle(color: AppColors.mutedText, fontSize: 12)),
                const SizedBox(height: 10),
                TextField(
                  controller: _instructionsController,
                  decoration: InputDecoration(
                    hintText: 'e.g. Extra sauce, no onions please...',
                    filled: true,
                    fillColor: AppColors.backgroundLight,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // Bottom Action Bar: Quantity & Add Button
          SafeArea(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2))],
              ),
              child: Row(
                children: [
                  // Quantity Counter
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.backgroundLight,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                          icon: const Icon(Icons.remove, size: 18),
                        ),
                        Text('$_quantity', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        IconButton(
                          onPressed: () => setState(() => _quantity++),
                          icon: const Icon(Icons.add, size: 18, color: AppColors.primaryPink),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Add to Cart Button
                  Expanded(
                    child: CustomButton(
                      text: 'Add to Cart • Rs. ${calculateTotalPrice.toStringAsFixed(0)}',
                      onPressed: () {
                        widget.onAddToCart(
                          _quantity,
                          compileSelectedOptions,
                          _instructionsController.text.trim().isEmpty ? null : _instructionsController.text.trim(),
                        );
                        Navigator.pop(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionGroup(OptionGroup group) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(group.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: group.isRequired ? AppColors.primaryPinkLight : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                group.isRequired ? 'REQUIRED' : 'OPTIONAL',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: group.isRequired ? AppColors.primaryPink : Colors.grey.shade600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...group.options.map((opt) {
          if (!group.allowMultiple) {
            return RadioListTile<String>(
              value: opt.id,
              // ignore: deprecated_member_use
              groupValue: _selectedRadioOptions[group.id]?.id,
              activeColor: AppColors.primaryPink,
              title: Text(opt.name, style: const TextStyle(fontSize: 14)),
              secondary: opt.price > 0 ? Text('+Rs. ${opt.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.mutedText)) : null,
              // ignore: deprecated_member_use
              onChanged: (val) {
                setState(() => _selectedRadioOptions[group.id] = opt);
              },
            );
          } else {
            final isChecked = _selectedCheckboxOptions[group.id]?.contains(opt) ?? false;
            return CheckboxListTile(
              value: isChecked,
              activeColor: AppColors.primaryPink,
              title: Text(opt.name, style: const TextStyle(fontSize: 14)),
              secondary: opt.price > 0 ? Text('+Rs. ${opt.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.mutedText)) : null,
              onChanged: (val) {
                setState(() {
                  final set = _selectedCheckboxOptions[group.id] ?? {};
                  if (val == true) {
                    set.add(opt);
                  } else {
                    set.remove(opt);
                  }
                  _selectedCheckboxOptions[group.id] = set;
                });
              },
            );
          }
        }),
        const Divider(height: 24),
      ],
    );
  }
}
