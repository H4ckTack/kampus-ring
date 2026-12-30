// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-asama2-api-harita
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_info.dart';
import 'api_exception.dart';

/// Open-Meteo ücretsiz REST API üzerinden NÖHÜ Merkez Yerleşke hava durumu servisi.
/// Resmi dokümantasyon: https://open-meteo.com/en/docs
/// Kimlik doğrulama: Gerekmez (API anahtarsız).
class WeatherService {
  static const String baseUrl = 'https://api.open-meteo.com/v1';
  static const double campusLat = 37.9422;
  static const double campusLng = 34.6213;
  static const Duration requestTimeout = Duration(seconds: 10);

  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Uri _buildForecastUri() {
    return Uri.parse('$baseUrl/forecast').replace(
      queryParameters: {
        'latitude': campusLat.toString(),
        'longitude': campusLng.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m',
        'hourly': 'temperature_2m,weather_code',
        'forecast_days': '1',
        'timezone': 'Europe/Istanbul',
      },
    );
  }

  /// NÖHÜ yerleşkesinin anlık ve saatlik hava durumu bilgisini çeker.
  Future<WeatherInfo> fetchCampusWeather() async {
    final uri = _buildForecastUri();
    http.Response response;
    try {
      response = await _client.get(uri).timeout(requestTimeout);
    } on TimeoutException {
      throw const ApiException(
        'Hava durumu servisi zaman aşımına uğradı. Lütfen tekrar deneyin.',
        isNetworkError: true,
      );
    } on http.ClientException {
      throw const ApiException(
        'Hava durumu sunucusuna bağlanılamadı. İnternet bağlantınızı kontrol edin.',
        isNetworkError: true,
      );
    } catch (_) {
      throw const ApiException(
        'Hava durumu bilgisi alınırken bir ağ hatası oluştu.',
        isNetworkError: true,
      );
    }

    if (response.statusCode != 200) {
      throw ApiException(
        'Hava durumu servisi beklenmeyen bir yanıt döndürdü (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const ApiException('Hava durumu verisi beklenen biçimde değil.');
      }
      return WeatherInfo.fromOpenMeteoJson(decoded);
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException('Hava durumu verisi çözümlenemedi.');
    }
  }

  void dispose() {
    _client.close();
  }
}
