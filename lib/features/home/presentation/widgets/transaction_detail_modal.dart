import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/transaction.dart';
import 'neumorphic_container.dart';

class TransactionDetailModal extends StatelessWidget {
  final Transaction transaction;

  const TransactionDetailModal({super.key, required this.transaction});

  IconData _getIcon(TransactionCategory category) {
    return switch (category) {
      TransactionCategory.health => LucideIcons.heart,
      TransactionCategory.travel => LucideIcons.flag,
      TransactionCategory.food => LucideIcons.coffee,
      TransactionCategory.services => LucideIcons.receipt,
      TransactionCategory.all => LucideIcons.wallet,
    };
  }

  Color _getCategoryColor(TransactionCategory category, TransactionType type) {
    if (type == TransactionType.income) {
      return const Color(0xFF4CAF50);
    }
    return switch (category) {
      TransactionCategory.health => const Color(0xFFE74C3C),
      TransactionCategory.travel => const Color(0xFF3498DB),
      TransactionCategory.food => const Color(0xFFF39C12),
      TransactionCategory.services => AppColors.orange,
      TransactionCategory.all => AppColors.orange,
    };
  }

  @override
  Widget build(BuildContext context) {
    final amount = transaction.amount.abs();
    final sign = transaction.type == TransactionType.expense ? '-' : '+';
    final amountColor = transaction.type == TransactionType.expense
        ? const Color(0xFFE74C3C)
        : const Color(0xFF4CAF50);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 24,
          right: 24,
          top: 24,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Indicador de deslizamiento
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.textSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),

            // Encabezado con icono
            Center(
              child: NeumorphicContainer(
                width: 70,
                height: 70,
                circle: true,
                shadows: AppShadows.soft,
                child: Icon(
                  _getIcon(transaction.category),
                  size: 32,
                  color: _getCategoryColor(
                    transaction.category,
                    transaction.type,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Título y monto
            Text(
              transaction.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$sign ${amount.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: amountColor,
              ),
            ),
            const SizedBox(height: 28),

            // Detalles en tarjetas
            _DetailRow(label: 'Fecha', value: transaction.date),
            const SizedBox(height: 12),
            _DetailRow(label: 'Hora', value: transaction.time),
            const SizedBox(height: 12),
            if (transaction.referenceNumber != null)
              _DetailRow(
                label: 'Referencia',
                value: transaction.referenceNumber!,
              ),
            if (transaction.referenceNumber != null) const SizedBox(height: 12),
            if (transaction.accountNumber?.isNotEmpty == true)
              _DetailRow(
                label: 'Cuenta de origen',
                value: transaction.accountNumber!,
              )
            else if (transaction.cardUsed != null)
              _DetailRow(label: 'Tarjeta Usada', value: transaction.cardUsed!),
            if (transaction.accountNumber?.isNotEmpty == true ||
                transaction.cardUsed != null)
              const SizedBox(height: 12),
            if (transaction.description != null)
              _DetailRow(label: 'Descripción', value: transaction.description!),
            if (transaction.description != null) const SizedBox(height: 28),

            // Botones de acción
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: LucideIcons.download,
                    label: 'Descargar',
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Comprobante descargado'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ActionButton(
                    icon: LucideIcons.share2,
                    label: 'Compartir',
                    isPrimary: true,
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Comprobante compartido'),
                          duration: Duration(seconds: 2),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 1)),
          BoxShadow(
            color: Colors.white70,
            blurRadius: 6,
            offset: Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              softWrap: true,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    this.isPrimary = false,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: isPrimary
              ? const LinearGradient(
                  colors: [AppColors.orange, AppColors.amber],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: !isPrimary ? AppColors.background : null,
          boxShadow: [
            if (!isPrimary) ...[
              const BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 1),
              ),
              const BoxShadow(
                color: Colors.white70,
                blurRadius: 6,
                offset: Offset(0, -1),
              ),
            ] else
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isPrimary ? Colors.white : AppColors.textPrimary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isPrimary ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
