import 'package:flutter/material.dart';

import '../logic/finance_calculator.dart';
import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import '../services/finance_repository.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_detail_screen.dart';

/// Басты бет: жалпы баланс, айдың кірісі мен шығысы, бюджет күйі, соңғы операциялар
class DashboardTab extends StatelessWidget {
  const DashboardTab({
    super.key,
    required this.transactions,
    required this.budgets,
    required this.month,
    required this.onMonthChanged,
    required this.repo,
  });

  final List<FinanceTransaction> transactions;
  final List<Budget> budgets;
  final DateTime month;
  final ValueChanged<DateTime> onMonthChanged;
  final FinanceRepository repo;

  @override
  Widget build(BuildContext context) {
    final monthItems = FinanceCalculator.forMonth(transactions, month);
    final income = FinanceCalculator.totalIncome(monthItems);
    final expense = FinanceCalculator.totalExpense(monthItems);
    final balance = FinanceCalculator.balance(transactions);

    // Бюджет: барлық лимиттердің қосындысы және сол категориялардағы шығыс
    final byCategory = FinanceCalculator.expenseByCategory(monthItems);
    final totalLimit = budgets.fold(0.0, (sum, b) => sum + b.limit);
    final spentInBudgets =
        budgets.fold(0.0, (sum, b) => sum + (byCategory[b.category] ?? 0));
    final status = FinanceCalculator.budgetStatus(spentInBudgets, totalLimit);

    final recent = monthItems.take(5).toList();
    final colors = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        // Жалпы баланс
        Card(
          color: colors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Жалпы баланс',
                    style: TextStyle(color: colors.onPrimaryContainer)),
                const SizedBox(height: 6),
                Text(
                  formatMoney(balance),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.onPrimaryContainer,
                      ),
                ),
              ],
            ),
          ),
        ),
        MonthSelector(month: month, onChanged: onMonthChanged),
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                title: 'Кіріс',
                value: formatMoney(income),
                icon: Icons.arrow_downward,
                color: Colors.green.shade700,
              ),
            ),
            Expanded(
              child: SummaryCard(
                title: 'Шығыс',
                value: formatMoney(expense),
                icon: Icons.arrow_upward,
                color: Colors.red.shade700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (totalLimit > 0)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: PercentBar(
                icon: Icons.savings,
                label: 'Айлық бюджет: ${formatMoney(totalLimit)}',
                amountText: formatMoney(spentInBudgets),
                percent:
                    FinanceCalculator.percentOf(spentInBudgets, totalLimit),
                color: statusColor(status),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Text('Соңғы операциялар',
            style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        if (recent.isEmpty)
          const EmptyView(
            icon: Icons.receipt_long_outlined,
            text: 'Бұл айда операция жоқ.\n«+ Операция» батырмасымен қосыңыз.',
          )
        else
          ...recent.map(
            (t) => TransactionTile(
              transaction: t,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      TransactionDetailScreen(transaction: t, repo: repo),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Бюджет күйіне сәйкес түс (күй мәтінмен де көрсетіледі)
Color statusColor(BudgetStatus status) => switch (status) {
      BudgetStatus.normal => Colors.green,
      BudgetStatus.warning => Colors.orange,
      BudgetStatus.exceeded => Colors.red,
    };

String statusText(BudgetStatus status) => switch (status) {
      BudgetStatus.normal => 'Қалыпты',
      BudgetStatus.warning => 'Лимитке жақын',
      BudgetStatus.exceeded => 'Лимиттен асты!',
    };
