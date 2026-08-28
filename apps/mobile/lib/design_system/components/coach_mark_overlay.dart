import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_radius.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

class CoachMarkStep {
  final String title;
  final String description;
  final GlobalKey targetKey;

  const CoachMarkStep({
    required this.title,
    required this.description,
    required this.targetKey,
  });
}

class CoachMarkOverlay extends StatefulWidget {
  final List<CoachMarkStep> steps;
  final VoidCallback? onComplete;

  const CoachMarkOverlay({
    super.key,
    required this.steps,
    this.onComplete,
  });

  @override
  State<CoachMarkOverlay> createState() => _CoachMarkOverlayState();
}

class _CoachMarkOverlayState extends State<CoachMarkOverlay> {
  int _index = 0;

  void _next() {
    if (_index < widget.steps.length - 1) {
      setState(() => _index++);
    } else {
      widget.onComplete?.call();
    }
  }

  void _skip() {
    widget.onComplete?.call();
  }

  @override
  Widget build(BuildContext context) {
    final step = widget.steps[_index];

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Container(
              color: AppColors.backgroundBase.withValues(alpha: 0.7),
            ),
          ),
        ),
        // Semplice allineamento centrale: un overlay evoluto richiederebbe
        // di calcolare la posizione del target tramite RenderBox.
        Positioned.fill(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.backgroundSurfaceElevated,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(color: AppColors.borderBrand),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          step.title,
                          style: AppTypography.title,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          step.description,
                          style: AppTypography.body,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TextButton(
                              onPressed: _skip,
                              child: Text(
                                'Salta',
                                style: AppTypography.body.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: _next,
                              child: Text(
                                _index == widget.steps.length - 1
                                    ? 'Fatto'
                                    : 'Avanti',
                                style: AppTypography.bodyStrong.copyWith(
                                  color: AppColors.brandPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
