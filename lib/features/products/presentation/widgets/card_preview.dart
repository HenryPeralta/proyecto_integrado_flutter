import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/card_product.dart';

class CardPreview extends StatelessWidget {
  final CardProduct product;
  final String holder;

  const CardPreview({super.key, required this.product, required this.holder});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.75,
      child: Container(
        decoration: BoxDecoration(
          color: product.background,
          borderRadius: BorderRadius.circular(28),
          boxShadow: AppShadows.raised,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                right: 0,
                width: 130,
                height: 120,
                child: CustomPaint(painter: _BlobPainter(product.blob)),
              ),
              Positioned(
                top: 14,
                right: 22,
                child: Container(
                  width: 28,
                  height: 34,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F1EC),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: const Icon(
                    Icons.grid_view_rounded,
                    size: 14,
                    color: Colors.black26,
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 22,
                child: SizedBox(
                  width: 34,
                  height: 20,
                  child: Stack(children: [_circle(0, 0.75), _circle(14, 0.55)]),
                ),
              ),
              Positioned(
                left: 22,
                top: 62,
                child: Text(
                  product.name,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: product.textColor,
                  ),
                ),
              ),
              Positioned(
                left: 22,
                right: 22,
                bottom: 40,
                child: Text(
                  holder.isEmpty ? 'YOUR NAME' : holder.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: product.subTextColor,
                  ),
                ),
              ),
              Positioned(
                left: 22,
                bottom: 18,
                child: Text(
                  '**** **** **** ****',
                  style: TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    letterSpacing: 1,
                    color: product.subTextColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _circle(double left, double alpha) => Positioned(
    left: left,
    child: Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 3)],
      ),
    ),
  );
}

class _BlobPainter extends CustomPainter {
  final List<Color> colors;
  _BlobPainter(this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final path = Path()
      ..moveTo(w * 0.25, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.78)
      ..cubicTo(w * 0.85, h * 0.98, w * 0.55, h * 1.0, w * 0.4, h * 0.85)
      ..cubicTo(w * 0.2, h * 0.65, w * 0.35, h * 0.55, w * 0.18, h * 0.38)
      ..cubicTo(w * 0.08, h * 0.25, w * 0.12, h * 0.08, w * 0.25, 0)
      ..close();
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BlobPainter old) => old.colors != colors;
}
