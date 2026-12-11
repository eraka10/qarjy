import 'dart:async';

import 'package:flutter/material.dart';

import '../models/transaction_model.dart';
import '../services/finance_repository.dart';
import '../utils/categories.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';

/// Операция қосу (transaction == null) немесе өзгерту формасы
class TransactionFormScreen extends StatefulWidget {
  const TransactionFormScreen({super.key, required this.repo, this.transaction});

  final FinanceRepository repo;
  final FinanceTransaction? transaction;

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  String _type = TransactionType.expense;
  String? _category;
  DateTime _date = DateTime.now();
  bool _saving = false;

  bool get _isEdit => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final t = widget.transaction;
    if (t != null) {
      _type = t.type;
      _category = t.category;
      _date = t.date;
      _amountController.text =
          t.amount == t.amount.roundToDouble() ? t.amount.round().toString() : t.amount.toString();
      _noteController.text = t.note;
    }
  }

  void _changeType(String type) {
    setState(() {
      _type = type;
      _category = null; // кіріс пен шығыстың категориялары әртүрлі
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final transaction = FinanceTransaction(
      id: widget.transaction?.id ?? '',
      type: _type,
      amount: parseAmount(_amountController.text)!,
      category: _category!,
      note: _noteController.text.trim(),
      date: _date,
    );

    setState(() => _saving = true);
    String message = _isEdit ? 'Өзгерістер сақталды' : 'Операция қосылды';
    try {
      if (_isEdit) {
        await widget.repo.updateTransaction(transaction);
      } else {
        await widget.repo.addTransaction(transaction);
      }
    } on TimeoutException {
      message = offlineSavedMessage;
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(friendlyError(e))));
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = _type == TransactionType.income;
    final categories = categoriesForType(isIncome);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Операцияны өзгерту' : 'Жаңа операция'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: TransactionType.expense,
                    label: Text('Шығыс'),
                    icon: Icon(Icons.arrow_upward),
                  ),
                  ButtonSegment(
                    value: TransactionType.income,
                    label: Text('Кіріс'),
                    icon: Icon(Icons.arrow_downward),
                  ),
                ],
                selected: {_type},
                onSelectionChanged: (s) => _changeType(s.first),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Сома',
                  suffixText: '₸',
                  prefixIcon: Icon(Icons.payments_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: Validators.amount,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                // key: түр өзгергенде таңдау тазаланып, өріс қайта құрылады
                key: ValueKey(_type),
                initialValue: _category,
                decoration: const InputDecoration(
                  labelText: 'Категория',
                  prefixIcon: Icon(Icons.category_outlined),
                  border: OutlineInputBorder(),
                ),
                items: categories
                    .map((c) => DropdownMenuItem(
                          value: c.id,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(c.icon, color: c.color, size: 20),
                              const SizedBox(width: 8),
                              Text(c.name),
                            ],
                          ),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => _category = value),
                validator: Validators.category,
              ),
              const SizedBox(height: 16),
              ListTile(
                shape: RoundedRectangleBorder(
                  side: BorderSide(color: Theme.of(context).colorScheme.outline),
                  borderRadius: BorderRadius.circular(4),
                ),
                leading: const Icon(Icons.calendar_month),
                title: const Text('Күні'),
                subtitle: Text(formatDate(_date)),
                trailing: const Icon(Icons.edit_calendar),
                onTap: _pickDate,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _noteController,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Ескертпе (міндетті емес)',
                  prefixIcon: Icon(Icons.notes),
                  border: OutlineInputBorder(),
                ),
                validator: Validators.note,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.save),
                label: const Text('Сақтау'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
