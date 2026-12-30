// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-asama2-api-harita
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../data/mock_data.dart';
import '../models/announcement.dart';
import '../models/bus_stop.dart';
import '../models/bus_vehicle.dart';
import '../models/topup_point.dart';
import '../models/weather_info.dart';
import '../services/api_exception.dart';
import '../services/kampus_api_service.dart';
import '../services/weather_service.dart';

/// Asenkron REST API ekranlarının 4 temel durumu (+ başlangıç).
enum LoadStatus { initial, loading, success, empty, error }

/// REST API verilerini, Open-Meteo hava durumunu ve canlı otobüs simülasyonunu
/// uygulama genelinde yöneten ortak `ChangeNotifier` sınıfı.
class TransitProvider extends ChangeNotifier {
  final KampusApiService _apiService;
  final WeatherService _weatherService;

  LoadStatus _status = LoadStatus.initial;
  List<BusStop> _stops = const [];
  List<BusVehicle> _vehicles = const [];
  TopUpPoint? _topUpPoint;
  List<Announcement> _announcements = const [];
  WeatherInfo? _weather;
  String? _errorMessage;
  String? _weatherError;
  DateTime? _lastUpdated;
  bool _isRefreshing = false;
  bool _isLoadingInFlight = false;
  double _simulationSpeed = 1.0;

  Timer? _simulationTimer;
  int _simTickCount = 0;
  final Map<String, int> _routeCursorByVehicleId = {};
  bool _disposed = false;

  TransitProvider({
    KampusApiService? apiService,
    WeatherService? weatherService,
  })  : _apiService = apiService ?? KampusApiService(),
        _weatherService = weatherService ?? WeatherService();

  LoadStatus get status => _status;
  List<BusStop> get stops => List.unmodifiable(_stops);
  List<BusVehicle> get vehicles => List.unmodifiable(_vehicles);
  TopUpPoint? get topUpPoint => _topUpPoint;
  List<Announcement> get announcements => List.unmodifiable(_announcements);
  WeatherInfo? get weather => _weather;
  String? get errorMessage => _errorMessage;
  String? get weatherError => _weatherError;
  DateTime? get lastUpdated => _lastUpdated;
  bool get isRefreshing => _isRefreshing;
  double get simulationSpeed => _simulationSpeed;
  bool get hasData => _stops.isNotEmpty;

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Tüm REST API kaynaklarını (duraklar, araçlar, dolum, duyurular, hava durumu) çeker.
  Future<void> loadAll({bool isRefresh = false}) async {
    if (_isLoadingInFlight) return;
    _isLoadingInFlight = true;

    if (isRefresh && _stops.isNotEmpty) {
      _isRefreshing = true;
    } else {
      _status = LoadStatus.loading;
      _errorMessage = null;
    }
    _safeNotify();

    try {
      final results = await Future.wait([
        _apiService.fetchStops(),
        _apiService.fetchVehicles(),
        _apiService.fetchTopUpPoint(),
        _apiService.fetchAnnouncements(),
      ]);

      final fetchedStops = results[0] as List<BusStop>;
      final fetchedVehicles = results[1] as List<BusVehicle>;
      final fetchedTopUp = results[2] as TopUpPoint;
      final fetchedAnnouncements = results[3] as List<Announcement>;

      _stops = fetchedStops;
      _vehicles = fetchedVehicles;
      _topUpPoint = fetchedTopUp;
      _announcements = fetchedAnnouncements;
      _lastUpdated = DateTime.now();
      _errorMessage = null;
      _initRouteCursors();

      _status = _stops.isEmpty ? LoadStatus.empty : LoadStatus.success;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      if (_stops.isEmpty) {
        _status = LoadStatus.error;
      }
    } catch (_) {
      _errorMessage =
          'Veriler alınırken beklenmeyen bir hata oluştu. Lütfen tekrar deneyin.';
      if (_stops.isEmpty) {
        _status = LoadStatus.error;
      }
    } finally {
      _isRefreshing = false;
      _isLoadingInFlight = false;
      _safeNotify();
    }

    // Hava durumu ayrı istek olarak yürütülür; başarısız olsa da harita/duraklar çalışır.
    await refreshWeather();
  }

  /// Hata sonrası yeniden deneme aksiyonu.
  Future<void> retry() => loadAll(isRefresh: false);

  /// Sadece Open-Meteo hava durumu bilgisini günceller.
  Future<void> refreshWeather() async {
    try {
      _weather = await _weatherService.fetchCampusWeather();
      _weatherError = null;
    } on ApiException catch (e) {
      _weatherError = e.message;
    } catch (_) {
      _weatherError = 'Hava durumu güncellenemedi.';
    }
    _safeNotify();
  }

  void setSimulationSpeed(double speed) {
    final normalized = speed >= 2.0 ? 2.0 : 1.0;
    if (_simulationSpeed == normalized) return;
    _simulationSpeed = normalized;
    if (_simulationTimer != null) {
      startSimulation();
    }
    _safeNotify();
  }

  void startSimulation() {
    _simulationTimer?.cancel();
    final intervalMs = _simulationSpeed >= 2.0 ? 1500 : 3000;
    _simulationTimer = Timer.periodic(
      Duration(milliseconds: intervalMs),
      (_) => _tickSimulation(),
    );
  }

  void stopSimulation() {
    _simulationTimer?.cancel();
    _simulationTimer = null;
  }

  void _initRouteCursors() {
    for (final v in _vehicles) {
      final path = _routeFor(v.direction);
      if (path.isEmpty) continue;
      int bestIdx = 0;
      double bestDist = double.infinity;
      for (var i = 0; i < path.length; i++) {
        final p = path[i];
        final d = (p.latitude - v.lat) * (p.latitude - v.lat) +
            (p.longitude - v.lng) * (p.longitude - v.lng);
        if (d < bestDist) {
          bestDist = d;
          bestIdx = i;
        }
      }
      _routeCursorByVehicleId[v.id] = bestIdx;
    }
  }

  List<LatLng> _routeFor(StopDirection direction) {
    return direction == StopDirection.entry
        ? MockData.entryRouteLatLngs
        : MockData.exitRouteLatLngs;
  }

  void _tickSimulation() {
    if (_disposed || _vehicles.isEmpty || _stops.isEmpty) return;
    _simTickCount++;
    final updated = <BusVehicle>[];

    for (final v in _vehicles) {
      final path = _routeFor(v.direction);
      if (path.isEmpty) {
        updated.add(v);
        continue;
      }
      final prevIdx = _routeCursorByVehicleId[v.id] ?? 0;
      final nextIdx = (prevIdx + 1) % path.length;
      _routeCursorByVehicleId[v.id] = nextIdx;
      final nextPoint = path[nextIdx];

      // Otobüsün yeni konumuna göre tüm duraklara tahmini dakikayı canlı güncelle.
      final newEtas = Map<String, int>.from(v.etaByStopId);
      if (_simTickCount % 4 == 0) {
        for (final key in newEtas.keys) {
          final current = newEtas[key] ?? 1;
          newEtas[key] = current <= 1 ? 18 : current - 1;
        }
      }

      // Doluluk yüzdesinde gerçekçi küçük dalgalanma (±2).
      final delta = ((_simTickCount + v.code.hashCode) % 5) - 2;
      final nextOcc = (v.occupancyPercent + (delta == 0 ? 1 : delta)).clamp(12, 95);

      final nearestStop = _nearestStopToCoord(nextPoint.latitude, nextPoint.longitude);
      updated.add(
        v.copyWith(
          lat: nextPoint.latitude,
          lng: nextPoint.longitude,
          currentStopId: nearestStop?.id ?? v.currentStopId,
          occupancyPercent: nextOcc,
          etaByStopId: newEtas,
          statusNote: nearestStop != null
              ? '${nearestStop.name} (${nearestStop.code}) çevresinde ilerliyor'
              : v.statusNote,
        ),
      );
    }

    _vehicles = updated;
    _safeNotify();
  }

  BusStop? _nearestStopToCoord(double lat, double lng) {
    if (_stops.isEmpty) return null;
    BusStop best = _stops.first;
    int bestDist = MockData.distanceMeters(lat, lng, best.lat, best.lng);
    for (final stop in _stops.skip(1)) {
      final d = MockData.distanceMeters(lat, lng, stop.lat, stop.lng);
      if (d < bestDist) {
        bestDist = d;
        best = stop;
      }
    }
    return best;
  }

  BusStop? findStopById(String id) {
    for (final stop in _stops) {
      if (stop.id == id) return stop;
    }
    return _stops.isNotEmpty ? _stops.first : null;
  }

  BusStop stopById(String id) {
    return findStopById(id) ?? MockData.stopById(id);
  }

  List<BusVehicle> busesSortedForStop(String stopId) {
    final sorted = List<BusVehicle>.from(_vehicles);
    sorted.sort((a, b) => a.etaTo(stopId).compareTo(b.etaTo(stopId)));
    return sorted;
  }

  List<BusVehicle> busesByDirection(StopDirection direction) {
    return _vehicles.where((v) => v.direction == direction).toList();
  }

  int averageOccupancy(List<BusVehicle> list) {
    if (list.isEmpty) return 0;
    final total = list.fold<int>(0, (sum, v) => sum + v.occupancyPercent);
    return (total / list.length).round();
  }

  int distanceMetersFromUser(
    BusStop stop, {
    double? userLat,
    double? userLng,
  }) {
    return MockData.distanceMeters(
      userLat ?? MockData.mockUserLat,
      userLng ?? MockData.mockUserLng,
      stop.lat,
      stop.lng,
    );
  }

  int walkingMinutes(int meters) => math.max(1, (meters / 80).ceil());

  BusStop nearestStopToUser({double? userLat, double? userLng}) {
    final source = _stops.isNotEmpty ? _stops : MockData.stops;
    BusStop best = source.first;
    int bestDist =
        distanceMetersFromUser(best, userLat: userLat, userLng: userLng);
    for (final stop in source.skip(1)) {
      final d = distanceMetersFromUser(stop, userLat: userLat, userLng: userLng);
      if (d < bestDist) {
        best = stop;
        bestDist = d;
      }
    }
    return best;
  }

  @override
  void dispose() {
    _disposed = true;
    _simulationTimer?.cancel();
    _apiService.dispose();
    _weatherService.dispose();
    super.dispose();
  }
}
