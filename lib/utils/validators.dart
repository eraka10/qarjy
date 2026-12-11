import 'formatters.dart';

/// Формалардағы енгізілген деректерді тексеру ережелері.
/// Қате болса — хабарлама мәтіні, дұрыс болса — null қайтарады.
class Validators {
  static final RegExp _emailRegExp = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');

  static const double maxAmount = 100000000; // 100 млн ₸

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Атыңызды енгізіңіз';
    if (text.length < 2) return 'Аты кемінде 2 таңбадан тұруы керек';
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Email енгізіңіз';
    if (!_emailRegExp.hasMatch(text)) return 'Email форматы қате';
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Құпиясөзді енгізіңіз';
    if (text.length < 6) return 'Құпиясөз кемінде 6 таңбадан тұруы керек';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Құпиясөзді қайталаңыз';
    if (value != original) return 'Құпиясөздер сәйкес емес';
    return null;
  }

  static String? amount(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Соманы енгізіңіз';
    final number = parseAmount(text);
    if (number == null) return 'Тек сан енгізіңіз';
    if (number <= 0) return 'Сома 0-ден үлкен болуы керек';
    if (number > maxAmount) return 'Сома тым үлкен (максимум 100 000 000 ₸)';
    return null;
  }

  static String? category(String? value) {
    if (value == null || value.isEmpty) return 'Категорияны таңдаңыз';
    return null;
  }

  static String? note(String? value) {
    if ((value ?? '').trim().length > 100) {
      return 'Ескертпе 100 таңбадан аспауы керек';
    }
    return null;
  }
}
