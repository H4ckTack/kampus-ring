// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: main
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

class _BusMotionState {
  double distanceMeters; // Kapalı halka üzerindeki metre konumu
  double dwellRemainingSeconds;
  String? dwellingStopId;
  String? lastEvaluatedStopId;
  int passCounter;

  _BusMotionState({
    required this.distanceMeters,
    this.passCounter = 0,
  })  : dwellRemainingSeconds = 0,
        dwellingStopId = null,
        lastEvaluatedStopId = null;
}

/// REST API verilerini, Open-Meteo hava durumunu ve gerçekçi/akıcı
/// (ışınlanmayan, yoğunluğa göre duraklarda bekleyen) otobüs simülasyonunu yönetir.
class TransitProvider extends ChangeNotifier {
  final KampusApiService _apiService;
  final WeatherService _weatherService;

  static const int _tickMs = 180; // ~5.5 kare/sn akıcı hareket (yalnızca otobüs katmanı yenilenir)
  static const double _baseSpeedMps = 11.0; // 1x hızda ~40 km/s kampüs içi ortalama
  static const double _etaSpeedMps = 6.5; // Durak beklemeleri dahil efektif hız (ETA için)
  static const Set<String> _majorStopIds = {'m00', 'c05', 'c08', 'g01', 'g05'};

  /// Yalnızca otobüs işaretçilerini yeniden çizmek için izole bildirim kanalı.
  final ValueNotifier<List<BusVehicle>> vehiclesNotifier =
      ValueNotifier<List<BusVehicle>>(const []);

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
  bool _disposed = false;

  // Kapalı halka geometrisi (Yeşil Giriş + Bordo Çıkış)
  late final List<LatLng> _loopPoints;
  late final List<double> _loopCumMeters;
  late final double _entryEndMeters;
  late final double _totalLoopMeters;
  final Map<String, double> _stopLoopMeters = {};
  final Map<String, _BusMotionState> _motionByVehicleId = {};

  TransitProvider({
    KampusApiService? apiService,
    WeatherService? weatherService,
  })  : _apiService = apiService ?? KampusApiService(),
        _weatherService = weatherService ?? WeatherService() {
    _buildLoopGeometry();
  }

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

  void _buildLoopGeometry() {
    final entry = MockData.entryRouteLatLngs;
    final exit = MockData.exitRouteLatLngs;

    _loopPoints = [...entry, ...exit];
    _loopCumMeters = [0.0];
    double acc = 0.0;
    for (var i = 1; i < _loopPoints.length; i++) {
      acc += _exactMeters(_loopPoints[i - 1], _loopPoints[i]);
      _loopCumMeters.add(acc);
    }
    _entryEndMeters = _loopCumMeters[entry.length - 1];
    // Döngünün kapanış segmenti (Çıkış kapısından tekrar giriş kapısına)
    final closeSeg = _exactMeters(_loopPoints.last, _loopPoints.first);
    _loopPoints.add(_loopPoints.first);
    acc += closeSeg;
    _loopCumMeters.add(acc);
    _totalLoopMeters = acc;
  }

  double _exactMeters(LatLng a, LatLng b) {
    const r = 6371000.0;
    final p1 = a.latitude * math.pi / 180.0;
    final p2 = b.latitude * math.pi / 180.0;
    final dp = (b.latitude - a.latitude) * math.pi / 180.0;
    final dl = (b.longitude - a.longitude) * math.pi / 180.0;
    final s = math.sin(dp / 2) * math.sin(dp / 2) +
        math.cos(p1) * math.cos(p2) * math.sin(dl / 2) * math.sin(dl / 2);
    return 2 * r * math.atan2(math.sqrt(s), math.sqrt(1 - s));
  }

  LatLng _pointAtLoopDistance(double meters) {
    final d = _wrapLoop(meters);
    for (var i = 1; i < _loopCumMeters.length; i++) {
      if (d <= _loopCumMeters[i]) {
        final segStart = _loopCumMeters[i - 1];
        final segLen = _loopCumMeters[i] - segStart;
        final t = segLen > 0.001 ? ((d - segStart) / segLen) : 0.0;
        final p0 = _loopPoints[i - 1];
        final p1 = _loopPoints[i];
        return LatLng(
          p0.latitude + (p1.latitude - p0.latitude) * t,
          p0.longitude + (p1.longitude - p0.longitude) * t,
        );
      }
    }
    return _loopPoints.first;
  }

  double _wrapLoop(double meters) {
    if (_totalLoopMeters <= 0) return 0;
    final mod = meters % _totalLoopMeters;
    return mod < 0 ? mod + _totalLoopMeters : mod;
  }

  double _forwardDistance(double fromMeters, double toMeters) {
    final diff = toMeters - fromMeters;
    return diff >= 0 ? diff : diff + _totalLoopMeters;
  }

  double _projectToLoop(LatLng target, {required bool preferEntry}) {
    final startIdx = preferEntry ? 0 : MockData.entryRouteLatLngs.length;
    final endIdx =
        preferEntry ? MockData.entryRouteLatLngs.length - 1 : _loopPoints.length - 2;
    double bestMeters = preferEntry ? 0 : _entryEndMeters;
    double bestErr = double.infinity;
    for (var i = startIdx; i <= endIdx; i++) {
      final err = _exactMeters(target, _loopPoints[i]);
      if (err < bestErr) {
        bestErr = err;
        bestMeters = _loopCumMeters[i];
      }
    }
    return bestMeters;
  }

  void _indexStopsAndVehicles() {
    _stopLoopMeters.clear();
    for (final stop in _stops) {
      final isEntry = stop.direction == StopDirection.entry;
      final isHub = stop.direction == StopDirection.hub;
      final dist = isHub
          ? _entryEndMeters
          : _projectToLoop(LatLng(stop.lat, stop.lng), preferEntry: isEntry);
      _stopLoopMeters[stop.id] = dist;
    }

    _motionByVehicleId.clear();
    final total = _vehicles.length;
    for (var i = 0; i < total; i++) {
      final v = _vehicles[i];
      final initialDist = _projectToLoop(
        LatLng(v.lat, v.lng),
        preferEntry: v.direction == StopDirection.entry,
      );
      _motionByVehicleId[v.id] = _BusMotionState(
        distanceMeters: initialDist,
        passCounter: i + 1,
      );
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

      _stops = results[0] as List<BusStop>;
      _vehicles = results[1] as List<BusVehicle>;
      _topUpPoint = results[2] as TopUpPoint;
      _announcements = results[3] as List<Announcement>;
      _lastUpdated = DateTime.now();
      _errorMessage = null;
      _indexStopsAndVehicles();
      vehiclesNotifier.value = List.unmodifiable(_vehicles);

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

    await refreshWeather();
  }

  Future<void> retry() => loadAll(isRefresh: false);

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
    _safeNotify();
  }

  void startSimulation() {
    _simulationTimer?.cancel();
    _simulationTimer = Timer.periodic(
      const Duration(milliseconds: _tickMs),
      (_) => _tickSimulation(),
    );
  }

  void stopSimulation() {
    _simulationTimer?.cancel();
    _simulationTimer = null;
  }

  /// Yoğunluk ve durak önemine göre dolmuşun durakta durup durmayacağını belirler.
  bool _shouldStopAt(BusStop stop, BusVehicle vehicle, int passCounter) {
    if (_majorStopIds.contains(stop.id)) {
      return true;
    }
    // Çok yoğun (%88+) araçlar talep düşük ara duraklarda durmadan devam edebilir.
    if (vehicle.occupancyPercent >= 88 && (passCounter + stop.orderIndex) % 3 != 0) {
      return false;
    }
    // Her durakta durmak yerine deterministik yolcu talebi simülasyonu (~%65 duruş).
    return (passCounter + stop.orderIndex + vehicle.code.hashCode.abs()) % 3 != 0;
  }

  /// Durakta bekleme süresini doluluk yoğunluğuna göre gerçekçi hesaplar.
  double _dwellDurationSeconds(int occupancyPercent, bool isMajorStop) {
    final base = occupancyPercent <= 40
        ? 1.8
        : occupancyPercent <= 75
            ? 3.0
            : 4.2;
    return isMajorStop ? base + 0.8 : base;
  }

  void _tickSimulation() {
    if (_disposed || _vehicles.isEmpty || _stops.isEmpty || _totalLoopMeters <= 0) {
      return;
    }
    _simTickCount++;
    final dtSec = (_tickMs / 1000.0) * _simulationSpeed;
    final recomputeEta = _simTickCount % 15 == 1;
    var uiStateChanged = recomputeEta;
    final updated = <BusVehicle>[];

    for (final v in _vehicles) {
      final state = _motionByVehicleId.putIfAbsent(
        v.id,
        () => _BusMotionState(
          distanceMeters: _projectToLoop(
            LatLng(v.lat, v.lng),
            preferEntry: v.direction == StopDirection.entry,
          ),
        ),
      );

      var nextOcc = v.occupancyPercent;
      var note = v.statusNote;
      var curStopId = v.currentStopId;
      var nextDist = state.distanceMeters;

      if (state.dwellRemainingSeconds > 0) {
        // Araç durakta yolcu indirip bindiriyor — konumu sabit!
        state.dwellRemainingSeconds -= dtSec;
        final stop = state.dwellingStopId != null
            ? findStopById(state.dwellingStopId!)
            : null;
        if (stop != null) {
          curStopId = stop.id;
          note = '${stop.name} (${stop.code}) durağında yolcu alıyor';
        }
        if (state.dwellRemainingSeconds <= 0) {
          state.dwellRemainingSeconds = 0;
          state.dwellingStopId = null;
          uiStateChanged = true;
          // Durak çıkışında gerçekçi yolcu iniş/biniş değişimi
          final change = (((state.passCounter + v.code.hashCode.abs()) % 11) - 4);
          nextOcc = (v.occupancyPercent + change).clamp(15, 94);
          note = stop != null
              ? '${stop.name} (${stop.code}) durağından ayrıldı'
              : note;
        }
      } else {
        // Kesintisiz doğrusal ilerleme (ışınlanma yok!)
        final step = _baseSpeedMps * dtSec;
        final candidateDist = _wrapLoop(state.distanceMeters + step);
        nextDist = candidateDist;

        // Geçilen durak var mı? (yalnızca kendi segmentindeki duraklar)
        BusStop? hitStop;
        double hitDist = 0;
        for (final s in _stops) {
          final sd = _stopLoopMeters[s.id];
          if (sd == null) continue;
          final before = _forwardDistance(state.distanceMeters, sd);
          if (before > 0.0 && before <= step + 1.5 && state.lastEvaluatedStopId != s.id) {
            hitStop = s;
            hitDist = sd;
            break;
          }
        }

        if (hitStop != null) {
          state.lastEvaluatedStopId = hitStop.id;
          state.passCounter++;
          curStopId = hitStop.id;
          uiStateChanged = true;
          if (_shouldStopAt(hitStop, v, state.passCounter)) {
            nextDist = hitDist;
            state.dwellingStopId = hitStop.id;
            state.dwellRemainingSeconds = _dwellDurationSeconds(
              v.occupancyPercent,
              _majorStopIds.contains(hitStop.id),
            );
            note = '${hitStop.name} (${hitStop.code}) durağında yolcu alıyor';
          } else {
            note = v.occupancyPercent >= 88
                ? '${hitStop.name} (${hitStop.code}) — yoğun, durmadan geçti'
                : '${hitStop.name} (${hitStop.code}) — yolcu yok, devam ediyor';
          }
        } else {
          final nearStop = _nearestStopAhead(nextDist);
          if (nearStop != null && !note.contains('ayrıldı')) {
            note = '${nearStop.name} (${nearStop.code}) durağına yaklaşıyor';
          }
        }
      }

      if (curStopId != v.currentStopId || nextOcc != v.occupancyPercent) {
        uiStateChanged = true;
      }

      state.distanceMeters = nextDist;
      final coord = _pointAtLoopDistance(nextDist);
      final dir = nextDist <= _entryEndMeters
          ? StopDirection.entry
          : StopDirection.exit;

      Map<String, int> etas = v.etaByStopId;
      if (recomputeEta) {
        etas = <String, int>{};
        for (final s in _stops) {
          final sd = _stopLoopMeters[s.id] ?? 0;
          final remainMeters = _forwardDistance(nextDist, sd);
          final mins = (remainMeters / _etaSpeedMps / 60.0).ceil();
          etas[s.id] = mins.clamp(1, 25);
        }
      }

      updated.add(
        v.copyWith(
          direction: dir,
          lat: coord.latitude,
          lng: coord.longitude,
          currentStopId: curStopId,
          occupancyPercent: nextOcc,
          statusNote: note,
          etaByStopId: etas,
        ),
      );
    }

    _vehicles = updated;
    vehiclesNotifier.value = List.unmodifiable(_vehicles);
    if (uiStateChanged) {
      _safeNotify();
    }
  }

  BusStop? _nearestStopAhead(double fromMeters) {
    BusStop? best;
    double bestRemain = double.infinity;
    for (final s in _stops) {
      final sd = _stopLoopMeters[s.id];
      if (sd == null) continue;
      final rem = _forwardDistance(fromMeters, sd);
      if (rem < bestRemain) {
        bestRemain = rem;
        best = s;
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
    vehiclesNotifier.dispose();
    _apiService.dispose();
    _weatherService.dispose();
    super.dispose();
  }
}
