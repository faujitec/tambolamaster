import 'package:flutter/material.dart';
import 'package:tambola_master_house/core/constants/app_constants.dart';

enum NeuStyle { raised, pressed }

class NeuSurface extends StatelessWidget {
  const NeuSurface({
    super.key,
    required this.child,
    this.style = NeuStyle.raised,
    this.borderRadius,
    this.padding,
  });

  final Widget child;
  final NeuStyle style;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final r = borderRadius ?? BorderRadius.circular(AppLayout.neuRadius);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = Theme.of(context).colorScheme.surface;

    final light = BoxShadow(
      color: isDark
          ? Colors.white.withValues(alpha: 0.09)
          : Colors.white.withValues(alpha: 0.95),
      offset: AppLayout.neuLightOffset,
      blurRadius: AppLayout.neuBlur,
    );
    final dark = BoxShadow(
      color: isDark
          ? Colors.black.withValues(alpha: 0.75)
          : AppColors.shadowDark.withValues(alpha: 0.65),
      offset: AppLayout.neuDarkOffset,
      blurRadius: AppLayout.neuBlur,
    );
    final shadows = style == NeuStyle.raised
        ? [light, dark]
        : [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.35)
                  : AppColors.shadowDark.withValues(alpha: 0.25),
              offset: const Offset(-2, -2),
              blurRadius: 6,
            ),
            BoxShadow(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.22)
                  : Colors.white.withValues(alpha: 0.85),
              offset: const Offset(2, 2),
              blurRadius: 6,
            ),
          ];

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: r,
        boxShadow: shadows,
      ),
      child: child,
    );
  }
}

