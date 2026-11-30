import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/widgets/neumorphic_text_field.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';
import '../widgets/amount_card.dart';
import '../widgets/contacts_carousel.dart';
import '../widgets/source_card.dart';
import '../widgets/transfer_success_dialog.dart';

class TransferView extends StatefulWidget {
  const TransferView({super.key});

  @override
  State<TransferView> createState() => _TransferViewState();
}

class _TransferViewState extends State<TransferView> {
  final _amount = TextEditingController();
  final _account = TextEditingController();
  final _note = TextEditingController();
  int _selectedContact = 0;

  @override
  void dispose() {
    _amount.dispose();
    _account.dispose();
    _note.dispose();
    super.dispose();
  }

  static const _label = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
  );

  @override
  Widget build(BuildContext context) {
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
                        'Transfer',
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
              const SizedBox(height: 24),
              const Text('From', style: _label),
              const SizedBox(height: 12),
              const SourceCard(balance: '2,676.00', lastDigits: '3456'),
              const SizedBox(height: 24),
              const Text('Send to', style: _label),
              const SizedBox(height: 14),
              ContactsCarousel(
                selected: _selectedContact,
                onSelected: (i) => setState(() => _selectedContact = i),
              ),
              const SizedBox(height: 12),
              NeumorphicTextField(
                hint: 'Account number or phone',
                icon: LucideIcons.landmark,
                controller: _account,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 24),
              AmountCard(controller: _amount),
              const SizedBox(height: 20),
              NeumorphicTextField(
                hint: 'Add a note (optional)',
                icon: LucideIcons.pencil,
                controller: _note,
              ),
              const SizedBox(height: 28),
              GestureDetector(
                onTap: () => showTransferSuccessDialog(context),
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
                  child: const Text(
                    'Send Money',
                    style: TextStyle(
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
