import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';

class SocialButtons extends StatelessWidget {
  const SocialButtons({super.key});

  static const _items = [
    ('f', Color(0xFF3B5998)),
    ('X', AppColors.textPrimary),
    ('G', Color(0xFFDB4437)),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final (label, color) in _items)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: NeumorphicContainer(
              width: 46,
              height: 46,
              circle: true,
              shadows: AppShadows.soft,
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
