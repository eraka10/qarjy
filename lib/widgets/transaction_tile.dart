import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../utils/categories.dart';
import '../utils/formatters.dart';

/// Тізімдегі бір операцияның карточкасы
class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.transaction, this.onTap});

  final FinanceTransaction transaction;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final category = categoryById(transaction.category);
    final sign = transaction.isIncome ? '+' : '−';
    final amountColor =
        transaction.isIncome ? Colors.green.shade700 : Colors.red.shade700;

    return Card(
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: category.color.withValues(alpha: 0.15),
          child: Icon(category.icon, color: category.color),
        ),
        title: Text(category.name),
        subtitle: Text(
          transaction.note.isEmpty
              ? formatDate(transaction.date)
              : '${formatDate(transaction.date)} · ${transaction.note}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          '$sign${formatMoney(transaction.amount)}',
          style: TextStyle(color: amountColor, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
