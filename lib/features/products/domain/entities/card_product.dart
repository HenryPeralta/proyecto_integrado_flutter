import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

enum CardType {
  debit('Debit Card'),
  credit('Credit Card');

  final String label;
  const CardType(this.label);
}

class CardProduct {
  final String name;
  final CardType type;
  final List<String> benefits;
  final Color background;
  final List<Color> blob;
  final Color textColor;
  final Color subTextColor;

  const CardProduct({
    required this.name,
    required this.type,
    required this.benefits,
    this.background = AppColors.background,
    this.blob = const [AppColors.amber, AppColors.orange],
    this.textColor = AppColors.textPrimary,
    this.subTextColor = AppColors.textSecondary,
  });

  static const all = <CardProduct>[
    CardProduct(
      name: 'Standard Debit',
      type: CardType.debit,
      benefits: [
        'No annual maintenance fee',
        'Instant virtual card activation',
        'Global contactless payments',
      ],
    ),
    CardProduct(
      name: 'Silver Credit',
      type: CardType.credit,
      benefits: [
        'No annual fee the first year',
        '1% cashback on every purchase',
        'Contactless payments worldwide',
      ],
      blob: [Color(0xFFD9D9DE), Color(0xFF9EA3AD)],
    ),
    CardProduct(
      name: 'Gold Credit',
      type: CardType.credit,
      benefits: [
        '2% cashback on every purchase',
        'Travel insurance included',
        'Priority customer support',
      ],
    ),
    CardProduct(
      name: 'Black Credit',
      type: CardType.credit,
      benefits: [
        '3% cashback on every purchase',
        'Airport lounge access',
        '24/7 personal concierge',
      ],
      background: Color(0xFF2B2420),
      blob: [Color(0xFF6B5A50), Color(0xFF3A2F29)],
      textColor: Color(0xFFF3EFEA),
      subTextColor: Color(0xFFB8AAA0),
    ),
    CardProduct(
      name: 'Diamond Credit',
      type: CardType.credit,
      benefits: [
        '5% cashback on every purchase',
        'Unlimited lounge access for 2',
        'Dedicated relationship manager',
      ],
      blob: [Color(0xFFB8E6F0), Color(0xFF6FB7D6)],
    ),
  ];

  static List<CardProduct> of(CardType type) =>
      all.where((p) => p.type == type).toList();
}
