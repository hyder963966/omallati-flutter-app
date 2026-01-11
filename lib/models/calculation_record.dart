class CalculationRecord {
  final String id;
  final int priceInNew;
  final int paidAmount;
  final String paymentCurrency; // 'new' or 'old'
  final int changeInNew;
  final int changeInOld;
  final DateTime timestamp;

  CalculationRecord({
    required this.id,
    required this.priceInNew,
    required this.paidAmount,
    required this.paymentCurrency,
    required this.changeInNew,
    required this.changeInOld,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'priceInNew': priceInNew,
      'paidAmount': paidAmount,
      'paymentCurrency': paymentCurrency,
      'changeInNew': changeInNew,
      'changeInOld': changeInOld,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory CalculationRecord.fromJson(Map<String, dynamic> json) {
    return CalculationRecord(
      id: json['id'] as String,
      priceInNew: json['priceInNew'] as int,
      paidAmount: json['paidAmount'] as int,
      paymentCurrency: json['paymentCurrency'] as String,
      changeInNew: json['changeInNew'] as int,
      changeInOld: json['changeInOld'] as int,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}
