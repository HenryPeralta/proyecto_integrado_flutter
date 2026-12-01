import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/domain/entities/transaction.dart';
import '../../../products/domain/entities/product_entity.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../data/models/transfer_model.dart';
import '../providers/transfer_providers.dart';

class TransferCreateView extends ConsumerStatefulWidget {
  const TransferCreateView({super.key});

  @override
  ConsumerState<TransferCreateView> createState() => _TransferCreateViewState();
}

class _TransferCreateViewState extends ConsumerState<TransferCreateView> {
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;

  TransactionType _selectedType = TransactionType.expense;
  TransactionCategory _selectedCategory = TransactionCategory.all;
  String? _selectedAccountId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _amountController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _createTransaction() async {
    if (_titleController.text.isEmpty || _amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final amount = double.parse(_amountController.text);
      if (!amount.isFinite || amount <= 0) {
        throw StateError('El monto debe ser mayor que cero.');
      }
      final accounts = _availableAccounts(
        await ref.read(userProductsProvider.future),
      );
      final selectedAccount = _getSelectedAccount(accounts);
      if (selectedAccount == null) {
        throw StateError('Selecciona una cuenta activa.');
      }
      if (selectedAccount.accountNumber?.trim().isNotEmpty != true) {
        throw StateError('La cuenta seleccionada no tiene número asignado.');
      }
      final now = DateTime.now();

      final transactionModel = TransferModel(
        id: '',
        userId: '',
        title: _titleController.text,
        date: _formatDate(now),
        time: _formatTime(now),
        amount: amount,
        category: _categoryToString(_selectedCategory),
        type: _selectedType == TransactionType.income ? 'income' : 'expense',
        referenceNumber: 'REF-${now.millisecondsSinceEpoch}',
        accountId: selectedAccount.id,
        accountNumber: selectedAccount.accountNumber,
        description: _descriptionController.text,
        createdAt: now,
      );

      await ref.read(createTransferProvider(transactionModel).future);
      ref.invalidate(userProductsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transferencia creada exitosamente')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatDate(DateTime dateTime) {
    final now = DateTime.now();
    if (dateTime.year == now.year &&
        dateTime.month == now.month &&
        dateTime.day == now.day) {
      return 'Today';
    }
    return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _categoryToString(TransactionCategory category) {
    return switch (category) {
      TransactionCategory.health => 'health',
      TransactionCategory.travel => 'travel',
      TransactionCategory.food => 'food',
      TransactionCategory.services => 'services',
      TransactionCategory.all => 'all',
    };
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(userProductsProvider);
    final accounts =
        productsAsync.valueOrNull
            ?.where(
              (product) =>
                  product.type != ProductType.insurance &&
                  product.status.toLowerCase() == 'active',
            )
            .toList() ??
        const <ProductEntity>[];
    final selectedAccount = _getSelectedAccount(accounts);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            LucideIcons.chevronLeft,
            color: AppColors.textPrimary,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Nueva Transferencia',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Tipo de transacción
            const Text(
              'Tipo',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _TypeButton(
                    label: 'Gasto',
                    isSelected: _selectedType == TransactionType.expense,
                    icon: LucideIcons.trendingDown,
                    onPressed: () =>
                        setState(() => _selectedType = TransactionType.expense),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TypeButton(
                    label: 'Ingreso',
                    isSelected: _selectedType == TransactionType.income,
                    icon: LucideIcons.trendingUp,
                    onPressed: () =>
                        setState(() => _selectedType = TransactionType.income),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            const Text(
              'Cuenta',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (productsAsync.isLoading)
              const LinearProgressIndicator(color: AppColors.orange)
            else if (productsAsync.hasError)
              Text(
                'No se pudieron cargar las cuentas: ${productsAsync.error}',
                style: const TextStyle(color: AppColors.textSecondary),
              )
            else if (accounts.isEmpty)
              const Text(
                'No hay cuentas activas disponibles.',
                style: TextStyle(color: AppColors.textSecondary),
              )
            else
              DropdownButtonFormField<String>(
                initialValue: selectedAccount?.id,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
                items: [
                  for (final account in accounts)
                    DropdownMenuItem(
                      value: account.id,
                      child: Text(
                        account.accountNumber?.isNotEmpty == true
                            ? 'Cuenta ${account.accountNumber}'
                            : 'Número de cuenta pendiente',
                      ),
                    ),
                ],
                onChanged: (accountId) =>
                    setState(() => _selectedAccountId = accountId),
              ),
            const SizedBox(height: 28),

            // Categoría
            const Text(
              'Categoría',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _CategoryChip(
                  label: 'Salud',
                  isSelected: _selectedCategory == TransactionCategory.health,
                  onTap: () => setState(
                    () => _selectedCategory = TransactionCategory.health,
                  ),
                ),
                _CategoryChip(
                  label: 'Viaje',
                  isSelected: _selectedCategory == TransactionCategory.travel,
                  onTap: () => setState(
                    () => _selectedCategory = TransactionCategory.travel,
                  ),
                ),
                _CategoryChip(
                  label: 'Comida',
                  isSelected: _selectedCategory == TransactionCategory.food,
                  onTap: () => setState(
                    () => _selectedCategory = TransactionCategory.food,
                  ),
                ),
                _CategoryChip(
                  label: 'Otro',
                  isSelected: _selectedCategory == TransactionCategory.all,
                  onTap: () => setState(
                    () => _selectedCategory = TransactionCategory.all,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // Concepto
            const Text(
              'Concepto',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _InputField(
              controller: _titleController,
              hint: 'Ej: Medical center',
            ),
            const SizedBox(height: 20),

            // Monto
            const Text(
              'Monto',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _InputField(
              controller: _amountController,
              hint: 'Ej: 600',
              keyboardType: TextInputType.number,
              prefix: '\$',
            ),
            const SizedBox(height: 20),

            // Descripción
            const Text(
              'Descripción (Opcional)',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            _InputField(
              controller: _descriptionController,
              hint: 'Detalles adicionales',
              maxLines: 3,
            ),
            const SizedBox(height: 40),

            // Botón crear
            SizedBox(
              width: double.infinity,
              child: GestureDetector(
                onTap: _isLoading || selectedAccount == null
                    ? null
                    : _createTransaction,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [AppColors.orange, AppColors.amber],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromARGB(51, 0, 0, 0),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Crear Transferencia',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  List<ProductEntity> _availableAccounts(List<ProductEntity> products) {
    return products
        .where(
          (product) =>
              product.type != ProductType.insurance &&
              product.status.toLowerCase() == 'active',
        )
        .toList();
  }

  ProductEntity? _getSelectedAccount(List<ProductEntity> accounts) {
    for (final account in accounts) {
      if (account.id == _selectedAccountId) return account;
    }
    return accounts.isEmpty ? null : accounts.first;
  }
}

class _TypeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final IconData icon;
  final VoidCallback onPressed;

  const _TypeButton({
    required this.label,
    required this.isSelected,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [AppColors.orange, AppColors.amber],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: !isSelected ? AppColors.background : null,
          boxShadow: [
            if (!isSelected) ...[
              const BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
              const BoxShadow(
                color: Colors.white70,
                blurRadius: 6,
                offset: Offset(0, -2),
              ),
            ] else
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isSelected
              ? const LinearGradient(
                  colors: [AppColors.orange, AppColors.amber],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: !isSelected ? AppColors.background : null,
          boxShadow: [
            if (!isSelected) ...[
              const BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 1),
              ),
              const BoxShadow(
                color: Colors.white70,
                blurRadius: 4,
                offset: Offset(0, -1),
              ),
            ] else
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final String? prefix;
  final int maxLines;

  const _InputField({
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.prefix,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
          BoxShadow(
            color: Colors.white70,
            blurRadius: 6,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.background,
          hintText: hint,
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 13,
          ),
          prefixText: prefix,
          prefixStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            vertical: 14,
            horizontal: 16,
          ),
        ),
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
      ),
    );
  }
}
