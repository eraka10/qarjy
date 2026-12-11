import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/budget_model.dart';
import '../models/transaction_model.dart';
import '../services/finance_repository.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import 'analytics_tab.dart';
import 'budget_tab.dart';
import 'dashboard_tab.dart';
import 'rates_screen.dart';
import 'settings_screen.dart';
import 'transaction_form_screen.dart';
import 'transactions_tab.dart';

/// Басты экран: төменгі навигация және 4 бөлім.
/// Firestore деректері осы жерде бір рет тыңдалып, бөлімдерге беріледі.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.user});

  final User user;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final FinanceRepository _repo;
  StreamSubscription<List<FinanceTransaction>>? _transactionsSub;
  StreamSubscription<List<Budget>>? _budgetsSub;

  List<FinanceTransaction> _transactions = [];
  List<Budget> _budgets = [];
  bool _loading = true;
  String? _error;

  int _tabIndex = 0;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  static const List<String> _titles = [
    'Басты бет',
    'Операциялар',
    'Талдау',
    'Бюджет',
  ];

  @override
  void initState() {
    super.initState();
    _repo = FinanceRepository(widget.user.uid);
    _subscribe();
  }

  /// Қатеден кейін «Қайталау» басылғанда қайта жазылу
  void _retry() {
    setState(() {
      _loading = true;
      _error = null;
    });
    _subscribe();
  }

  /// Firestore-дағы операциялар мен бюджеттерді нақты уақытта тыңдау
  void _subscribe() {
    _transactionsSub?.cancel();
    _budgetsSub?.cancel();

    _transactionsSub = _repo.watchTransactions().listen(
      (items) => setState(() {
        _transactions = items;
        _loading = false;
        _error = null;
      }),
      onError: (Object e) => setState(() {
        _loading = false;
        _error = friendlyError(e);
      }),
    );

    _budgetsSub = _repo.watchBudgets().listen(
      (items) => setState(() => _budgets = items),
      onError: (Object e) => setState(() => _error = friendlyError(e)),
    );
  }

  @override
  void dispose() {
    _transactionsSub?.cancel();
    _budgetsSub?.cancel();
    super.dispose();
  }

  void _changeMonth(DateTime month) => setState(() => _month = month);

  void _openForm() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TransactionFormScreen(repo: _repo)),
    );
  }

  Widget _buildBody() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return ErrorView(message: _error!, onRetry: _retry);

    switch (_tabIndex) {
      case 0:
        return DashboardTab(
          transactions: _transactions,
          budgets: _budgets,
          month: _month,
          onMonthChanged: _changeMonth,
          repo: _repo,
        );
      case 1:
        return TransactionsTab(transactions: _transactions, repo: _repo);
      case 2:
        return AnalyticsTab(
          transactions: _transactions,
          month: _month,
          onMonthChanged: _changeMonth,
        );
      default:
        return BudgetTab(
          transactions: _transactions,
          budgets: _budgets,
          month: _month,
          onMonthChanged: _changeMonth,
          repo: _repo,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_tabIndex]),
        actions: [
          IconButton(
            tooltip: 'Валюта бағамдары',
            icon: const Icon(Icons.currency_exchange),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RatesScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Баптаулар',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SettingsScreen(user: widget.user, repo: _repo),
              ),
            ),
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: _tabIndex <= 1
          ? FloatingActionButton.extended(
              onPressed: _openForm,
              icon: const Icon(Icons.add),
              label: const Text('Операция'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Басты'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'Операциялар'),
          NavigationDestination(
              icon: Icon(Icons.pie_chart_outline),
              selectedIcon: Icon(Icons.pie_chart),
              label: 'Талдау'),
          NavigationDestination(
              icon: Icon(Icons.savings_outlined),
              selectedIcon: Icon(Icons.savings),
              label: 'Бюджет'),
        ],
      ),
    );
  }
}
