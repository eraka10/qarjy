import 'package:flutter/material.dart';

import '../logic/finance_calculator.dart';
import '../models/transaction_model.dart';
import '../services/finance_repository.dart';
import '../services/settings_service.dart';
import '../utils/categories.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_detail_screen.dart';

/// Барлық операциялар: іздеу, түр/категория бойынша сүзгі, сұрыптау
class TransactionsTab extends StatefulWidget {
  const TransactionsTab({
    super.key,
    required this.transactions,
    required this.repo,
  });

  final List<FinanceTransaction> transactions;
  final FinanceRepository repo;

  @override
  State<TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends State<TransactionsTab> {
  final _searchController = TextEditingController();
  final _settings = SettingsService();

  String _type = 'all'; // all / income / expense
  String? _category; // null — барлық категория
  SortMode _sort = SortMode.newest;

  @override
  void initState() {
    super.initState();
    _restoreFilter();
  }

  /// Соңғы таңдалған сүзгіні жергілікті жадтан қалпына келтіру
  Future<void> _restoreFilter() async {
    final saved = await _settings.loadTypeFilter();
    if (!mounted) return;
    setState(() => _type = saved);
  }

  void _changeType(String type) {
    setState(() {
      _type = type;
      _category = null;
    });
    _settings.saveTypeFilter(type);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = FinanceCalculator.sort(
      FinanceCalculator.filter(
        widget.transactions,
        query: _searchController.text,
        type: _type,
        category: _category,
        categoryName: (id) => categoryById(id).name,
      ),
      _sort,
    );
    final total = FinanceCalculator.balance(filtered);

    final categoryOptions = _type == 'income'
        ? incomeCategories
        : _type == 'expense'
            ? expenseCategories
            : [...expenseCategories, ...incomeCategories];

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Ескертпе немесе категория бойынша іздеу',
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
              isDense: true,
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Тазалау',
                      icon: const Icon(Icons.clear),
                      onPressed: () =>
                          setState(() => _searchController.clear()),
                    ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'all', label: Text('Барлығы')),
              ButtonSegment(value: 'income', label: Text('Кіріс')),
              ButtonSegment(value: 'expense', label: Text('Шығыс')),
            ],
            selected: {_type},
            onSelectionChanged: (s) => _changeType(s.first),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: DropdownButton<String?>(
                  isExpanded: true,
                  value: _category,
                  hint: const Text('Барлық категория'),
                  items: [
                    const DropdownMenuItem<String?>(
                        value: null, child: Text('Барлық категория')),
                    ...categoryOptions.map(
                      (c) => DropdownMenuItem<String?>(
                          value: c.id, child: Text(c.name)),
                    ),
                  ],
                  onChanged: (value) => setState(() => _category = value),
                ),
              ),
              PopupMenuButton<SortMode>(
                tooltip: 'Сұрыптау',
                icon: const Icon(Icons.sort),
                initialValue: _sort,
                onSelected: (mode) => setState(() => _sort = mode),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                      value: SortMode.newest, child: Text('Алдымен жаңалары')),
                  PopupMenuItem(
                      value: SortMode.oldest, child: Text('Алдымен ескілері')),
                  PopupMenuItem(
                      value: SortMode.amountDesc,
                      child: Text('Сома: үлкенінен')),
                  PopupMenuItem(
                      value: SortMode.amountAsc,
                      child: Text('Сома: кішісінен')),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Табылды: ${filtered.length}'),
              Text('Нәтиже: ${formatMoney(total)}'),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const EmptyView(
                  icon: Icons.search_off,
                  text: 'Операция табылмады',
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final t = filtered[index];
                    return TransactionTile(
                      transaction: t,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => TransactionDetailScreen(
                              transaction: t, repo: widget.repo),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
