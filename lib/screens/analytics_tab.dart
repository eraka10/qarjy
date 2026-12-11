import 'package:flutter/material.dart';

import '../logic/finance_calculator.dart';
import '../models/transaction_model.dart';
import '../utils/categories.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import '../widgets/month_bar_chart.dart';

/// Шығындарды талдау: категориялар үлесі, жинақ, болжам, 6 айлық диаграмма
class AnalyticsTab extends StatelessWidget {
  const AnalyticsTab({
    super.key,
    required this.transactions,
    required this.month,
    required this.onMonthChanged,
  });

  final List<FinanceTransaction> transactions;
  final DateTime month;
  final ValueChanged<DateTime> onMonthChanged;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final monthItems = FinanceCalculator.forMonth(transactions, month);
    final expense = FinanceCalculator.totalExpense(monthItems);
    final byCategory = FinanceCalculator.expenseByCategory(monthItems);
    final savings = FinanceCalculator.savingsRate(monthItems);
    final daily =
        FinanceCalculator.dailyAverageExpense(transactions, month, today);
    final forecast =
        FinanceCalculator.forecastMonthExpense(transactions, month, today);
    final totals = FinanceCalculator.monthlyTotals(transactions, month, 6);
    final titleStyle = Theme.of(context).textTheme.titleMedium;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        MonthSelector(month: month, onChanged: onMonthChanged),
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                title: 'Жинақ үлесі',
                value: '${savings.toStringAsFixed(0)}%',
                icon: Icons.savings_outlined,
                color: savings >= 0 ? Colors.green.shade700 : Colors.red,
              ),
            ),
            Expanded(
              child: SummaryCard(
                title: 'Күніне орташа',
                value: formatMoney(daily),
                icon: Icons.today,
                color: Colors.blue.shade700,
              ),
            ),
            Expanded(
              child: SummaryCard(
                title: 'Ай соңына болжам',
                value: formatMoney(forecast),
                icon: Icons.trending_up,
                color: Colors.deepPurple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Шығыс категориялар бойынша', style: titleStyle),
                Text('Барлығы: ${formatMoney(expense)}'),
                const SizedBox(height: 8),
                if (byCategory.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('Бұл айда шығыс жоқ'),
                  )
                else
                  ...byCategory.entries.map((entry) {
                    final category = categoryById(entry.key);
                    return PercentBar(
                      icon: category.icon,
                      label: category.name,
                      amountText: formatMoney(entry.value),
                      percent: FinanceCalculator.percentOf(entry.value, expense),
                      color: category.color,
                    );
                  }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Соңғы 6 ай', style: titleStyle),
                const SizedBox(height: 12),
                MonthBarChart(totals: totals),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
