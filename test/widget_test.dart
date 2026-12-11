import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qarjy/models/transaction_model.dart';
import 'package:qarjy/widgets/common_widgets.dart';
import 'package:qarjy/widgets/transaction_tile.dart';

void main() {
  testWidgets('TransactionTile категория мен соманы көрсетеді', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransactionTile(
            transaction: FinanceTransaction(
              type: TransactionType.expense,
              amount: 5000,
              category: 'food',
              date: DateTime(2026, 12, 4),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Азық-түлік'), findsOneWidget);
    expect(find.text('−5 000 ₸'), findsOneWidget);
  });

  testWidgets('MonthSelector келесі айға ауысады', (tester) async {
    DateTime? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: MonthSelector(
            month: DateTime(2026, 12),
            onChanged: (m) => selected = m,
          ),
        ),
      ),
    );

    expect(find.text('Желтоқсан 2026'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_right));
    expect(selected, DateTime(2027, 1));
  });
}
