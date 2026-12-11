import 'dart:async';

import 'package:firebase_core/firebase_core.dart' show FirebaseException;

const List<String> monthNames = [
  'Қаңтар', 'Ақпан', 'Наурыз', 'Сәуір', 'Мамыр', 'Маусым',
  'Шілде', 'Тамыз', 'Қыркүйек', 'Қазан', 'Қараша', 'Желтоқсан',
];

/// 125000 → "125 000 ₸"
String formatMoney(double value) {
  final rounded = value.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer();
  for (int i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return '${rounded < 0 ? '-' : ''}$buffer ₸';
}

String _two(int n) => n.toString().padLeft(2, '0');

/// 2026-12-04 → "04.12.2026"
String formatDate(DateTime date) =>
    '${_two(date.day)}.${_two(date.month)}.${date.year}';

/// 2026-12 → "Желтоқсан 2026"
String formatMonth(DateTime month) =>
    '${monthNames[month.month - 1]} ${month.year}';

/// "12 500,5" → 12500.5 ; қате болса null
double? parseAmount(String text) =>
    double.tryParse(text.trim().replaceAll(' ', '').replaceAll(',', '.'));

/// Firestore жазбасы интернетсіз уақыт шегінен асқанда көрсетілетін хабар.
/// Firestore өзгерісті құрылғыда сақтап, желі пайда болғанда серверге жібереді.
const String offlineSavedMessage =
    'Интернет жоқ: өзгеріс құрылғыда сақталды және байланыс қалпына келгенде синхрондалады.';

/// Қатені пайдаланушыға түсінікті мәтінге айналдыру
String friendlyError(Object error) {
  if (error is TimeoutException) {
    return 'Сервер жауап бермеді. Интернет байланысын тексеріңіз.';
  }
  if (error is FirebaseException) {
    if (error.code == 'unavailable') {
      return 'Интернет байланысы жоқ. Кейінірек қайталаңыз.';
    }
    if (error.code == 'permission-denied') {
      return 'Бұл деректерге қол жеткізуге рұқсат жоқ.';
    }
    return 'Firebase қатесі: ${error.message ?? error.code}';
  }
  final text = error.toString();
  if (text.contains('SocketException') || text.contains('ClientException')) {
    return 'Интернетке қосылу мүмкін емес. Байланысты тексеріңіз.';
  }
  return 'Қате орын алды: $text';
}
