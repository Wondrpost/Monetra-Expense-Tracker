import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/sky_palette.dart';

/// A bottom-curved header with a sky gradient and painted stars.
/// Night: #0B132B -> #1C2541. Day: #0284C7 -> #38BDF8.
class StarryHeader extends StatelessWidget {
  final double height;
  final Widget? child;

  const StarryHeader({super.key, this.height = 240, this.child});

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    return ClipPath(
      clipper: _BottomCurveClipper(),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [p.headerStart, p.headerEnd],
          ),
        ),
        child: CustomPaint(
          painter: _StarsPainter(p.starA, p.starB),
          child: child,
        ),
      ),
    );
  }
}

class _BottomCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - 40)
      ..quadraticBezierTo(
        size.width / 2,
        size.height + 20,
        size.width,
        size.height - 40,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _StarsPainter extends CustomPainter {
  final Color colorA; // white-ish
  final Color colorB; // dim cyan (night) / pale blue (day)

  _StarsPainter(this.colorA, this.colorB);

  @override
  void paint(Canvas canvas, Size size) {
    // New Random with a fixed seed on every paint => stars stay in place.
    final rng = Random(42);
    const starCount = 60;
    for (var i = 0; i < starCount; i++) {
      final dx = rng.nextDouble() * size.width;
      final dy = rng.nextDouble() * size.height * 0.85;
      final radius = rng.nextDouble() * 1.4 + 0.4;
      final useB = rng.nextBool();
      final alpha = rng.nextDouble() * 0.6 + 0.2;
      final paint = Paint()
        ..color = (useB ? colorB : colorA).withValues(alpha: alpha);
      canvas.drawCircle(Offset(dx, dy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StarsPainter old) =>
      old.colorA != colorA || old.colorB != colorB;
}
