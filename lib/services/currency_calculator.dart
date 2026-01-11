import 'dart:math';

/// منطق حساب العملة السورية الجديدة والقديمة
/// العملة الجديدة = العملة القديمة / 100

const List<int> NEW_CURRENCY_DENOMINATIONS = [500, 200, 100, 50, 25, 10];
const List<int> OLD_CURRENCY_DENOMINATIONS = [5000, 2000, 1000, 500];
const int CONVERSION_RATE = 100; // 1 جديدة = 100 قديمة

/// تحويل من العملة الجديدة إلى القديمة
int convertNewToOld(int newCurrency) {
  return newCurrency * CONVERSION_RATE;
}

/// تحويل من العملة القديمة إلى الجديدة
int convertOldToNew(int oldCurrency) {
  return (oldCurrency / CONVERSION_RATE).round();
}

/// تنسيق الأرقام بالعربية مع فواصل آلاف
String formatNumber(int num) {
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

/// التحقق من صحة المدخلات
String? validateInput(int priceInNew, int paidInOld) {
  if (priceInNew <= 0) {
    return 'المبلغ المراد دفعه يجب أن يكون أكبر من صفر';
  }
  if (paidInOld <= 0) {
    return 'المبلغ المدفوع يجب أن يكون أكبر من صفر';
  }
  return null;
}

class Denomination {
  final int value;
  final int count;
  final String? imageVariant;
  final String currencyType; // 'new' or 'old'

  Denomination({
    required this.value,
    required this.count,
    this.imageVariant,
    required this.currencyType,
  });

  int get total => value * count;
  
  String get imagePath {
    if (currencyType == 'new') {
      return 'assets/currency/new/$value.jpg';
    } else {
      String fileName = value.toString();
      if (imageVariant != null) {
        fileName += '_$imageVariant';
      }
      return 'assets/currency/old/$fileName.jpg';
    }
  }
}

class ChangeSuggestion {
  final String id;
  final List<Denomination> newDenominations;
  final List<Denomination> oldDenominations;
  final String description;

  ChangeSuggestion({
    required this.id,
    required this.newDenominations,
    required this.oldDenominations,
    required this.description,
  });
}

class SmartSuggestion {
  final String id;
  final String type; // 'add_to_new' or 'add_to_old'
  final int additionalAmount;
  final int additionalAmountInOld;
  final int newTotalChange;
  final int oldTotalChange;
  final List<Denomination> newDenominations;
  final List<Denomination> oldDenominations;
  final String description;

  SmartSuggestion({
    required this.id,
    required this.type,
    required this.additionalAmount,
    required this.additionalAmountInOld,
    required this.newTotalChange,
    required this.oldTotalChange,
    required this.newDenominations,
    required this.oldDenominations,
    required this.description,
  });
}

class CurrencyChange {
  final int newCurrency;
  final int oldCurrency;
  final List<ChangeSuggestion> suggestions;
  final List<SmartSuggestion> smartSuggestions;

  CurrencyChange({
    required this.newCurrency,
    required this.oldCurrency,
    required this.suggestions,
    required this.smartSuggestions,
  });
}

/// حساب الفرق والاقتراحات
CurrencyChange? calculateChange(int priceInNew, int paidInOld) {
  final priceInOld = convertNewToOld(priceInNew);

  if (paidInOld < priceInOld) {
    return null;
  }

  final changeInOld = paidInOld - priceInOld;
  final changeInNew = convertOldToNew(changeInOld);

  if (changeInOld == 0) {
    return CurrencyChange(
      newCurrency: 0,
      oldCurrency: 0,
      suggestions: [],
      smartSuggestions: [],
    );
  }

  final suggestions = _generateSuggestions(changeInNew, changeInOld);
  final smartSuggestions = _generateSmartSuggestions(changeInNew, changeInOld);

  return CurrencyChange(
    newCurrency: changeInNew,
    oldCurrency: changeInOld,
    suggestions: suggestions,
    smartSuggestions: smartSuggestions,
  );
}

List<ChangeSuggestion> _generateSuggestions(int changeInNew, int changeInOld) {
  final suggestions = <ChangeSuggestion>[];

  // الاقتراح الأول: باستخدام العملة الجديدة فقط (Greedy Algorithm)
  final newDenoms = _getOptimalDenominations(changeInNew, NEW_CURRENCY_DENOMINATIONS, 'new');
  if (newDenoms.isNotEmpty && _sumDenominations(newDenoms) == changeInNew) {
    suggestions.add(ChangeSuggestion(
      id: 'suggestion_1',
      newDenominations: newDenoms,
      oldDenominations: [],
      description: 'باستخدام العملة الجديدة',
    ));
  }

  // الاقتراح الثاني: باستخدام العملة القديمة فقط (Greedy Algorithm)
  final oldDenoms = _getOptimalDenominations(changeInOld, OLD_CURRENCY_DENOMINATIONS, 'old');
  if (oldDenoms.isNotEmpty && _sumDenominations(oldDenoms) == changeInOld) {
    // التعامل مع فئة 500 قديمة (التبديل بين الشكلين)
    final processedOldDenoms = oldDenoms.map((d) {
      if (d.value == 500) {
        // استخدام التناوب أو العشوائية كما في البرومبت
        bool useV2 = Random().nextBool();
        return Denomination(
          value: d.value,
          count: d.count,
          currencyType: 'old',
          imageVariant: useV2 ? 'v2' : null,
        );
      }
      return d;
    }).toList();

    suggestions.add(ChangeSuggestion(
      id: 'suggestion_2',
      newDenominations: [],
      oldDenominations: processedOldDenoms,
      description: 'باستخدام العملة القديمة',
    ));
  }

  return suggestions;
}

List<SmartSuggestion> _generateSmartSuggestions(int changeInNew, int changeInOld) {
  final suggestions = <SmartSuggestion>[];

  // محرك الاقتراحات الذكية: فحص (Change % 10)
  int remainder = changeInNew % 10;
  if (remainder != 0) {
    // اقتراح الإكمال لأقرب فئة كبرى (10, 25, 50)
    final targets = [10, 25, 50];
    for (int target in targets) {
      if (target > remainder) {
        int needed = target - remainder;
        int newTotal = changeInNew + needed;
        
        final newDenoms = _getOptimalDenominations(newTotal, NEW_CURRENCY_DENOMINATIONS, 'new');
        if (_sumDenominations(newDenoms) == newTotal) {
          suggestions.add(SmartSuggestion(
            id: 'smart_$target',
            type: 'add_to_new',
            additionalAmount: needed,
            additionalAmountInOld: convertNewToOld(needed),
            newTotalChange: newTotal,
            oldTotalChange: convertNewToOld(newTotal),
            newDenominations: newDenoms,
            oldDenominations: [],
            description: 'أضف $needed ليرة جديدة لتحصل على $newTotal ليرة ترجيع (فئات كاملة)',
          ));
        }
      }
    }
  }

  return suggestions;
}

int _sumDenominations(List<Denomination> denoms) {
  return denoms.fold(0, (sum, d) => sum + d.total);
}

List<Denomination> _getOptimalDenominations(int amount, List<int> denominations, String type) {
  if (amount == 0) return [];

  final result = <Denomination>[];
  var remaining = amount;

  // Greedy Algorithm
  for (final denom in denominations) {
    if (remaining >= denom) {
      final count = remaining ~/ denom;
      result.add(Denomination(value: denom, count: count, currencyType: type));
      remaining -= count * denom;
    }
  }

  return remaining == 0 ? result : [];
}
