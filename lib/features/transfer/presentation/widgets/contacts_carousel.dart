import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';

class ContactsCarousel extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelected;
  const ContactsCarousel({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  static const contacts = ['Anna', 'Mark', 'Sofia', 'Luis', 'Emma'];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: contacts.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: 18),
        itemBuilder: (context, i) {
          if (i == 0) {
            return Column(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [AppColors.amber, AppColors.orange],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.orange.withValues(alpha: 0.4),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: const Icon(LucideIcons.plus, color: Colors.white),
                ),
                const SizedBox(height: 8),
                const Text(
                  'New',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            );
          }
          final index = i - 1;
          final active = index == selected;
          final name = contacts[index];
          return GestureDetector(
            onTap: () => onSelected(index),
            child: Column(
              children: [
                NeumorphicContainer(
                  width: 58,
                  height: 58,
                  circle: true,
                  shadows: active ? AppShadows.soft : AppShadows.raised,
                  child: Container(
                    width: 58,
                    height: 58,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: active ? AppColors.orange : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Text(
                      name[0],
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 11,
                    color: active
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
