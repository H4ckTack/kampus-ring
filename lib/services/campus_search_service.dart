// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-asama2-arama-provider
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/campus_poi.dart';
import 'api_exception.dart';

/// OpenStreetMap Nominatim REST API ile NÖHÜ yerleşkesi sınırları içinde
/// sunucu taraflı bina/yer araması yapan servis.
/// Dokümantasyon: https://nominatim.org/release-docs/latest/api/Search/
/// Kimlik doğrulama: Gerekmez (User-Agent zorunlu, saniyede en fazla 1 istek).
class CampusSearchService {
  static const String searchUrl = 'https://nominatim.openstreetmap.org/search';
  static const String userAgent = 'KampusRingNOHU/2.0 (student-project)';

  /// Kampüs sınır kutusu: batı boylamı, kuzey enlemi, doğu boylamı, güney enlemi.
  static const String campusViewbox = '34.610,37.948,34.630,37.930';
  static const int resultLimit = 8;
  static const int minQueryLength = 2;
  static const Duration requestTimeout = Duration(seconds: 10);

  final http.Client _client;

  CampusSearchService({http.Client? client})
    : _client = client ?? http.Client();

  Uri _buildSearchUri(String query) {
    return Uri.parse(searchUrl).replace(
      queryParameters: {
        'q': query,
        'format': 'json',
        'limit': '$resultLimit',
        'viewbox': campusViewbox,
        'bounded': '1',
        'accept-language': 'tr',
      },
    );
  }

  /// Kampüs içindeki yerleri arar. 2 karakterden kısa sorgularda ağ isteği atmaz.
  Future<List<CampusPoi>> search(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < minQueryLength) return const [];

    http.Response response;
    try {
      response = await _client
          .get(
            _buildSearchUri(trimmed),
            headers: kIsWeb
                ? const {'Accept': 'application/json'}
                : const {
                    'User-Agent': userAgent,
                    'Accept': 'application/json',
                  },
          )
          .timeout(requestTimeout);
    } on TimeoutException {
      throw const ApiException(
        'Yer araması zaman aşımına uğradı. Lütfen tekrar deneyin.',
        isNetworkError: true,
      );
    } on http.ClientException {
      throw const ApiException(
        'Arama sunucusuna bağlanılamadı. İnternet bağlantınızı kontrol edin.',
        isNetworkError: true,
      );
    } catch (_) {
      throw const ApiException(
        'Yer araması sırasında bir ağ hatası oluştu.',
        isNetworkError: true,
      );
    }

    if (response.statusCode == 429) {
      throw const ApiException(
        'Çok sık arama yapıldı. Lütfen birkaç saniye bekleyip tekrar deneyin.',
        statusCode: 429,
      );
    }
    if (response.statusCode != 200) {
      throw ApiException(
        'Arama servisi beklenmeyen bir yanıt döndürdü (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    final dynamic decoded;
    try {
      decoded = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ApiException('Arama sonuçları çözümlenemedi.');
    }
    if (decoded is! List) {
      throw const ApiException('Arama sonuçları beklenen biçimde değil.');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(CampusPoi.fromNominatimJson)
        // Model, çözümlenemeyen koordinatı 0.0 yapar; bu kayıtlar kullanılamaz.
        .where((poi) => poi.lat != 0 && poi.lng != 0)
        .toList();
  }

  void dispose() {
    _client.close();
  }
}
