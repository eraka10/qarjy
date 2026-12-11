import '../models/transaction_model.dart';

/// Бюджеттің орындалу күйі
enum BudgetStatus { normal, warning, exceeded }

/// Сұрыптау тәсілдері
enum SortMode { newest, oldest, amountDesc, amountAsc }

/// Бір айдың қорытындысы (диаграмма үшін)
class MonthTotal {
  final DateTime month;
  final double income;
  final double expense;

  const MonthTotal(this.month, this.income, this.expense);
}

/// Qarjy қосымшасының бизнес-логикасы: барлық есептеулер осы жерде.
/// Функциялар таза (pure), сондықтан оларды unit-тестпен оңай тексеруге болады.
class FinanceCalculator {
  /// Берілген айға жататын операциялар
  static List<FinanceTransaction> forMonth(
      List<FinanceTransaction> items, DateTime month) {
    return items
        .where((t) => t.date.year == month.year && t.date.month == month.month)
        .toList();
  }

  static double totalIncome(List<FinanceTransaction> items) => items
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  static double totalExpense(List<FinanceTransaction> items) => items
      .where((t) => !t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount);

  /// Баланс = кіріс − шығыс
  static double balance(List<FinanceTransaction> items) =>
      totalIncome(items) - totalExpense(items);

  /// Шығыстарды категория бойынша топтау (үлкенінен кішісіне қарай)
  static Map<String, double> expenseByCategory(
      List<FinanceTransaction> items) {
    final result = <String, double>{};
    for (final t in items.where((t) => !t.isIncome)) {
      result[t.category] = (result[t.category] ?? 0) + t.amount;
    }
    final entries = result.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entries);
  }

  /// part соманың total-дағы пайыздық үлесі
  static double percentOf(double part, double total) =>
      total <= 0 ? 0 : part / total * 100;

  /// Бюджет күйі: 80%-ға дейін қалыпты, 80–100% ескерту, 100%-дан асса — асып кетті
  static BudgetStatus budgetStatus(double spent, double limit) {
    if (limit <= 0) return BudgetStatus.normal;
    final percent = spent / limit * 100;
    if (percent > 100) return BudgetStatus.exceeded;
    if (percent >= 80) return BudgetStatus.warning;
    return BudgetStatus.normal;
  }

  static int daysInMonth(DateTime month) =>
      DateTime(month.year, month.month + 1, 0).day;

  /// Айдың өткен күндері (ағымдағы ай болса — бүгінге дейін)
  static int daysPassed(DateTime month, DateTime today) {
    final first = DateTime(month.year, month.month);
    final current = DateTime(today.year, today.month);
    if (first.isAfter(current)) return 0;
    if (first.isBefore(current)) return daysInMonth(month);
    return today.day;
  }

  /// Күніне орташа шығыс
  static double dailyAverageExpense(
      List<FinanceTransaction> items, DateTime month, DateTime today) {
    final days = daysPassed(month, today);
    if (days == 0) return 0;
    return totalExpense(forMonth(items, month)) / days;
  }

  /// Ай соңына дейінгі болжамды шығыс = күнделікті орташа × айдағы күн саны
  static double forecastMonthExpense(
      List<FinanceTransaction> items, DateTime month, DateTime today) {
    return dailyAverageExpense(items, month, today) * daysInMonth(month);
  }

  /// Жинақ үлесі: кірістің қанша пайызы сақталды
  static double savingsRate(List<FinanceTransaction> items) {
    final income = totalIncome(items);
    if (income <= 0) return 0;
    return (income - totalExpense(items)) / income * 100;
  }

  /// Соңғы [count] айдың кіріс/шығыс қорытындысы (ескісінен жаңасына)
  static List<MonthTotal> monthlyTotals(
      List<FinanceTransaction> items, DateTime lastMonth, int count) {
    return List.generate(count, (i) {
      final month = DateTime(lastMonth.year, lastMonth.month - (count - 1 - i));
      final monthItems = forMonth(items, month);
      return MonthTotal(month, totalIncome(monthItems), totalExpense(monthItems));
    });
  }

  /// Іздеу және сүзгілеу
  /// [type]: 'all', 'income' немесе 'expense'; [category]: null — барлығы
  static List<FinanceTransaction> filter(
    List<FinanceTransaction> items, {
    String query = '',
    String type = 'all',
    String? category,
    String Function(String categoryId)? categoryName,
  }) {
    final q = query.trim().toLowerCase();
    return items.where((t) {
      if (type != 'all' && t.type != type) return false;
      if (category != null && t.category != category) return false;
      if (q.isEmpty) return true;
      final name = categoryName?.call(t.category).toLowerCase() ?? '';
      return t.note.toLowerCase().contains(q) || name.contains(q);
    }).toList();
  }

  /// Сұрыптау (бастапқы тізім өзгермейді)
  static List<FinanceTransaction> sort(
      List<FinanceTransaction> items, SortMode mode) {
    final sorted = [...items];
    switch (mode) {
      case SortMode.newest:
        sorted.sort((a, b) => b.date.compareTo(a.date));
      case SortMode.oldest:
        sorted.sort((a, b) => a.date.compareTo(b.date));
      case SortMode.amountDesc:
        sorted.sort((a, b) => b.amount.compareTo(a.amount));
      case SortMode.amountAsc:
        sorted.sort((a, b) => a.amount.compareTo(b.amount));
    }
    return sorted;
  }
}
