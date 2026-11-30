import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/widgets/neumorphic_text_field.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';
import '../../../transfer/presentation/widgets/transfer_success_dialog.dart';
import '../widgets/bill_summary_card.dart';
import '../widgets/provider_dropdown.dart';
import '../widgets/service_categories.dart';

class PayServicesView extends StatefulWidget {
  const PayServicesView({super.key});

  @override
  State<PayServicesView> createState() => _PayServicesViewState();
}

class _PayServicesViewState extends State<PayServicesView> {
  final _account = TextEditingController();
  ServiceCategory _category = ServiceCategory.electricity;
  String? _provider = ServiceCategory.electricity.providers.first;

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

  static const _label = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  @override
  Widget build(BuildContext context) {
    final amount = _category.pendingBalance;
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
                cardLastDigits: '3456',
              ),
              const SizedBox(height: 28),
              GestureDetector(
                onTap: () => showTransferSuccessDialog(
                  context,
                  title: 'Payment Successful!',
                ),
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
                  child: Text(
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
}
