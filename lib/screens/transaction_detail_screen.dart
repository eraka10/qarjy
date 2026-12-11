import 'dart:async';

import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/finance_repository.dart';
import '../utils/categories.dart';
import '../utils/formatters.dart';
import 'transaction_form_screen.dart';

/// Операцияның толық мәліметі: өзгерту және жою
class TransactionDetailScreen extends StatelessWidget {
  const TransactionDetailScreen({
    super.key,
    required this.transaction,
    required this.repo,
  });

  final FinanceTransaction transaction;
  final FinanceRepository repo;

  Future<void> _edit(BuildContext context) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            TransactionFormScreen(repo: repo, transaction: transaction),
      ),
    );
    // Өзгертілсе, жаңартылған тізімге ораламыз
    if (changed == true && context.mounted) Navigator.pop(context);
  }

  Future<void> _delete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Операцияны жою'),
        content: const Text('Бұл операцияны шынымен жойғыңыз келе ме?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Жоқ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Иә, жою'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    String message = 'Операция жойылды';
    try {
      await repo.deleteTransaction(transaction.id);
    } on TimeoutException {
      message = offlineSavedMessage;
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(friendlyError(e))));
      return;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final category = categoryById(transaction.category);
    final color =
        transaction.isIncome ? Colors.green.shade700 : Colors.red.shade700;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Операция'),
        actions: [
          IconButton(
            tooltip: 'Өзгерту',
            icon: const Icon(Icons.edit),
            onPressed: () => _edit(context),
          ),
          IconButton(
            tooltip: 'Жою',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: category.color.withValues(alpha: 0.15),
            child: Icon(category.icon, size: 36, color: category.color),
          ),
          const SizedBox(height: 16),
          Text(
            '${transaction.isIncome ? '+' : '−'}${formatMoney(transaction.amount)}',
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(color: color, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.swap_vert),
                  title: const Text('Түрі'),
                  trailing: Text(transaction.isIncome ? 'Кіріс' : 'Шығыс'),
                ),
                ListTile(
                  leading: const Icon(Icons.category_outlined),
                  title: const Text('Категория'),
                  trailing: Text(category.name),
                ),
                ListTile(
                  leading: const Icon(Icons.calendar_month),
                  title: const Text('Күні'),
                  trailing: Text(formatDate(transaction.date)),
                ),
                ListTile(
                  leading: const Icon(Icons.notes),
                  title: const Text('Ескертпе'),
                  subtitle: Text(
                      transaction.note.isEmpty ? '—' : transaction.note),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
