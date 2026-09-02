import 'package:flutter/material.dart';
import '../theme.dart';

class CustomButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isOutlined;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;
  final double height;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isOutlined = false,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.height = 50,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

class _CustomButtonState extends State<CustomButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.backgroundColor ?? (widget.isOutlined ? Colors.transparent : AppColors.primaryPink);
    final fg = widget.textColor ?? (widget.isOutlined ? AppColors.primaryPink : Colors.white);
    final isEnabled = widget.onPressed != null && !widget.isLoading;

    return AnimatedScale(
      scale: _isPressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: widget.height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: isEnabled ? bg : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(14),
          border: widget.isOutlined
              ? Border.all(color: isEnabled ? AppColors.primaryPink : Colors.grey.shade400, width: 1.5)
              : null,
          boxShadow: (widget.isOutlined || !isEnabled || bg == Colors.transparent)
              ? []
              : [
                  BoxShadow(
                    color: bg.withValues(alpha: _isPressed ? 0.18 : 0.35),
                    blurRadius: _isPressed ? 6 : 14,
                    offset: _isPressed ? const Offset(0, 2) : const Offset(0, 6),
                  ),
                ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            splashColor: widget.isOutlined ? AppColors.primaryPink.withValues(alpha: 0.12) : Colors.white24,
            highlightColor: widget.isOutlined ? AppColors.primaryPink.withValues(alpha: 0.08) : Colors.white10,
            onTapDown: isEnabled ? (_) => setState(() => _isPressed = true) : null,
            onTapUp: isEnabled ? (_) => setState(() => _isPressed = false) : null,
            onTapCancel: isEnabled ? () => setState(() => _isPressed = false) : null,
            onTap: isEnabled ? widget.onPressed : null,
            child: Center(
              child: widget.isLoading
                  ? SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.icon != null) ...[
                          Icon(widget.icon, size: 20, color: fg),
                          const SizedBox(width: 8),
                        ],
                        Text(
                          widget.text,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isEnabled ? fg : Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
