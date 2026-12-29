import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/gdg_colors.dart';

enum PillButtonVariant {
  primary, // Google Blue
  success, // Google Green
  warning, // Google Yellow
  danger, // Google Red
  outline,
}

/// Pill-shaped button styled according to Google Material 3 standards with haptic feedback
class GooglePillButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final PillButtonVariant variant;
  final bool isLoading;
  final double? width;

  const GooglePillButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.variant = PillButtonVariant.primary,
    this.isLoading = false,
    this.width,
  });

  void _handlePress() {
    if (onPressed == null || isLoading) return;
    HapticFeedback.lightImpact();
    onPressed!();
  }

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color foregroundColor;
    BorderSide borderSide = BorderSide.none;

    switch (variant) {
      case PillButtonVariant.primary:
        backgroundColor = GDGColors.googleBlue;
        foregroundColor = Colors.white;
        break;
      case PillButtonVariant.success:
        backgroundColor = GDGColors.googleGreen;
        foregroundColor = Colors.white;
        break;
      case PillButtonVariant.warning:
        backgroundColor = GDGColors.googleYellow;
        foregroundColor = Colors.black87;
        break;
      case PillButtonVariant.danger:
        backgroundColor = GDGColors.googleRed;
        foregroundColor = Colors.white;
        break;
      case PillButtonVariant.outline:
        backgroundColor = Colors.transparent;
        foregroundColor = GDGColors.textPrimaryLight;
        borderSide =
            const BorderSide(color: GDGColors.surfaceBorderLight, width: 1.5);
        break;
    }

    return SizedBox(
      width: width,
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed != null && !isLoading ? _handlePress : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          elevation: variant == PillButtonVariant.outline ? 0 : 2,
          shadowColor: backgroundColor.withValues(alpha: 0.35),
          shape: const StadiumBorder(),
          side: borderSide,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
        child: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 20, color: foregroundColor),
                    const SizedBox(width: 8),
                  ],
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: foregroundColor,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
