import 'dart:async';

import 'package:flutter/material.dart';

import '../logic/finance_calculator.dart';
import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import '../services/finance_repository.dart';
import '../utils/categories.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../widgets/common_widgets.dart';
import 'dashboard_tab.dart' show statusColor, statusText;

/// Бюджетті жоспарлау: шығыс категорияларына айлық лимит қою
class BudgetTab extends StatelessWidget {
  const BudgetTab({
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

  Budget? _budgetFor(String category) {
    for (final b in budgets) {
      if (b.category == category) return b;
    }
    return null;
  }

  Future<void> _editBudget(BuildContext context, FinanceCategory category) async {
    final current = _budgetFor(category.id);
    final result = await showDialog<_BudgetDialogResult>(
      context: context,
      builder: (_) => _BudgetDialog(category: category, current: current),
    );
    if (result == null || !context.mounted) return;

    try {
      if (result.delete) {
        await repo.deleteBudget(category.id);
      } else {
        await repo.saveBudget(Budget(category: category.id, limit: result.limit));
      }
    } on TimeoutException {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(offlineSavedMessage)));
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(friendlyError(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final monthItems = FinanceCalculator.forMonth(transactions, month);
    final byCategory = FinanceCalculator.expenseByCategory(monthItems);
    final totalLimit = budgets.fold(0.0, (sum, b) => sum + b.limit);
    final totalSpent =
        budgets.fold(0.0, (sum, b) => sum + (byCategory[b.category] ?? 0));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        MonthSelector(month: month, onChanged: onMonthChanged),
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                title: 'Жалпы лимит',
                value: formatMoney(totalLimit),
                icon: Icons.flag_outlined,
                color: Colors.blue.shade700,
              ),
            ),
            Expanded(
              child: SummaryCard(
                title: 'Қалды',
                value: formatMoney(totalLimit - totalSpent),
                icon: Icons.account_balance_wallet_outlined,
                color: totalLimit - totalSpent >= 0
                    ? Colors.green.shade700
                    : Colors.red,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Text('Лимитті қою немесе өзгерту үшін категорияны басыңыз'),
        ),
        ...expenseCategories.map((category) {
          final budget = _budgetFor(category.id);
          final spent = byCategory[category.id] ?? 0;

          if (budget == null) {
            return Card(
              child: ListTile(
                leading: Icon(category.icon, color: category.color),
                title: Text(category.name),
                subtitle: Text('Лимит қойылмаған · шығыс ${formatMoney(spent)}'),
                trailing: const Icon(Icons.add_circle_outline),
                onTap: () => _editBudget(context, category),
              ),
            );
          }

          final status = FinanceCalculator.budgetStatus(spent, budget.limit);
          final remaining = budget.limit - spent;
          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => _editBudget(context, category),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PercentBar(
                      icon: category.icon,
                      label: category.name,
                      amountText:
                          '${formatMoney(spent)} / ${formatMoney(budget.limit)}',
                      percent: FinanceCalculator.percentOf(spent, budget.limit),
                      color: statusColor(status),
                    ),
                    Text(
                      remaining >= 0
                          ? '${statusText(status)} · қалды ${formatMoney(remaining)}'
                          : '${statusText(status)} · артық ${formatMoney(-remaining)}',
                      style: TextStyle(color: statusColor(status)),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _BudgetDialogResult {
  const _BudgetDialogResult({this.limit = 0, this.delete = false});

  final double limit;
  final bool delete;
}

/// Лимитті енгізу диалогы (валидациясымен)
class _BudgetDialog extends StatefulWidget {
  const _BudgetDialog({required this.category, this.current});

  final FinanceCategory category;
  final Budget? current;

  @override
  State<_BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<_BudgetDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller = TextEditingController(
    text: widget.current == null ? '' : widget.current!.limit.round().toString(),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      _BudgetDialogResult(limit: parseAmount(_controller.text)!),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.category.name}: айлық лимит'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(
            labelText: 'Лимит',
            suffixText: '₸',
            border: OutlineInputBorder(),
          ),
          validator: Validators.amount,
        ),
      ),
      actions: [
        if (widget.current != null)
          TextButton(
            onPressed: () => Navigator.pop(
                context, const _BudgetDialogResult(delete: true)),
            child: const Text('Жою'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Болдырмау'),
        ),
        FilledButton(onPressed: _save, child: const Text('Сақтау')),
      ],
    );
  }
}
