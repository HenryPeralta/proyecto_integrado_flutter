import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto_final_flutter/features/analytics/domain/entities/account_insight.dart';
import 'package:proyecto_final_flutter/features/analytics/presentation/views/analytics_view.dart';
import 'package:proyecto_final_flutter/features/analytics/presentation/providers/account_insights_provider.dart';
import 'package:proyecto_final_flutter/features/home/domain/entities/transaction.dart';
import 'package:proyecto_final_flutter/features/movements/presentation/providers/movements_providers.dart';

void main() {
  testWidgets('shows the account number in the Analytics selector', (
    tester,
  ) async {
    const accountNumber = '000012345678';
    final transactions = [
      Transaction(
        id: 'transaction-1',
        title: 'Groceries',
        date: '2026-12-01',
        time: '12:00',
        amount: -10,
        category: TransactionCategory.food,
        type: TransactionType.expense,
        accountId: 'card_001',
        accountNumber: accountNumber,
        createdAt: DateTime(2026, 12, 1, 12),
      ),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          analyticsTransactionsProvider.overrideWith(
            (ref) => Stream.value(transactions),
          ),
          accountInsightsServiceProvider.overrideWithValue(
            _FakeAccountInsightsService(),
          ),
        ],
        child: const MaterialApp(home: AnalyticsView()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();

    expect(find.text(accountNumber), findsOneWidget);
    await tester.tap(find.text(accountNumber));
    await tester.pumpAndSettle();

    expect(find.text(accountNumber), findsOneWidget);
    expect(find.text('Main account'), findsNothing);

    await tester.tap(find.text('Analyze Account with Gemini'));
    await tester.pumpAndSettle();

    expect(find.text('El flujo de la cuenta es positivo.'), findsOneWidget);
  });
}

class _FakeAccountInsightsService implements AccountInsightsService {
  @override
  Future<AccountInsight> analyzeAccount({
    required String accountId,
    required String period,
  }) async {
    expect(accountId, 'card_001');
    expect(period, 'month');
    return const AccountInsight(
      analysis: 'El flujo de la cuenta es positivo.',
      dataMode: 'user-aggregated',
      notice: 'Solo se comparten totales agregados.',
    );
  }
}
