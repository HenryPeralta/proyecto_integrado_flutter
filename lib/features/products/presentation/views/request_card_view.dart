import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/widgets/neumorphic_text_field.dart';
import '../../../home/presentation/widgets/neumorphic_container.dart';
import '../../../services/presentation/widgets/provider_dropdown.dart';
import '../../../transfer/presentation/widgets/transfer_success_dialog.dart';
import '../../domain/entities/card_product.dart';
import '../widgets/benefits_card.dart';
import '../widgets/card_carousel.dart';
import '../widgets/card_type_tabs.dart';

class RequestCardView extends StatefulWidget {
  const RequestCardView({super.key});

  @override
  State<RequestCardView> createState() => _RequestCardViewState();
}

class _RequestCardViewState extends State<RequestCardView> {
  static const _addresses = ['Home - Main Street 123', 'Work - Park Avenue 45'];

  final _name = TextEditingController(text: 'John Doe');
  final _income = TextEditingController();
  CardType _type = CardType.debit;
  int _index = 0;

  List<CardProduct> get _products => CardProduct.of(_type);
  String? _address = _addresses.first;

  @override
  void dispose() {
    _name.dispose();
    _income.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          child: Column(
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
                        'Request a Card',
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
              CardTypeTabs(
                selected: _type,
                onChanged: (t) => setState(() {
                  _type = t;
                  _index = 0;
                }),
              ),
              const SizedBox(height: 16),
              ListenableBuilder(
                listenable: _name,
                builder: (_, _) => CardCarousel(
                  key: ValueKey(_type),
                  products: _products,
                  holder: _name.text.trim(),
                  onPageChanged: (i) => setState(() => _index = i),
                ),
              ),
              const SizedBox(height: 16),
              BenefitsCard(benefits: _products[_index].benefits),
              const SizedBox(height: 24),
              NeumorphicTextField(
                hint: 'Name on Card',
                icon: LucideIcons.user,
                controller: _name,
              ),
              const SizedBox(height: 18),
              ProviderDropdown(
                value: _address,
                items: _addresses,
                icon: LucideIcons.mapPin,
                hint: 'Delivery Address',
                onChanged: (v) => setState(() => _address = v),
              ),
              if (_type == CardType.credit) ...[
                const SizedBox(height: 18),
                NeumorphicTextField(
                  hint: 'Monthly Income',
                  icon: LucideIcons.banknote,
                  controller: _income,
                  keyboardType: TextInputType.number,
                ),
              ],
              const SizedBox(height: 28),
              GestureDetector(
                onTap: () => showTransferSuccessDialog(
                  context,
                  title: 'Application Sent!',
                  subtitle:
                      'We are reviewing your request and will notify you soon',
                  gradientButton: true,
                ),
                child: Container(
                  height: 56,
                  width: double.infinity,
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
                    'Submit Application',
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
