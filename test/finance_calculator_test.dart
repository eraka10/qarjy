import 'package:flutter_test/flutter_test.dart';
import 'package:qarjy/logic/finance_calculator.dart';
import 'package:qarjy/models/transaction_model.dart';

FinanceTransaction tx(String type, double amount, String category, DateTime date,
        {String note = ''}) =>
    FinanceTransaction(
        type: type, amount: amount, category: category, note: note, date: date);

void main() {
  final dec = DateTime(2026, 12);
  final items = [
    tx(TransactionType.income, 300000, 'salary', DateTime(2026, 12, 1)),
    tx(TransactionType.expense, 50000, 'food', DateTime(2026, 12, 2), note: 'Magnum'),
    tx(TransactionType.expense, 20000, 'transport', DateTime(2026, 12, 3)),
    tx(TransactionType.expense, 30000, 'food', DateTime(2026, 12, 5)),
    tx(TransactionType.expense, 10000, 'fun', DateTime(2026, 11, 20)),
  ];

  group('Қорытынды есептеулер', () {
    test('Ай бойынша сүзгі', () {
      expect(FinanceCalculator.forMonth(items, dec).length, 4);
    });

    test('Кіріс, шығыс және баланс', () {
      final month = FinanceCalculator.forMonth(items, dec);
      expect(FinanceCalculator.totalIncome(month), 300000);
      expect(FinanceCalculator.totalExpense(month), 100000);
      expect(FinanceCalculator.balance(month), 200000);
      expect(FinanceCalculator.balance(items), 190000);
    });

    test('Категория бойынша топтау кему ретімен', () {
      final byCategory =
          FinanceCalculator.expenseByCategory(FinanceCalculator.forMonth(items, dec));
      expect(byCategory.keys.first, 'food');
      expect(byCategory['food'], 80000);
      expect(byCategory['transport'], 20000);
    });

    test('Жинақ үлесі', () {
      final month = FinanceCalculator.forMonth(items, dec);
      expect(FinanceCalculator.savingsRate(month), closeTo(66.67, 0.01));
      expect(FinanceCalculator.savingsRate([]), 0);
    });
  });

  group('Бюджет', () {
    test('Бюджет күйі', () {
      expect(FinanceCalculator.budgetStatus(50, 100), BudgetStatus.normal);
      expect(FinanceCalculator.budgetStatus(80, 100), BudgetStatus.warning);
      expect(FinanceCalculator.budgetStatus(120, 100), BudgetStatus.exceeded);
      expect(FinanceCalculator.budgetStatus(10, 0), BudgetStatus.normal);
    });

    test('Күнделікті орташа және болжам', () {
      final today = DateTime(2026, 12, 10);
      // Желтоқсанның 10 күнінде 100 000 ₸ шығыс → күніне 10 000 ₸
      expect(FinanceCalculator.dailyAverageExpense(items, dec, today), 10000);
      // 31 күн × 10 000 ₸
      expect(FinanceCalculator.forecastMonthExpense(items, dec, today), 310000);
      // Өткен ай толық есептеледі (30 күн)
      expect(FinanceCalculator.daysPassed(DateTime(2026, 11), today), 30);
      // Болашақ ай
      expect(FinanceCalculator.daysPassed(DateTime(2027, 1), today), 0);
    });

    test('Айлық қорытынды диаграмма үшін', () {
      final totals = FinanceCalculator.monthlyTotals(items, dec, 3);
      expect(totals.length, 3);
      expect(totals.last.month, dec);
      expect(totals[1].expense, 10000); // қараша
      expect(totals.first.month, DateTime(2026, 10));
    });
  });

  group('Іздеу, сүзгілеу, сұрыптау', () {
    test('Ескертпе бойынша іздеу', () {
      final result = FinanceCalculator.filter(items, query: 'magnum');
      expect(result.length, 1);
    });

    test('Түр және категория бойынша сүзгі', () {
      expect(FinanceCalculator.filter(items, type: 'income').length, 1);
      expect(FinanceCalculator.filter(items, type: 'expense', category: 'food').length, 2);
    });

    test('Сома бойынша сұрыптау', () {
      final sorted = FinanceCalculator.sort(items, SortMode.amountDesc);
      expect(sorted.first.amount, 300000);
      expect(sorted.last.amount, 10000);
    });
  });
}
