import 'package:flutter/material.dart';

class DamascusPatternPainter extends CustomPainter {
  final Color color;
  final double opacity;

  DamascusPatternPainter({
    this.color = const Color(0xFFd4af37),
    this.opacity = 0.25, // كما في البرومبت 25%
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..strokeWidth = 3.0 // كما في البرومبت 3px
      ..style = PaintingStyle.stroke;

    // 1. الطبقة القطرية (45 درجة)
    const double spacing45 = 15.0; // كما في البرومبت 15px
    for (double i = -size.height; i < size.width; i += spacing45) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i + size.height, size.height),
        paint,
      );
    }

    // 2. الطبقة المعاكسة (-45 درجة)
    const double spacingMinus45 = 25.0; // كما في البرومبت 25px
    for (double i = 0; i < size.width + size.height; i += spacingMinus45) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i - size.height, size.height),
        paint,
      );
    }

    // 3. طبقة النقاط (Radial Gradient)
    final dotPaint = Paint()
      ..color = color.withOpacity(opacity * 1.2)
      ..style = PaintingStyle.fill;

    const double dotSpacing = 40.0; // كما في البرومبت 40x40px
    for (double x = 0; x < size.width; x += dotSpacing) {
      for (double y = 0; y < size.height; y += dotSpacing) {
        canvas.drawCircle(Offset(x, y), 0.75, dotPaint); // قطر 1.5px يعني نصف قطر 0.75
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DamascusPatternBackground extends StatelessWidget {
  final Widget child;
  final Color? backgroundColor;
  final double borderRadius;

  const DamascusPatternBackground({
    super.key,
    required this.child,
    this.backgroundColor,
    this.borderRadius = 24.0, // كما في البرومبت Radius: 24px
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? const Color(0xFFf0f4f3), // Surface color من البرومبت
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: DamascusPatternPainter(),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
