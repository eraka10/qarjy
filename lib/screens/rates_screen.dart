import 'package:flutter/material.dart';

import '../models/exchange_rates.dart';
import '../services/rates_service.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

/// REST API арқылы валюта бағамдары және теңгені айырбастау калькуляторы
class RatesScreen extends StatefulWidget {
  const RatesScreen({super.key});

  @override
  State<RatesScreen> createState() => _RatesScreenState();
}

class _RatesScreenState extends State<RatesScreen> {
  final _service = RatesService();
  final _amountController = TextEditingController(text: '10000');
  late Future<ExchangeRates> _future = _service.fetchRates();

  static const Map<String, String> _currencies = {
    'USD': 'АҚШ доллары',
    'EUR': 'Еуро',
    'RUB': 'Ресей рублі',
    'CNY': 'Қытай юані',
    'KGS': 'Қырғыз сомы',
    'UZS': 'Өзбек сумы',
  };

  void _reload() => setState(() => _future = _service.fetchRates());

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Валюта бағамдары'),
        actions: [
          IconButton(
            tooltip: 'Жаңарту',
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
        ],
      ),
      body: FutureBuilder<ExchangeRates>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: friendlyError(snapshot.error!),
              onRetry: _reload,
            );
          }
          final rates = snapshot.data!;
          final tenge = parseAmount(_amountController.text) ?? 0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Теңгедегі сома',
                  suffixText: '₸',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              ..._currencies.entries.map((entry) {
                final perUnit = rates.tengePer(entry.key);
                final converted = rates.convertFromTenge(tenge, entry.key);
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text(entry.key.substring(0, 2)),
                    ),
                    title: Text('${entry.key} · ${entry.value}'),
                    subtitle: Text(perUnit == null
                        ? 'Бағам жоқ'
                        : '1 ${entry.key} = ${perUnit.toStringAsFixed(2)} ₸'),
                    trailing: Text(
                      converted == null
                          ? '—'
                          : '${converted.toStringAsFixed(2)} ${entry.key}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              Text(
                'Дереккөз: open.er-api.com\nЖаңартылған: ${rates.updatedAt}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          );
        },
      ),
    );
  }
}
