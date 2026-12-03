import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';
import '../providers/account_insights_provider.dart';

class AiAccountInsightsCard extends ConsumerStatefulWidget {
  final String? accountId;
  final String period;

  const AiAccountInsightsCard({
    super.key,
    required this.accountId,
    required this.period,
  });

  @override
  ConsumerState<AiAccountInsightsCard> createState() =>
      _AiAccountInsightsCardState();
}

class _AiAccountInsightsCardState extends ConsumerState<AiAccountInsightsCard> {
  bool _isLoading = false;
  String? _analysis;
  String? _error;
  int _requestId = 0;

  @override
  void didUpdateWidget(covariant AiAccountInsightsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.accountId != widget.accountId ||
        oldWidget.period != widget.period) {
      _requestId++;
      _isLoading = false;
      _analysis = null;
      _error = null;
    }
  }

  Future<void> _analyze() async {
    final accountId = widget.accountId;
    if (accountId == null || accountId.isEmpty || _isLoading) return;
    final requestId = ++_requestId;

    setState(() {
      _isLoading = true;
      _analysis = null;
      _error = null;
    });

    try {
      final insight = await ref
          .read(accountInsightsServiceProvider)
          .analyzeAccount(accountId: accountId, period: widget.period);
      if (!mounted || requestId != _requestId) return;
      setState(() => _analysis = insight.analysis);
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() => _error = error.toString());
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final canAnalyze = widget.accountId != null && widget.accountId!.isNotEmpty;

    return NeumorphicContainer(
      radius: 24,
      shrink: true,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppColors.orange, AppColors.amber],
                    ),
                  ),
                  child: const Icon(
                    LucideIcons.sparkles,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'AI Account Insights',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              'Se analizan los movimientos de esta cuenta en el período seleccionado. Gemini recibe solo totales de ingresos, gastos y categorías; no recibe números de cuenta, saldos, identificadores ni movimientos individuales.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.4,
              ),
            ),
            if (!canAnalyze) ...[
              const SizedBox(height: 10),
              const Text(
                'Selecciona una cuenta individual para continuar.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: canAnalyze && !_isLoading ? _analyze : null,
                  child: Ink(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: canAnalyze
                          ? const LinearGradient(
                              colors: [AppColors.orange, AppColors.amber],
                            )
                          : null,
                      color: canAnalyze ? null : AppColors.shadowDark,
                    ),
                    child: Center(
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Analyze Account with Gemini',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ),
              ),
            ),
            if (_analysis != null) ...[
              const SizedBox(height: 16),
              SelectableText(
                _analysis!,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Sugerencias educativas; no son asesoría financiera.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
