import 'dart:ui';
import 'package:flutter/material.dart';

/// A frosted "liquid glass" surface: backdrop blur, a light gradient fill,
/// a specular edge highlight that is brightest on opposite corners, and a
/// soft shadow that only falls *outside* the shape (so it doesn't muddy the
/// glass itself).
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 32,
    this.padding,
    this.blur = 22,
    this.fillOpacity = 0.58,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blur;
  final double fillOpacity;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    return CustomPaint(
      painter: _OuterShadowPainter(radius),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: CustomPaint(
            foregroundPainter: _EdgePainter(radius),
            child: Container(
              padding: padding,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withValues(alpha: fillOpacity + 0.12),
                    Colors.white.withValues(alpha: fillOpacity - 0.18),
                  ],
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _OuterShadowPainter extends CustomPainter {
  _OuterShadowPainter(this.radius);
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = radius.toRRect(Offset.zero & size);
    canvas.save();
    // Clip away the inside of the shape so the shadow only shows around it.
    canvas.clipPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(-80, -80, size.width + 160, size.height + 160)),
        Path()..addRRect(rrect),
      ),
    );
    canvas.drawRRect(
      rrect.shift(const Offset(0, 8)),
      Paint()
        ..color = const Color(0x24000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_OuterShadowPainter old) => old.radius != radius;
}

class _EdgePainter extends CustomPainter {
  _EdgePainter(this.radius);
  final BorderRadius radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = radius.toRRect(rect).deflate(0.6);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Colors.white.withValues(alpha: 0.95),
          Colors.white.withValues(alpha: 0.12),
          Colors.white.withValues(alpha: 0.12),
          Colors.white.withValues(alpha: 0.70),
        ],
        stops: const [0.0, 0.35, 0.65, 1.0],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);

    // Faint hairline on the outside edge for definition on light backgrounds.
    canvas.drawRRect(
      radius.toRRect(rect).deflate(0.25),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5
        ..color = const Color(0x14000000),
    );
  }

  @override
  bool shouldRepaint(_EdgePainter old) => old.radius != radius;
}
