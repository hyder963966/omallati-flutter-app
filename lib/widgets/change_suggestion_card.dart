import 'package:flutter/material.dart';
import '../services/currency_calculator.dart';

class ChangeSuggestionCard extends StatelessWidget {
  final ChangeSuggestion suggestion;

  const ChangeSuggestionCard({
    Key? key,
    required this.suggestion,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF428177).withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance_wallet, color: Color(0xFF428177), size: 20),
              const SizedBox(width: 8),
              Text(
                suggestion.description,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: Color(0xFF428177),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (suggestion.newDenominations.isNotEmpty)
            _buildDenominationsGrid(context, suggestion.newDenominations),
          if (suggestion.oldDenominations.isNotEmpty)
            _buildDenominationsGrid(context, suggestion.oldDenominations),
        ],
      ),
    );
  }

  Widget _buildDenominationsGrid(BuildContext context, List<Denomination> denominations) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: denominations.map((denom) => _buildDenominationItem(context, denom)).toList(),
    );
  }

  Widget _buildDenominationItem(BuildContext context, Denomination denom) {
    return GestureDetector(
      onTap: () => _showCurrencyDetails(context, denom),
      child: Column(
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  denom.imagePath,
                  width: 100,
                  height: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 100,
                    height: 50,
                    color: Colors.grey[300],
                    child: const Icon(Icons.image_not_supported, size: 20),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: const BoxDecoration(
                    color: Color(0xFFd4af37),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                  ),
                  child: Text(
                    '×${denom.count}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${formatNumber(denom.value)} ل.س',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  void _showCurrencyDetails(BuildContext context, Denomination denom) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Image.asset(
                denom.imagePath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 200,
                  color: Colors.grey[200],
                  child: const Icon(Icons.image_not_supported, size: 50),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    'فئة ${formatNumber(denom.value)} ليرة ${denom.currencyType == 'new' ? 'جديدة' : 'قديمة'}',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF428177)),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'هذه العملة جزء من النظام النقدي السوري. يرجى التأكد من العلامات المائية والميزات الأمنية عند التداول.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF428177),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('إغلاق', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
