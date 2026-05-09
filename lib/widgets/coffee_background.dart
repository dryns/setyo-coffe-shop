import 'dart:ui';

import 'package:flutter/material.dart';

class CoffeeBackground extends StatelessWidget {
  final Widget child;

  const CoffeeBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFFFFBF4),
                  Color(0xFFF4E6D3),
                  Color(0xFFFFF8E1),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: -70,
          right: -60,
          child: _BlurCircle(
            size: 190,
            color: const Color(0xFF8A5A44).withValues(alpha: 0.16),
          ),
        ),
        Positioned(
          bottom: 90,
          left: -80,
          child: _BlurCircle(
            size: 220,
            color: const Color(0xFFC49A6C).withValues(alpha: 0.16),
          ),
        ),
        Positioned.fill(child: CustomPaint(painter: _BeanPatternPainter())),
        child,
      ],
    );
  }
}

class _BlurCircle extends StatelessWidget {
  final double size;
  final Color color;

  const _BlurCircle({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}

class _BeanPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF6D4C41).withValues(alpha: 0.035)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (var i = 0; i < 14; i++) {
      final dx = (i * 63) % size.width;
      final dy = 40 + (i * 97) % size.height;
      canvas.save();
      canvas.translate(dx, dy);
      canvas.rotate(i * 0.45);
      canvas.drawOval(const Rect.fromLTWH(0, 0, 24, 38), paint);
      canvas.drawArc(
        const Rect.fromLTWH(7, 4, 10, 30),
        -1.2,
        2.4,
        false,
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
