import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../domain/models/weather_context.dart';

class WeatherService {
  WeatherService({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  Future<WeatherContext> fetchWeather(UzbekistanRegion region) async {
    final now = DateTime.now();
    try {
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=${region.lat}&longitude=${region.lon}'
        '&current=temperature_2m,weather_code',
      );
      final response = await _httpClient
          .get(uri)
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final current = json['current'] as Map<String, dynamic>?;
        if (current != null) {
          final temp = (current['temperature_2m'] as num?)?.round() ??
              region.defaultTempC;
          final code = (current['weather_code'] as num?)?.round() ?? 0;
          return WeatherContext(
            region: region,
            temperatureC: temp,
            conditionUz: _weatherCodeToUzbek(code),
            date: now,
          );
        }
      }
    } catch (_) {
      // Fallback gracefully when offline in the orchard.
    }

    return WeatherContext(
      region: region,
      temperatureC: region.defaultTempC,
      conditionUz: 'Ochiq havo',
      date: now,
    );
  }

  String _weatherCodeToUzbek(int code) {
    if (code == 0) return 'Quyoshli ochiq havo';
    if (code <= 3) return 'Biroz bulutli';
    if (code <= 48) return 'Tumanli';
    if (code <= 67) return "Yomg'irli";
    if (code <= 77) return 'Qorli';
    if (code <= 82) return "Qisqa yomg'ir";
    return "Momaqaldiroq / shamolli";
  }
}
