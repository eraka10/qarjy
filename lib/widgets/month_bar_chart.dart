import 'package:flutter/material.dart';

import '../logic/finance_calculator.dart';
import '../utils/formatters.dart';

/// Соңғы айлардың кіріс/шығыс бағаналы диаграммасы.
/// Сыртқы кітапханасыз, қарапайым Container-лермен салынған.
class MonthBarChart extends StatelessWidget {
  const MonthBarChart({super.key, required this.totals});

  final List<MonthTotal> totals;

  static const double _maxBarHeight = 120;

  @override
  Widget build(BuildContext context) {
    double maxValue = 0;
    for (final t in totals) {
      if (t.income > maxValue) maxValue = t.income;
      if (t.expense > maxValue) maxValue = t.expense;
    }

    double heightFor(double value) =>
        maxValue == 0 ? 0 : value / maxValue * _maxBarHeight;

    return Column(
      children: [
        SizedBox(
          height: _maxBarHeight + 36,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: totals.map((t) {
              return Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _bar(heightFor(t.income), Colors.green),
                      const SizedBox(width: 3),
                      _bar(heightFor(t.expense), Colors.red),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(monthNames[t.month.month - 1].substring(0, 3),
                      style: Theme.of(context).textTheme.bodySmall),
                ],
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Legend(color: Colors.green, text: 'Кіріс'),
            SizedBox(width: 16),
            _Legend(color: Colors.red, text: 'Шығыс'),
          ],
        ),
      ],
    );
  }

  Widget _bar(double height, Color color) {
    return Container(
      width: 12,
      height: height < 2 ? 2 : height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.text});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, color: color),
        const SizedBox(width: 4),
        Text(text),
      ],
    );
  }
}
