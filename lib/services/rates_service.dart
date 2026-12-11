import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/exchange_rates.dart';

/// REST API арқылы теңгенің валюта бағамдарын алу (HTTP GET).
/// Тегін ашық API, кілт қажет емес: https://open.er-api.com
class RatesService {
  static const String url = 'https://open.er-api.com/v6/latest/KZT';

  Future<ExchangeRates> fetchRates() async {
    final response = await http
        .get(Uri.parse(url))
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Сервер қатесі: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return ExchangeRates.fromJson(data);
  }
}
