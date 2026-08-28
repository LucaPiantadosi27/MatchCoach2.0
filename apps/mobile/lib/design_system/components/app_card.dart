import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';

enum AppCardElevation { low, high }
enum AppCardShape { rounded, cut }

class AppCard extends StatelessWidget {
  final Widget child;
  final AppCardElevation elevation;
  final AppCardShape shape;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  const AppCard({
    super.key,
    required this.child,
    this.elevation = AppCardElevation.low,
    this.shape = AppCardShape.rounded,
    this.onTap,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final bg = elevation == AppCardElevation.high
        ? AppColors.backgroundSurfaceElevated
        : AppColors.backgroundSurface;

    final radius = shape == AppCardShape.cut
        ? const BorderRadius.only(
            topLeft: Radius.zero,
            topRight: Radius.circular(AppRadius.cut),
            bottomRight: Radius.circular(AppRadius.cut),
            bottomLeft: Radius.circular(AppRadius.cut),
          )
        : BorderRadius.circular(AppRadius.lg);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: Border.all(color: AppColors.borderSubtle),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(
                  padding: padding ?? const EdgeInsets.all(AppSpacing.md),
                  child: child,
                ),
              )
            : Padding(
                padding: padding ?? const EdgeInsets.all(AppSpacing.md),
                child: child,
              ),
      ),
    );
  }
}
