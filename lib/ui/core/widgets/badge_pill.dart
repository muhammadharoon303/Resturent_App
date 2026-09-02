import 'package:flutter/material.dart';
import '../theme.dart';

class BadgePill extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color backgroundColor;
  final Color textColor;
  final double fontSize;

  const BadgePill({
    super.key,
    required this.text,
    this.icon,
    this.backgroundColor = AppColors.primaryPink,
    this.textColor = Colors.white,
    this.fontSize = 11,
  });

  factory BadgePill.deal(String text) {
    return BadgePill(
      text: text,
      icon: Icons.local_offer,
      backgroundColor: AppColors.primaryPink,
      textColor: Colors.white,
    );
  }

  factory BadgePill.freeDelivery() {
    return const BadgePill(
      text: 'Free Delivery',
      icon: Icons.two_wheeler,
      backgroundColor: AppColors.accentTeal,
      textColor: Colors.white,
    );
  }

  factory BadgePill.rating(double rating, {int? count}) {
    final textStr = count != null ? '${rating.toStringAsFixed(1)} ★ ($count+)' : '${rating.toStringAsFixed(1)} ★';
    return BadgePill(
      text: textStr,
      backgroundColor: const Color(0xFFFFF8E1),
      textColor: const Color(0xFFF57F17),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
