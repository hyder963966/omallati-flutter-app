import 'package:flutter/material.dart';

class NumberTicker extends StatelessWidget {
  final int value;
  final TextStyle textStyle;
  final String suffix;

  const NumberTicker({
    super.key,
    required this.value,
    required this.textStyle,
    this.suffix = '',
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutExpo,
      builder: (context, val, child) {
        return Text(
          '${_formatNumber(val.toInt())} $suffix',
          style: textStyle,
        );
      },
    );
  }

  String _formatNumber(int num) {
    final englishNum = num.toString();
    final formatted = englishNum.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );

    const arabicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return formatted.split('').map((char) {
      if (char.codeUnitAt(0) >= 48 && char.codeUnitAt(0) <= 57) {
        return arabicDigits[int.parse(char)];
      }
      if (char == ',') {
        return '٬';
      }
      return char;
    }).join('');
  }
}
