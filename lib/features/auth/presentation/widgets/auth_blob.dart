import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

enum BlobPosition { top, bottomLeft }

class AuthBlob extends StatelessWidget {
  final BlobPosition position;
  const AuthBlob({super.key, required this.position});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isTop = position == BlobPosition.top;
    return SizedBox(
      width: isTop ? size.width : size.width * 0.3,
      height: isTop ? size.height * 0.12 : size.height * 0.3,
      child: CustomPaint(painter: _AuthBlobPainter(isTop)),
    );
  }
}

class _AuthBlobPainter extends CustomPainter {
  final bool top;
  _AuthBlobPainter(this.top);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path();
    if (top) {
      path
        ..moveTo(0, 0)
        ..lineTo(w, 0)
        ..lineTo(w, h * 0.45)
        ..cubicTo(w * 0.8, h * 0.4, w * 0.7, h * 0.95, w * 0.5, h * 0.9)
        ..cubicTo(w * 0.3, h * 0.85, w * 0.28, h * 0.5, w * 0.15, h * 0.62)
        ..cubicTo(w * 0.08, h * 0.7, w * 0.04, h * 0.85, 0, h)
        ..close();
    } else {
      path
        ..moveTo(0, h)
        ..lineTo(0, 0)
        ..cubicTo(w * 0.25, h * 0.05, w * 0.55, h * 0.3, w * 0.5, h * 0.5)
        ..cubicTo(w * 0.45, h * 0.7, w * 0.8, h * 0.78, w, h)
        ..close();
    }
    final paint = Paint()
      ..shader = LinearGradient(
        begin: top ? Alignment.topLeft : Alignment.bottomLeft,
        end: top ? Alignment.bottomRight : Alignment.topRight,
        colors: const [AppColors.amber, AppColors.orange],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
