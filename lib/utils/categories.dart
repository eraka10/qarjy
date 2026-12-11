import 'package:flutter/material.dart';

/// Кіріс/шығыс категориясы
class FinanceCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;

  const FinanceCategory(this.id, this.name, this.icon, this.color);
}

const List<FinanceCategory> expenseCategories = [
  FinanceCategory('food', 'Азық-түлік', Icons.shopping_basket, Colors.orange),
  FinanceCategory('transport', 'Көлік', Icons.directions_bus, Colors.blue),
  FinanceCategory('home', 'Тұрғын үй', Icons.home, Colors.brown),
  FinanceCategory('health', 'Денсаулық', Icons.medical_services, Colors.red),
  FinanceCategory('education', 'Білім', Icons.school, Colors.indigo),
  FinanceCategory('shopping', 'Киім және сауда', Icons.checkroom, Colors.pink),
  FinanceCategory('fun', 'Демалыс', Icons.celebration, Colors.purple),
  FinanceCategory('other', 'Басқа шығыс', Icons.more_horiz, Colors.grey),
];

const List<FinanceCategory> incomeCategories = [
  FinanceCategory('salary', 'Жалақы', Icons.work, Colors.green),
  FinanceCategory('scholarship', 'Стипендия', Icons.school_outlined, Colors.teal),
  FinanceCategory('side', 'Қосымша табыс', Icons.trending_up, Colors.lightGreen),
  FinanceCategory('gift', 'Сыйлық', Icons.card_giftcard, Colors.amber),
  FinanceCategory('other_income', 'Басқа кіріс', Icons.more_horiz, Colors.blueGrey),
];

/// Категорияны id бойынша табу
FinanceCategory categoryById(String id) {
  for (final c in [...expenseCategories, ...incomeCategories]) {
    if (c.id == id) return c;
  }
  return expenseCategories.last;
}

List<FinanceCategory> categoriesForType(bool isIncome) =>
    isIncome ? incomeCategories : expenseCategories;
