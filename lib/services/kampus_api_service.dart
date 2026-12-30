// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-asama2-api-harita
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/announcement.dart';
import '../models/bus_stop.dart';
import '../models/bus_vehicle.dart';
import '../models/topup_point.dart';
import 'api_exception.dart';

/// Kampüs Ring uzak JSON REST API servisi.
/// Base URL: https://raw.githubusercontent.com/H4ckTack/kampus-ring/main/api
/// Endpoint'ler:
/// - GET /stops.json          -> 16 gerçek NÖHÜ durağı
/// - GET /vehicles.json       -> Aktif ring otobüsleri ve ETA haritaları
/// - GET /topup_point.json    -> Eğitim Fakültesi kart dolum noktası
/// - GET /announcements.json  -> Kampüs ulaşım duyuruları
class KampusApiService {
  static const String defaultBaseUrl =
      'https://raw.githubusercontent.com/H4ckTack/kampus-ring/main/api';
  static const Duration requestTimeout = Duration(seconds: 10);

  final http.Client _client;
  final String baseUrl;

  KampusApiService({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? defaultBaseUrl;

  Future<dynamic> _getJson(String endpoint, String resourceLabel) async {
    final baseUri = Uri.parse('$baseUrl/$endpoint');
    final uri = baseUri.replace(
      queryParameters: {
        ...baseUri.queryParameters,
        't': DateTime.now().millisecondsSinceEpoch.toString(),
      },
    );
    http.Response response;
    try {
      response = await _client
          .get(uri, headers: const {'Accept': 'application/json'})
          .timeout(requestTimeout);
    } on TimeoutException {
      throw ApiException(
        '$resourceLabel alınırken bağlantı zaman aşımına uğradı.',
        isNetworkError: true,
      );
    } on http.ClientException {
      throw ApiException(
        'Sunucuya erişilemedi. İnternet bağlantınızı kontrol edip tekrar deneyin.',
        isNetworkError: true,
      );
    } catch (_) {
      throw ApiException(
        '$resourceLabel alınırken beklenmeyen bir bağlantı hatası oluştu.',
        isNetworkError: true,
      );
    }

    if (response.statusCode != 200) {
      throw ApiException(
        '$resourceLabel yüklenemedi (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw ApiException('$resourceLabel yanıtı geçerli JSON biçiminde değil.');
    }
  }

  /// Tüm kampüs duraklarını REST API üzerinden alır.
  Future<List<BusStop>> fetchStops() async {
    final decoded = await _getJson('stops.json', 'Durak listesi');
    if (decoded is! List) {
      throw const ApiException('Durak listesi verisi beklenen biçimde değil.');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(BusStop.fromJson)
        .where((s) => s.id.isNotEmpty)
        .toList();
  }

  /// Belirli bir durağın detayını id üzerinden döndürür.
  Future<BusStop?> fetchStopById(String stopId) async {
    final stops = await fetchStops();
    for (final stop in stops) {
      if (stop.id == stopId) return stop;
    }
    return null;
  }

  /// Aktif kampüs ring otobüslerini REST API üzerinden alır.
  Future<List<BusVehicle>> fetchVehicles() async {
    final decoded = await _getJson('vehicles.json', 'Otobüs verileri');
    if (decoded is! List) {
      throw const ApiException('Otobüs verileri beklenen biçimde değil.');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(BusVehicle.fromJson)
        .where((v) => v.id.isNotEmpty)
        .toList();
  }

  /// Tek fiziksel kart dolum noktası bilgisini alır.
  Future<TopUpPoint> fetchTopUpPoint() async {
    final decoded = await _getJson('topup_point.json', 'Dolum noktası bilgisi');
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('Dolum noktası verisi beklenen biçimde değil.');
    }
    return TopUpPoint.fromJson(decoded);
  }

  /// Kampüs içi ulaşım duyurularını alır.
  Future<List<Announcement>> fetchAnnouncements() async {
    final decoded = await _getJson('announcements.json', 'Ulaşım duyuruları');
    if (decoded is! List) {
      throw const ApiException('Duyuru verileri beklenen biçimde değil.');
    }
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Announcement.fromJson)
        .where((a) => a.id.isNotEmpty)
        .toList();
  }

  void dispose() {
    _client.close();
  }
}
