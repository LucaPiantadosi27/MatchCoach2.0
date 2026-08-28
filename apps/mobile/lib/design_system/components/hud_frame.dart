import 'package:flutter/material.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_motion.dart';

class HudFrame extends StatefulWidget {
  final Widget child;
  final bool isLoading;
  final bool showGlow;
  final EdgeInsetsGeometry padding;

  const HudFrame({
    super.key,
    required this.child,
    this.isLoading = false,
    this.showGlow = false,
    this.padding = const EdgeInsets.all(AppSpacing.md),
  });

  @override
  State<HudFrame> createState() => _HudFrameState();
}

class _HudFrameState extends State<HudFrame> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppMotion.scanline,
      vsync: this,
    );
    if (widget.isLoading) _controller.repeat();
  }

  @override
  void didUpdateWidget(covariant HudFrame oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isLoading && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: widget.padding,
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface,
        border: Border.all(color: AppColors.borderBrand, width: 1),
        boxShadow: widget.showGlow ? [
          const BoxShadow(
            color: AppColors.glowBrand,
            blurRadius: 16,
            spreadRadius: 0,
          ),
        ] : null,
      ),
      child: ClipRRect(
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _HudBracketPainter(),
              child: widget.child,
            ),
            if (widget.isLoading)
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final y = _controller.value;
                  return Align(
                    alignment: Alignment(0, -1 + y * 2),
                    child: Container(
                      height: 2,
                      color: AppColors.brandPrimary,
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _HudBracketPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.brandPrimary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    const length = 12.0;
    const inset = 0.0;

    // top-left
    canvas.drawLine(Offset(inset, 0), Offset(inset + length, 0), paint);
    canvas.drawLine(Offset(0, inset), Offset(0, inset + length), paint);

    // top-right
    canvas.drawLine(Offset(size.width - length, 0), Offset(size.width, 0), paint);
    canvas.drawLine(Offset(size.width, inset), Offset(size.width, inset + length), paint);

    // bottom-left
    canvas.drawLine(Offset(inset, size.height), Offset(inset + length, size.height), paint);
    canvas.drawLine(Offset(0, size.height - length), Offset(0, size.height), paint);

    // bottom-right
    canvas.drawLine(Offset(size.width - length, size.height), Offset(size.width, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height - length), Offset(size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
