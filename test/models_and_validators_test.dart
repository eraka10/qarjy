import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:qarjy/models/budget_model.dart';
import 'package:qarjy/models/exchange_rates.dart';
import 'package:qarjy/models/transaction_model.dart';
import 'package:qarjy/utils/formatters.dart';
import 'package:qarjy/utils/validators.dart';

void main() {
  group('JSON модельдер', () {
    test('FinanceTransaction: toJson → jsonEncode → jsonDecode → fromJson', () {
      final original = FinanceTransaction(
        type: TransactionType.expense,
        amount: 12500.5,
        category: 'food',
        note: 'Дүкен',
        date: DateTime(2026, 12, 4, 10, 30),
      );
      final text = jsonEncode(original.toJson());
      final restored = FinanceTransaction.fromJson(
          jsonDecode(text) as Map<String, dynamic>,
          id: 'abc');

      expect(restored.id, 'abc');
      expect(restored.amount, 12500.5);
      expect(restored.category, 'food');
      expect(restored.note, 'Дүкен');
      expect(restored.date, original.date);
      expect(restored.isIncome, false);
    });

    test('Budget JSON', () {
      final budget = Budget.fromJson({'category': 'food', 'limit': 100000});
      expect(budget.limit, 100000.0);
      expect(budget.toJson()['category'], 'food');
    });

    test('ExchangeRates: API жауабын оқу', () {
      final rates = ExchangeRates.fromJson({
        'result': 'success',
        'base_code': 'KZT',
        'time_last_update_utc': 'Fri, 04 Dec 2026',
        'rates': {'KZT': 1, 'USD': 0.002},
      });
      expect(rates.tengePer('USD'), 500);
      expect(rates.convertFromTenge(10000, 'USD'), 20);
      expect(rates.tengePer('XXX'), isNull);
    });

    test('ExchangeRates: қате жауап', () {
      expect(() => ExchangeRates.fromJson({'result': 'error'}),
          throwsFormatException);
    });
  });

  group('Валидация', () {
    test('Сома', () {
      expect(Validators.amount(''), isNotNull);
      expect(Validators.amount('abc'), isNotNull);
      expect(Validators.amount('-5'), isNotNull);
      expect(Validators.amount('0'), isNotNull);
      expect(Validators.amount('1000000000'), isNotNull);
      expect(Validators.amount('12 500,5'), isNull);
    });

    test('Email және құпиясөз', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('sabina@'), isNotNull);
      expect(Validators.email('sabina@mail.kz'), isNull);
      expect(Validators.password('123'), isNotNull);
      expect(Validators.password('123456'), isNull);
      expect(Validators.confirmPassword('123457', '123456'), isNotNull);
      expect(Validators.confirmPassword('123456', '123456'), isNull);
    });

    test('Категория және ескертпе', () {
      expect(Validators.category(null), isNotNull);
      expect(Validators.category('food'), isNull);
      expect(Validators.note('а' * 101), isNotNull);
    });
  });

  group('Форматтау', () {
    test('Ақша форматы', () {
      expect(formatMoney(125000), '125 000 ₸');
      expect(formatMoney(-1500), '-1 500 ₸');
      expect(formatMoney(0), '0 ₸');
    });

    test('Күн форматы', () {
      expect(formatDate(DateTime(2026, 12, 4)), '04.12.2026');
      expect(formatMonth(DateTime(2026, 12)), 'Желтоқсан 2026');
    });
  });
}
