import 'package:flutter/material.dart';
import '../services/currency_calculator.dart';

class QuickAmountButtons extends StatelessWidget {
  final String currencyType; // 'new' or 'old'
  final Function(int) onAmountSelected;

  const QuickAmountButtons({
    Key? key,
    required this.currencyType,
    required this.onAmountSelected,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final amounts = currencyType == 'new'
        ? [10, 25, 50, 100, 200, 500]
        : [500, 1000, 2000, 5000, 10000, 50000];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'إدخال سريع',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: amounts
                .map((amount) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ElevatedButton(
                        onPressed: () => onAmountSelected(amount),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF428177),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        child: Text(
                          formatNumber(amount),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ))
                .toList(),
          ),
        ),
      ],
    );
  }
}
