# Qarjy

**Qarjy — жеке қаржыны басқару, шығындарды талдау және бюджетті жоспарлауға арналған мобильді қосымша.**
Курстық жұмыс. Орындаған: Сабыр Сабина.

Технологиялар: Flutter, Dart, Android Studio, Firebase Authentication, Cloud Firestore, shared_preferences, REST API (http).

## Іске қосу

1. Android Studio → **Open** → `qarjy` бумасын ашыңыз.
2. Терминалда:
   ```
   flutter pub get
   flutter run
   ```
3. APK құрастыру:
   ```
   flutter build apk --release
   ```
   Дайын файл: `build/app/outputs/flutter-apk/app-release.apk`

Егер Android бумасында бір файл жетіспесе, `flutter create --org kz.sabyr --project-name qarjy --platforms android .` командасы бар файлдарды өзгертпей, тек жетіспейтіндерін қосады.

## Firebase

| Параметр | Мәні |
|---|---|
| Жоба | `qarjy` (ID: `qarjy-ffa57`) |
| Android пакеті | `kz.sabyr.qarjy` |
| Authentication | Email/Password |
| Firestore | `eur3`, production режимі + `firestore.rules` |
| Конфигурация | `lib/firebase_options.dart`, `android/app/google-services.json` |

### Firestore құрылымы

```
users/{uid}
  name: string, email: string, createdAt: string (ISO)
  transactions/{id}
    type: "income" | "expense"
    amount: number
    category: string        (food, transport, salary ...)
    note: string
    date: string (ISO 8601)
  budgets/{category}
    category: string
    limit: number           (айлық лимит, ₸)
```

Әр технологияның өз қызметі бар:
- **Cloud Firestore** — негізгі деректер (операциялар, бюджет, профиль);
- **shared_preferences** — құрылғыдағы баптаулар (тақырып, соңғы email, сүзгі);
- **REST API** (`open.er-api.com`) — валюта бағамдары.

## Жоба құрылымы

```
lib/
  main.dart                     — Firebase инициализациясы, тақырып
  firebase_options.dart         — Firebase конфигурациясы
  models/                       — Dart модельдері (fromJson / toJson)
    transaction_model.dart, budget_model.dart, exchange_rates.dart
  services/                     — деректерге қол жеткізу қабаты
    auth_service.dart           — Firebase Authentication
    finance_repository.dart     — Firestore CRUD
    rates_service.dart          — REST API (HTTP GET)
    settings_service.dart       — shared_preferences
  logic/finance_calculator.dart — бизнес-логика (есептеулер, сүзгі, сұрыптау)
  utils/                        — категориялар, валидация, форматтау
  widgets/                      — қайта қолданылатын виджеттер, диаграмма
  screens/                      — экрандар
test/                           — unit және widget тесттер
```

## Экрандар

1. Кіру (Login) — email/құпиясөз, құпиясөзді қалпына келтіру
2. Тіркелу (Register) — 4 өріс, валидация
3. Басты бет — жалпы баланс, айдың кірісі/шығысы, бюджет, соңғы операциялар
4. Операциялар — тізім, іздеу, түр/категория сүзгісі, сұрыптау
5. Операция формасы — қосу/өзгерту (Create/Update)
6. Операция мәліметі — Detail Screen, жою (Delete) растаумен
7. Талдау — категориялар үлесі, жинақ, күнделікті орташа, болжам, 6 айлық диаграмма
8. Бюджет — категорияларға лимит қою, күйі (қалыпты / жақын / асты)
9. Валюта бағамдары — REST API, FutureBuilder, қате және қайталау
10. Баптаулар — профиль, қараңғы тақырып, шығу

## Бизнес-логика (FinanceCalculator)

- баланс = кіріс − шығыс;
- шығыстарды категория бойынша топтау және пайыздық үлес;
- жинақ үлесі = (кіріс − шығыс) / кіріс × 100;
- күнделікті орташа шығыс = айдағы шығыс / өткен күндер;
- ай соңына болжам = күнделікті орташа × айдағы күн саны;
- бюджет күйі: < 80% — қалыпты, 80–100% — лимитке жақын, > 100% — лимиттен асты.

## Автоматты тесттер

```
flutter test
```

## Қолмен тестілеу сценарийлері (курстық жұмыс үшін)

| № | Тест | Күтілетін нәтиже |
|---|---|---|
| 1 | Дұрыс мәліметпен тіркелу | Пайдаланушы Firebase → Authentication → Users тізімінде пайда болады |
| 2 | Бос форманы жіберу | Өрістер астында қате хабарламасы |
| 3 | Қате құпиясөзбен кіру | «Email немесе құпиясөз қате» |
| 4 | Жаңа шығыс қосу | Тізімде және Firestore-да пайда болады, баланс азаяды |
| 5 | Операцияны өзгерту | Жаңа сома сақталады |
| 6 | Операцияны жою | Растаудан кейін тізімнен жойылады |
| 7 | Ескертпе бойынша іздеу | Сәйкес операциялар ғана көрсетіледі |
| 8 | «Шығыс» сүзгісі | Тек шығыстар көрсетіледі |
| 9 | Интернетті ажыратып, валюта бағамын ашу | Қате хабары және «Қайталау» батырмасы |
| 10 | Қосымшаны қайта іске қосу | Тақырып, соңғы email және сүзгі сақталады |
| 11 | Бюджет лимитінен асу | Категория қызыл түспен, «Лимиттен асты!» |
| 12 | Сомаға әріп енгізу | «Тек сан енгізіңіз» |

Тестілеу үшін ойдан құрастырылған деректер қолданылады.
