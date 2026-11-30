import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class NeumorphicContainer extends StatelessWidget {
  final double? width;
  final double? height;
  final double radius;
  final bool circle;
  final bool shrink;
  final List<BoxShadow> shadows;
  final Widget? child;

  const NeumorphicContainer({
    super.key,
    this.width,
    this.height,
    this.radius = 20,
    this.circle = false,
    this.shrink = false,
    this.shadows = AppShadows.raised,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      alignment: shrink ? null : Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.background,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
        boxShadow: shadows,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white.withValues(alpha: 0.7), AppColors.background],
        ),
      ),
      child: child,
    );
  }
}
