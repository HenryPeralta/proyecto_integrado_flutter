import 'package:flutter_test/flutter_test.dart';
import 'package:proyecto_final_flutter/features/analytics/domain/entities/account_insight.dart';

void main() {
  test('accepts a complete aggregated-user-data response', () {
    final insight = AccountInsight.fromJson({
      'analysis': 'El flujo de la cuenta es positivo.',
      'dataMode': 'user-aggregated',
      'notice': 'Solo se comparten totales agregados.',
    });

    expect(insight.analysis, 'El flujo de la cuenta es positivo.');
    expect(insight.dataMode, 'user-aggregated');
    expect(insight.notice, 'Solo se comparten totales agregados.');
  });

  test('rejects responses not explicitly marked as synthetic demo data', () {
    expect(
      () => AccountInsight.fromJson({
        'analysis': 'Análisis',
        'dataMode': 'synthetic-demo',
        'notice': 'Datos sintéticos.',
      }),
      throwsFormatException,
    );
  });
}
