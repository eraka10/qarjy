/// Шығыс категориясына арналған айлық бюджет лимиті.
/// Firestore-да users/{uid}/budgets/{category} құжаты ретінде сақталады.
class Budget {
  final String category;
  final double limit;

  const Budget({required this.category, required this.limit});

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      category: json['category'] as String? ?? 'other',
      limit: (json['limit'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'category': category,
        'limit': limit,
      };
}
