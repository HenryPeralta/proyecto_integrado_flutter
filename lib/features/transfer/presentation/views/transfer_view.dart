import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../home/domain/entities/bank_card.dart';
import '../../../home/presentation/widgets/account_widget.dart';
import '../../../products/domain/entities/product_entity.dart';
import '../../../products/presentation/providers/product_providers.dart';
import '../../data/models/transfer_model.dart';
import '../providers/transfer_providers.dart';

class TransferView extends ConsumerStatefulWidget {
  const TransferView({super.key});

  @override
  ConsumerState<TransferView> createState() => _TransferViewState();
}

class _TransferViewState extends ConsumerState<TransferView> {
  final PageController _cardPageController = PageController(
    viewportFraction: 0.99,
  );

  // Source card
  int _selectedCardIndex = 0;

  // Destination
  String? _selectedBank;
  String _accountType = 'Monetaria';
  final TextEditingController _accountNumberController =
      TextEditingController();
  final TextEditingController _recipientNameController =
      TextEditingController();

  // Amount & Description
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  final List<String> _banks = [
    'Banco Industrial',
    'Banrural',
    'BAC Credomatic',
    'G&T Continental',
    'Bantrab',
  ];

  final List<int> _quickAmounts = [50, 100, 500];
  bool _isSubmitting = false;

  void _setAmount(int amount) {
    _amountController.text = amount.toString();
  }

  Future<void> _submitTransfer() async {
    if (_isSubmitting || !_validateFields()) return;

    final amount = double.tryParse(
      _amountController.text.trim().replaceAll(',', '.'),
    );
    if (amount == null || !amount.isFinite || amount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Ingresa un monto válido')));
      return;
    }

    final accounts = _availableCards(
      ref.read(userProductsProvider).valueOrNull ?? const [],
    );
    if (accounts.isEmpty || _selectedCardIndex >= accounts.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selecciona una cuenta activa')),
      );
      return;
    }

    final sourceAccount = accounts[_selectedCardIndex];
    if (sourceAccount.accountNumber?.trim().isNotEmpty != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La cuenta seleccionada no tiene número asignado.'),
        ),
      );
      return;
    }
    setState(() => _isSubmitting = true);

    try {
      final now = DateTime.now();
      final description = [
        'Banco: $_selectedBank',
        'Tipo de cuenta: $_accountType',
        _descriptionController.text.trim(),
      ].join(' · ');
      final transfer = TransferModel(
        id: '',
        userId: '',
        title: _recipientNameController.text.trim(),
        date: 'Today',
        time:
            '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}',
        amount: amount,
        category: 'all',
        type: 'expense',
        referenceNumber: 'TRF-${now.millisecondsSinceEpoch}',
        accountId: sourceAccount.id,
        accountNumber: sourceAccount.accountNumber,
        description: description,
        createdAt: now,
      );

      await ref.read(createTransferProvider(transfer).future);
      ref.invalidate(userProductsProvider);

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _SuccessModal(
          bank: _selectedBank!,
          accountType: _accountType,
          recipientName: _recipientNameController.text,
          amount: amount,
          description: _descriptionController.text,
          onBackHome: () {
            Navigator.pop(context); // Close modal
            Navigator.pop(context); // Go back to home
          },
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al guardar transferencia: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  bool _validateFields() {
    if (_selectedBank == null ||
        _accountNumberController.text.isEmpty ||
        _recipientNameController.text.isEmpty ||
        _amountController.text.isEmpty ||
        _descriptionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos')),
      );
      return false;
    }

    return true;
  }

  List<ProductEntity> _availableCards(List<ProductEntity> products) {
    return products
        .where(
          (product) =>
              product.type != ProductType.insurance &&
              product.status.toLowerCase() == 'active',
        )
        .toList();
  }

  @override
  void dispose() {
    _cardPageController.dispose();
    _accountNumberController.dispose();
    _recipientNameController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: AppShadows.soft,
                      ),
                      child: const Icon(
                        LucideIcons.arrowLeft,
                        color: AppColors.textPrimary,
                        size: 24,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Transfer',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 28),

              // FROM - Select Account
              const Text(
                'From - Select Account',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ref
                  .watch(userProductsProvider)
                  .when(
                    data: (products) {
                      final accounts = _availableCards(products);
                      return SizedBox(
                        height: 208,
                        child: accounts.isEmpty
                            ? Center(
                                child: Text(
                                  'No accounts available',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              )
                            : PageView.builder(
                                controller: _cardPageController,
                                onPageChanged: (index) =>
                                    setState(() => _selectedCardIndex = index),
                                itemCount: accounts.length,
                                itemBuilder: (context, index) {
                                  final product = accounts[index];
                                  return Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      6,
                                      8,
                                      6,
                                      12,
                                    ),
                                    child: AccountWidget(
                                      account: BankCard(
                                        balance: product.balance,
                                        expiry: product.expiryDate ?? '00/00',
                                        number: '',
                                        cardholderName:
                                            product.cardholderName ?? '',
                                        accountNumber:
                                            product.accountNumber ?? '',
                                      ),
                                    ),
                                  );
                                },
                              ),
                      );
                    },
                    loading: () => SizedBox(
                      height: 208,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    error: (error, stack) => SizedBox(
                      height: 208,
                      child: Center(child: Text('Error: $error')),
                    ),
                  ),
              const SizedBox(height: 28),

              // TO - Destination Account
              const Text(
                'To - Destination Account',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),

              // Select Bank
              _CustomDropdown(
                label: _selectedBank ?? 'Select Bank',
                icon: LucideIcons.building2,
                items: _banks,
                onSelected: (value) => setState(() => _selectedBank = value),
              ),
              const SizedBox(height: 16),

              // Account Type
              Row(
                children: [
                  Expanded(
                    child: _AccountTypeButton(
                      label: 'Monetaria',
                      isSelected: _accountType == 'Monetaria',
                      onTap: () => setState(() => _accountType = 'Monetaria'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AccountTypeButton(
                      label: 'Ahorro',
                      isSelected: _accountType == 'Ahorro',
                      onTap: () => setState(() => _accountType = 'Ahorro'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Account Number
              _CustomTextField(
                controller: _accountNumberController,
                label: 'Account Number',
                icon: LucideIcons.hash,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),

              // Recipient Name
              _CustomTextField(
                controller: _recipientNameController,
                label: 'Recipient Name',
                icon: LucideIcons.user,
              ),
              const SizedBox(height: 28),

              // Amount
              const Text(
                'Transfer Details',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: AppShadows.soft,
                ),
                child: Column(
                  children: [
                    TextField(
                      controller: _amountController,
                      textAlign: TextAlign.center,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: '\$ 0.00',
                        hintStyle: TextStyle(
                          fontSize: 32,
                          color: AppColors.textSecondary.withOpacity(0.5),
                        ),
                        border: InputBorder.none,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: _quickAmounts
                          .map(
                            (amount) => _QuickAmountButton(
                              amount: amount,
                              onTap: () => _setAmount(amount),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Description
              _CustomTextField(
                controller: _descriptionController,
                label: 'Description / Concept',
                icon: LucideIcons.notepadText,
                maxLines: 3,
              ),
              const SizedBox(height: 28),

              // Transfer Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.orange, AppColors.amber],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.orange.withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _isSubmitting ? null : _submitTransfer,
                      borderRadius: BorderRadius.circular(16),
                      child: Center(
                        child: _isSubmitting
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'Transfer Money',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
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
      ),
    );
  }
}

class _CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType keyboardType;
  final int maxLines;

  const _CustomTextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: label,
          hintStyle: const TextStyle(color: AppColors.textSecondary),
          prefixIcon: Padding(
            padding: const EdgeInsets.all(12),
            child: Icon(icon, color: AppColors.textSecondary, size: 20),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 12,
          ),
        ),
      ),
    );
  }
}

class _CustomDropdown extends StatelessWidget {
  final String label;
  final IconData icon;
  final List<String> items;
  final Function(String) onSelected;

  const _CustomDropdown({
    required this.label,
    required this.icon,
    required this.items,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        boxShadow: AppShadows.soft,
      ),
      child: PopupMenuButton<String>(
        onSelected: onSelected,
        itemBuilder: (BuildContext context) => items
            .map(
              (String item) =>
                  PopupMenuItem<String>(value: item, child: Text(item)),
            )
            .toList(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textSecondary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: label.startsWith('Select')
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
              const Icon(
                LucideIcons.chevronDown,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountTypeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _AccountTypeButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  colors: [AppColors.orange, AppColors.amber],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isSelected ? null : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected ? [AppShadows.soft.first] : AppShadows.soft,
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

class _QuickAmountButton extends StatelessWidget {
  final int amount;
  final VoidCallback onTap;

  const _QuickAmountButton({required this.amount, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(20),
          boxShadow: AppShadows.soft,
        ),
        child: Text(
          '\$ $amount',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

class _SuccessModal extends StatelessWidget {
  final String bank;
  final String accountType;
  final String recipientName;
  final double amount;
  final String description;
  final VoidCallback onBackHome;

  const _SuccessModal({
    required this.bank,
    required this.accountType,
    required this.recipientName,
    required this.amount,
    required this.description,
    required this.onBackHome,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.orange, AppColors.amber],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                LucideIcons.check,
                color: Colors.white,
                size: 40,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Transfer Successful!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.background.withOpacity(0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _SummaryRow(label: 'Destination Bank', value: bank),
                  const SizedBox(height: 12),
                  _SummaryRow(label: 'Account Type', value: accountType),
                  const SizedBox(height: 12),
                  _SummaryRow(label: 'Recipient', value: recipientName),
                  const SizedBox(height: 12),
                  _SummaryRow(
                    label: 'Amount',
                    value: '\$ ${amount.toStringAsFixed(2)}',
                    isAmount: true,
                  ),
                  const SizedBox(height: 12),
                  _SummaryRow(label: 'Concept', value: description),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.orange, AppColors.amber],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onBackHome,
                    borderRadius: BorderRadius.circular(12),
                    child: const Center(
                      child: Text(
                        'Back to Home',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isAmount;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.isAmount = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isAmount ? FontWeight.w700 : FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
