import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/card_product.dart';
import 'card_preview.dart';

class CardCarousel extends StatefulWidget {
  final List<CardProduct> products;
  final String holder;
  final ValueChanged<int> onPageChanged;

  const CardCarousel({
    super.key,
    required this.products,
    required this.holder,
    required this.onPageChanged,
  });

  @override
  State<CardCarousel> createState() => _CardCarouselState();
}

class _CardCarouselState extends State<CardCarousel> {
  static const _fraction = 0.88;
  final _controller = PageController(viewportFraction: _fraction);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final height = (c.maxWidth * _fraction - 16) / 1.75 + 24;
            return SizedBox(
              height: height,
              child: PageView.builder(
                controller: _controller,
                itemCount: widget.products.length,
                onPageChanged: (i) {
                  setState(() => _index = i);
                  widget.onPageChanged(i);
                },
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 20),
                  child: CardPreview(
                    product: widget.products[i],
                    holder: widget.holder,
                  ),
                ),
              ),
            );
          },
        ),
        if (widget.products.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < widget.products.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _index ? 18 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: i == _index
                        ? AppColors.orange
                        : AppColors.textSecondary.withValues(alpha: 0.35),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
