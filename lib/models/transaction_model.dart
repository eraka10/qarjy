/// Операция түрлері
class TransactionType {
  static const String income = 'income'; // Кіріс
  static const String expense = 'expense'; // Шығыс
}

/// Кіріс немесе шығыс операциясының деректер моделі.
/// Firestore-да users/{uid}/transactions/{id} құжаты ретінде сақталады.
class FinanceTransaction {
  final String id;
  final String type;
  final double amount;
  final String category;
  final String note;
  final DateTime date;

  const FinanceTransaction({
    this.id = '',
    required this.type,
    required this.amount,
    required this.category,
    this.note = '',
    required this.date,
  });

  bool get isIncome => type == TransactionType.income;

  /// JSON (Map) → Dart объектісі (десериализация)
  factory FinanceTransaction.fromJson(Map<String, dynamic> json,
      {String id = ''}) {
    return FinanceTransaction(
      id: id,
      type: json['type'] as String? ?? TransactionType.expense,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      category: json['category'] as String? ?? 'other',
      note: json['note'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
    );
  }

  /// Dart объектісі → JSON (Map) (сериализация)
  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'amount': amount,
      'category': category,
      'note': note,
      'date': date.toIso8601String(),
    };
  }
}
