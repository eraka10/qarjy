/// REST API-ден келетін валюта бағамдарының моделі.
/// Мысал жауап: {"result":"success","base_code":"KZT",
///   "time_last_update_utc":"...","rates":{"USD":0.0019,...}}
class ExchangeRates {
  final String base;
  final String updatedAt;
  final Map<String, double> rates;

  const ExchangeRates({
    required this.base,
    required this.updatedAt,
    required this.rates,
  });

  factory ExchangeRates.fromJson(Map<String, dynamic> json) {
    if (json['result'] != 'success') {
      throw const FormatException('Сервер дұрыс емес жауап қайтарды');
    }
    final rawRates = json['rates'] as Map<String, dynamic>? ?? {};
    return ExchangeRates(
      base: json['base_code'] as String? ?? 'KZT',
      updatedAt: json['time_last_update_utc'] as String? ?? '',
      rates: rawRates.map((key, value) => MapEntry(key, (value as num).toDouble())),
    );
  }

  Map<String, dynamic> toJson() => {
        'result': 'success',
        'base_code': base,
        'time_last_update_utc': updatedAt,
        'rates': rates,
      };

  /// 1 бірлік шетел валютасы неше теңге тұрады (мысалы, 1 USD = 480 ₸)
  double? tengePer(String code) {
    final rate = rates[code];
    if (rate == null || rate == 0) return null;
    return 1 / rate;
  }

  /// Теңгедегі соманы басқа валютаға аудару
  double? convertFromTenge(double tenge, String code) {
    final rate = rates[code];
    if (rate == null) return null;
    return tenge * rate;
  }
}
