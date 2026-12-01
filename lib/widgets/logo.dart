import 'package:flutter/material.dart';

import '../theme.dart';

/// The Cliniqo mark and name.
class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ExcludeSemantics(
          child: CustomPaint(size: Size.square(38), painter: _MarkPainter()),
        ),
        SizedBox(width: 10),
        Text(
          'Cliniqo',
          style: TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    // Same shape as the SVG in the web app, drawn on a 40 x 40 grid.
    canvas.scale(size.width / 40);
    final paint = Paint()..color = AppColors.ink;
    final ring = Path()
      ..moveTo(20, 3)
      ..arcToPoint(
        const Offset(37, 20),
        radius: const Radius.circular(17),
        largeArc: true,
        clockwise: false,
      )
      ..lineTo(28, 20)
      ..arcToPoint(
        const Offset(20, 12),
        radius: const Radius.circular(8),
        largeArc: true,
      )
      ..close();
    canvas.drawPath(ring, paint);
    canvas.drawCircle(const Offset(20, 20), 4.5, paint);
  }

  @override
  bool shouldRepaint(_MarkPainter oldDelegate) => false;
}
