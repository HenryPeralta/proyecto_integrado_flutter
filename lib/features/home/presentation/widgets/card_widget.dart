import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/bank_card.dart';
import 'neumorphic_container.dart';

class CardWidget extends StatelessWidget {
  final BankCard card;
  const CardWidget({super.key, required this.card});

  String _formatBalance(double v) {
    final s = v.round().toString();
    return s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => ',');
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.75,
      child: NeumorphicContainer(
        radius: 32,
        shadows: const [
          BoxShadow(
            color: Color(0x1A4A3B32),
            offset: Offset(0, 8),
            blurRadius: 18,
            spreadRadius: -2,
          ),
        ],
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                right: 0,
                width: 130,
                height: 120,
                child: CustomPaint(painter: _BlobPainter()),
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
                  child: CustomPaint(painter: _ChipPainter()),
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
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 4, right: 4),
                      child: Text(
                        '\$',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      _formatBalance(card.balance),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary,
                        shadows: [
                          Shadow(color: Colors.white, offset: Offset(1, 1)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 22,
                bottom: 60,
                child: Text(
                  card.cardholderName.isNotEmpty
                      ? card.cardholderName.toUpperCase()
                      : 'CARDHOLDER',
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    letterSpacing: 0.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Positioned(
                left: 22,
                bottom: 40,
                child: Text(
                  card.expiry,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Positioned(
                left: 22,
                bottom: 18,
                child: Text(
                  card.number,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 13,
                    letterSpacing: 1,
                    color: AppColors.textSecondary,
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
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.amber, AppColors.orange],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ChipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = Colors.black26
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      p,
    );
    canvas.drawLine(
      Offset(size.width / 2, 0),
      Offset(size.width / 2, size.height),
      p,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: size.center(Offset.zero),
          width: size.width * 0.5,
          height: size.height * 0.4,
        ),
        const Radius.circular(3),
      ),
      p,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
