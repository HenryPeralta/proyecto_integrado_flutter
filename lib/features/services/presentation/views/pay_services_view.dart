import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/widgets/neumorphic_text_field.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';
import '../../../products/domain/entities/product_entity.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../../transfer/data/models/transfer_model.dart';
import '../../../transfer/presentation/providers/transfer_providers.dart';
import '../../../transfer/presentation/widgets/transfer_success_dialog.dart';
import '../widgets/bill_summary_card.dart';
import '../widgets/provider_dropdown.dart';
import '../widgets/service_categories.dart';

class PayServicesView extends ConsumerStatefulWidget {
  const PayServicesView({super.key});

  @override
  ConsumerState<PayServicesView> createState() => _PayServicesViewState();
}

class _PayServicesViewState extends ConsumerState<PayServicesView> {
  final _account = TextEditingController();
  ServiceCategory _category = ServiceCategory.electricity;
  String? _provider = ServiceCategory.electricity.providers.first;
  String? _selectedAccountId;
  bool _isPaying = false;

  @override
  void dispose() {
    _account.dispose();
    super.dispose();
  }

  void _selectCategory(ServiceCategory c) {
    setState(() {
      _category = c;
      _provider = c.providers.first;
    });
  }

  Future<void> _payBill(double amount, ProductEntity selectedAccount) async {
    if (_isPaying) return;
    if (_account.text.trim().isEmpty || _provider == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ingresa el número de cuenta del servicio'),
        ),
      );
      return;
    }
    if (selectedAccount.accountNumber?.trim().isNotEmpty != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La cuenta seleccionada no tiene número asignado.'),
        ),
      );
      return;
    }

    setState(() => _isPaying = true);

    try {
      final now = DateTime.now();
      final transaction = TransferModel(
        id: '',
        userId: '',
        title: '${_category.label} - $_provider',
        date: 'Today',
        time:
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
        amount: amount,
        category: 'services',
        type: 'expense',
        referenceNumber: 'SRV-${now.millisecondsSinceEpoch}',
        accountId: selectedAccount.id,
        accountNumber: selectedAccount.accountNumber,
        description: 'Pago simulado a $_provider (${_category.label})',
        createdAt: now,
      );

      await ref.read(createTransferProvider(transaction).future);
      ref.invalidate(userProductsProvider);

      if (!mounted) return;
      await showTransferSuccessDialog(
        context,
        title: 'Pago registrado',
        subtitle:
            'El pago simulado de ${_category.label} se guardó y aparecerá en tus movimientos.',
        gradientButton: true,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo registrar el pago: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPaying = false);
      }
    }
  }

  static const _label = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  @override
  Widget build(BuildContext context) {
    final amount = _category.pendingBalance;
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: const NeumorphicContainer(
                      width: 44,
                      height: 44,
                      circle: true,
                      shadows: AppShadows.soft,
                      child: Icon(
                        LucideIcons.arrowLeft,
                        size: 20,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Pay Services',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
              const SizedBox(height: 28),
              const Text('Categories', style: _label),
              const SizedBox(height: 16),
              ServiceCategories(
                selected: _category,
                onSelected: _selectCategory,
              ),
              const SizedBox(height: 28),
              ProviderDropdown(
                value: _provider,
                items: _category.providers,
                onChanged: (v) => setState(() => _provider = v),
              ),
              const SizedBox(height: 20),
              if (productsAsync.isLoading)
                const LinearProgressIndicator(color: AppColors.orange),
              if (productsAsync.hasError)
                Text(
                  'No se pudieron cargar las cuentas: ${productsAsync.error}',
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              if (accounts.isEmpty && !productsAsync.isLoading)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: Text(
                    'No hay cuentas activas para realizar el pago.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ),
              NeumorphicTextField(
                hint: 'Contract / Account Number',
                icon: LucideIcons.fileText,
                controller: _account,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 28),
              BillSummaryCard(
                service: _category.label,
                amount: amount,
                accounts: accounts,
                selectedAccount: selectedAccount,
                onAccountChanged: (accountId) =>
                    setState(() => _selectedAccountId = accountId),
              ),
              const SizedBox(height: 28),
              GestureDetector(
                onTap: _isPaying || selectedAccount == null
                    ? null
                    : () => _payBill(amount, selectedAccount),
                child: Container(
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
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
                  child: _isPaying
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'Pay Bill \$ ${amount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  ProductEntity? _getSelectedAccount(List<ProductEntity> accounts) {
    for (final account in accounts) {
      if (account.id == _selectedAccountId) return account;
    }
    return accounts.isEmpty ? null : accounts.first;
  }
}
