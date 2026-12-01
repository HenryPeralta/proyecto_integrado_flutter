import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../analytics/presentation/views/analytics_view.dart';
import '../../../products/presentation/views/request_card_view.dart';
import '../../../services/presentation/views/pay_services_view.dart';
import '../../../movements/presentation/views/movements_view.dart';
import '../../../transfer/presentation/views/transfer_view.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key});

  @override
  Widget build(BuildContext context) {
    const icon = Color(0xFF6B5A50);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
      color: AppColors.background,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const RequestCardView())),
            child: const Icon(LucideIcons.creditCard, size: 22, color: icon),
          ),
          GestureDetector(
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const PayServicesView())),
            child: const Icon(LucideIcons.receipt, size: 22, color: icon),
          ),
          GestureDetector(
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const MovementsView())),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.amber, AppColors.orange],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.orange.withValues(alpha: 0.45),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                LucideIcons.history,
                size: 22,
                color: Colors.white,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const TransferView())),
            child: const Icon(
              LucideIcons.arrowLeftRight,
              size: 22,
              color: icon,
            ),
          ),
          GestureDetector(
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const AnalyticsView())),
            child: const Icon(LucideIcons.chartColumn, size: 22, color: icon),
          ),
        ],
      ),
    );
  }
}
