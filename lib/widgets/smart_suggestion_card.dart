import 'package:flutter/material.dart';
import '../services/currency_calculator.dart';

class SmartSuggestionCard extends StatelessWidget {
  final SmartSuggestion suggestion;
  final int index;

  const SmartSuggestionCard({
    Key? key,
    required this.suggestion,
    required this.index,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFd4af37).withOpacity(0.1),
        border: Border.all(color: const Color(0xFFd4af37).withOpacity(0.5)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lightbulb,
                color: Color(0xFFd4af37),
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  suggestion.description,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFFd4af37),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (suggestion.newDenominations.isNotEmpty) ...[
            _buildDenominationsList(
              'الترجيع بالعملة الجديدة:',
              suggestion.newDenominations,
            ),
            const SizedBox(height: 8),
          ],
          if (suggestion.oldDenominations.isNotEmpty) ...[
            _buildDenominationsList(
              'الترجيع بالعملة القديمة:',
              suggestion.oldDenominations,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDenominationsList(
    String label,
    List<Denomination> denominations,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: denominations.map((denom) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFd4af37).withOpacity(0.2),
                border: Border.all(color: const Color(0xFFd4af37).withOpacity(0.5)),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                '${denom.count} × ${formatNumber(denom.value)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFd4af37),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
