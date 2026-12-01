import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../auth/presentation/views/login_view.dart';
import '../../../movements/presentation/providers/movements_providers.dart';
import '../../../movements/presentation/views/movements_view.dart';
import '../providers/home_providers.dart';
import '../widgets/account_widget.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/popular_operations.dart';
import '../widgets/transaction_card.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  static const _sectionStyle = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final card = ref.watch(mainCardProvider);
    final transactions = ref.watch(transactionsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: const SafeArea(child: BottomNavBar()),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  const Text(
                    'My account',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      tooltip: 'Log out',
                      icon: const Icon(
                        LucideIcons.logOut,
                        color: AppColors.textPrimary,
                      ),
                      onPressed: () async {
                        await ref.read(authProvider.notifier).logout();
                        if (context.mounted) {
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (_) => const LoginView(),
                            ),
                            (_) => false,
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              card.when(
                data: (c) => AccountWidget(account: c),
                loading: () => const SizedBox(
                  height: 190,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Text('$e'),
              ),
              const SizedBox(height: 28),
              const Text('Popular operations', style: _sectionStyle),
              const SizedBox(height: 18),
              const PopularOperations(),
              const SizedBox(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Recent transactions', style: _sectionStyle),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const MovementsView(),
                        ),
                      );
                    },
                    child: const Text(
                      'Ver más',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.orange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              transactions.when(
                data: (allTransactions) {
                  final recentTransactions = allTransactions.take(3).toList();
                  if (recentTransactions.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Todavía no tienes transacciones',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }

                  return Column(
                    children: [
                      for (final transaction in recentTransactions) ...[
                        TransactionCard(transaction: transaction),
                        if (transaction != recentTransactions.last)
                          const SizedBox(height: 12),
                      ],
                    ],
                  );
                },
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(color: AppColors.orange),
                  ),
                ),
                error: (error, _) => Text(
                  'No se pudieron cargar las transacciones: $error',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
