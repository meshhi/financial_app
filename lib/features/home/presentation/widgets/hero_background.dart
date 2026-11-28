import 'package:material_ui/material_ui.dart';

import '../../../../design_system/tokens/app_colors.dart';

/// Многослойный фон Hero: градиент, световые пятна и диагональные полосы.
class HeroBackground extends StatelessWidget {
  const HeroBackground({
    super.key,
    this.progress = 0,
    this.parallax = Offset.zero,
  });

  final double progress;
  final Offset parallax;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isDark = colors.isDark;
    final blobAlpha = isDark ? 0.09 : 0.16;
    final shiftX = (progress - 0.5) * 26 + parallax.dx * 12;
    final shiftY = (progress - 0.5) * 18 + parallax.dy * 10;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.heroStart, colors.heroMiddle, colors.heroEnd],
          stops: const [0, 0.52, 1],
        ),
      ),
      child: ClipRect(
        child: Stack(
          children: [
            Positioned(
              left: -70 + shiftX,
              top: 18 + shiftY,
              width: 250,
              height: 250,
              child: _Blob(
                color: colors.onPrimary.withValues(alpha: blobAlpha),
              ),
            ),
            Positioned(
              right: -80 - shiftX * 0.6,
              top: -40 - shiftY * 0.5,
              width: 260,
              height: 260,
              child: _Blob(
                color: colors.primaryLight.withValues(
                  alpha: isDark ? 0.08 : 0.2,
                ),
              ),
            ),
            Positioned(
              right: 20,
              bottom: -110 + shiftY,
              width: 220,
              height: 220,
              child: _Blob(
                color: colors.onPrimary.withValues(alpha: isDark ? 0.04 : 0.08),
              ),
            ),
            Positioned.fill(
              child: CustomPaint(
                painter: _StripePainter(
                  offset: shiftX,
                  color: colors.onPrimary.withValues(
                    alpha: isDark ? 0.025 : 0.05,
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      colors.heroEnd.withValues(alpha: isDark ? 0.55 : 0.32),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
      ),
    );
  }
}

class _StripePainter extends CustomPainter {
  _StripePainter({required this.offset, required this.color});

  final double offset;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-0.62);
    const stripeWidth = 24.0;
    const gap = 58.0;
    final total = size.longestSide * 1.6;
    for (var x = -total / 2 + offset; x < total / 2; x += gap) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, -total / 2, stripeWidth, total),
          const Radius.circular(12),
        ),
        paint,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StripePainter oldDelegate) =>
      oldDelegate.offset != offset || oldDelegate.color != color;
}
