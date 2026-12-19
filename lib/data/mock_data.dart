import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../models/announcement.dart';
import '../models/bus_stop.dart';
import '../models/bus_vehicle.dart';
import '../models/favorite_note.dart';
import '../models/topup_point.dart';

/// NÖHÜ Merkez Yerleşkesi ortak veri seti (Aşama 1 / Faz 0–1).
/// Güzergâh ve durak koordinatları OpenStreetMap üzerindeki gerçek NÖHÜ
/// tek yönlü (`oneway=yes`) ring yollarından (W:150159315, W:685641432,
/// W:327275005, W:327275348, W:150159326) birebir alınmıştır.
/// Aşama 2'de REST API ve canlı GPS verisiyle değiştirilecektir.
class MockData {
  // NÖHÜ Merkez Yerleşkesi harita merkezi (tüm ring yolu tam görünür)
  static const LatLng campusCenter = LatLng(37.9401, 34.6228);

  // Örnek kullanıcı GPS konumu (Mühendislik Fakültesi çevresi)
  static const double mockUserLat = 37.94175;
  static const double mockUserLng = 34.62185;

  // Örnek hava durumu (Aşama 2'de Open-Meteo REST API'den gelecek)
  static const String weatherTempText = '11°C';
  static const String weatherDescText = 'Parçalı Bulutlu';

  // Gerçek NÖHÜ OSM ring yolları üzerine oturtulmuş 16 durak noktası
  static const List<BusStop> stops = [
    // YEŞİL HAT — Kampüse Giriş (Giriş -> Dış Şerit -> Dolmuş Ana Merkez)
    BusStop(
      id: 'g01',
      code: 'G-01',
      name: 'Kampüs Giriş Durağı (Nizamiye)',
      subtitle: 'Kampüse giriş başlangıç noktası',
      direction: StopDirection.entry,
      lat: 37.94414,
      lng: 34.62373,
      mapX: 0.80,
      mapY: 0.12,
      distanceToTopUpMeters: 780,
      orderIndex: 1,
    ),
    BusStop(
      id: 'g02',
      code: 'G-02',
      name: 'Mühendislik (Giriş) Durağı',
      subtitle: 'Üst koridor 1. giriş durağı',
      direction: StopDirection.entry,
      lat: 37.94301,
      lng: 34.62283,
      mapX: 0.50,
      mapY: 0.12,
      distanceToTopUpMeters: 420,
      orderIndex: 2,
    ),
    BusStop(
      id: 'g03',
      code: 'G-03',
      name: 'Diş Hekimliği (Giriş) Durağı',
      subtitle: 'Üst koridor 2. giriş durağı',
      direction: StopDirection.entry,
      lat: 37.94181,
      lng: 34.62029,
      mapX: 0.27,
      mapY: 0.12,
      distanceToTopUpMeters: 350,
      orderIndex: 3,
    ),
    BusStop(
      id: 'g04',
      code: 'G-04',
      name: 'Külçek Durağı',
      subtitle: 'Batı çevre yolu durağı',
      direction: StopDirection.entry,
      lat: 37.93941,
      lng: 34.61633,
      mapX: 0.10,
      mapY: 0.28,
      distanceToTopUpMeters: 290,
      orderIndex: 4,
    ),
    BusStop(
      id: 'g05',
      code: 'G-05',
      name: 'Spor Salonu Durağı',
      subtitle: 'Batı orta çevre yolu durağı',
      direction: StopDirection.entry,
      lat: 37.93773,
      lng: 34.61686,
      mapX: 0.10,
      mapY: 0.48,
      distanceToTopUpMeters: 240,
      orderIndex: 5,
    ),
    BusStop(
      id: 'g06',
      code: 'G-06',
      name: 'Kız Yurdu Giriş Durağı',
      subtitle: 'Güney yurtlar bölgesi girişi',
      direction: StopDirection.entry,
      lat: 37.93565,
      lng: 34.61917,
      mapX: 0.10,
      mapY: 0.69,
      distanceToTopUpMeters: 380,
      orderIndex: 6,
    ),
    // MERKEZ (Yeşil hat sonu, Bordo hat başlangıcı)
    BusStop(
      id: 'm00',
      code: 'M-00',
      name: 'Dolmuş Ana Merkez',
      subtitle: 'Hareket merkezi — Giriş sonu / Çıkış başlangıcı',
      direction: StopDirection.hub,
      lat: 37.94009,
      lng: 34.63112,
      mapX: 0.80,
      mapY: 0.84,
      distanceToTopUpMeters: 640,
      orderIndex: 7,
    ),
    // BORDO HAT — Kampüsten Çıkış (Dolmuş Ana Merkez -> İç Şerit -> Çıkış)
    BusStop(
      id: 'c01',
      code: 'C-01',
      name: 'Kız Yurdu 2. Durak',
      subtitle: 'Güney şerit sağ (yurtlar dönüşü)',
      direction: StopDirection.exit,
      lat: 37.93837,
      lng: 34.62394,
      mapX: 0.50,
      mapY: 0.86,
      distanceToTopUpMeters: 470,
      orderIndex: 8,
    ),
    BusStop(
      id: 'c02',
      code: 'C-02',
      name: 'Kız Yurdu 1. Durak',
      subtitle: 'Güney şerit sol (yurtlar bölgesi)',
      direction: StopDirection.exit,
      lat: 37.93715,
      lng: 34.62226,
      mapX: 0.27,
      mapY: 0.86,
      distanceToTopUpMeters: 390,
      orderIndex: 9,
    ),
    BusStop(
      id: 'c03',
      code: 'C-03',
      name: 'Merkez Yemekhane & Çarşı Durağı',
      subtitle: 'Kız yurdundan sonraki ilk durak',
      direction: StopDirection.exit,
      lat: 37.93651,
      lng: 34.61842,
      mapX: 0.63,
      mapY: 0.70,
      distanceToTopUpMeters: 310,
      orderIndex: 10,
    ),
    BusStop(
      id: 'c04',
      code: 'C-04',
      name: 'Merkez Kütüphane & Fen-Edebiyat Durağı',
      subtitle: 'Kız yurdundan sonraki 2. durak',
      direction: StopDirection.exit,
      lat: 37.93739,
      lng: 34.61745,
      mapX: 0.39,
      mapY: 0.58,
      distanceToTopUpMeters: 160,
      orderIndex: 11,
    ),
    BusStop(
      id: 'c05',
      code: 'C-05',
      name: 'Eğitim Fakültesi Durağı',
      subtitle: 'Kart / bilet para yükleme noktası burada',
      direction: StopDirection.exit,
      lat: 37.93934,
      lng: 34.61643,
      mapX: 0.20,
      mapY: 0.50,
      hasTopUpPoint: true,
      distanceToTopUpMeters: 0,
      orderIndex: 12,
    ),
    BusStop(
      id: 'c06',
      code: 'C-06',
      name: 'Laboratuvar Durağı',
      subtitle: 'Merkezi araştırma laboratuvarı çevresi',
      direction: StopDirection.exit,
      lat: 37.94040,
      lng: 34.61820,
      mapX: 0.20,
      mapY: 0.36,
      distanceToTopUpMeters: 150,
      orderIndex: 13,
    ),
    BusStop(
      id: 'c07',
      code: 'C-07',
      name: 'Diş Hekimliği Durağı',
      subtitle: 'Üst iç koridor — Diş Hekimliği Fakültesi',
      direction: StopDirection.exit,
      lat: 37.94132,
      lng: 34.61975,
      mapX: 0.35,
      mapY: 0.24,
      distanceToTopUpMeters: 260,
      orderIndex: 14,
    ),
    BusStop(
      id: 'c08',
      code: 'C-08',
      name: 'Mühendislik Fakültesi Durağı',
      subtitle: 'Üst iç koridor — Mühendislik Fakültesi',
      direction: StopDirection.exit,
      lat: 37.94225,
      lng: 34.62130,
      mapX: 0.58,
      mapY: 0.24,
      distanceToTopUpMeters: 320,
      orderIndex: 15,
    ),
    BusStop(
      id: 'c09',
      code: 'C-09',
      name: 'Kampüs Çıkış Durağı',
      subtitle: 'Üst iç koridor sağ — kampüsten çıkış sonu',
      direction: StopDirection.exit,
      lat: 37.94324,
      lng: 34.62392,
      mapX: 0.85,
      mapY: 0.24,
      distanceToTopUpMeters: 590,
      orderIndex: 16,
    ),
  ];

  // Gerçek OSM Yeşil Hat (Kampüse Giriş — dış tek yönlü şerit)
  static const List<LatLng> entryRouteLatLngs = [
    // W:150159315 — Kampüs Giriş
    LatLng(37.94443, 34.62361),
    LatLng(37.94414, 34.62373), // G-01
    LatLng(37.94337, 34.62389),
    // W:685641432 — Kuzeybatı ve batı çevre yolu
    LatLng(37.94321, 34.62342),
    LatLng(37.94301, 34.62283), // G-02
    LatLng(37.94235, 34.62123),
    LatLng(37.94181, 34.62029), // G-03
    LatLng(37.94120, 34.61927),
    LatLng(37.93941, 34.61633), // G-04
    LatLng(37.93936, 34.61628),
    LatLng(37.93923, 34.61613),
    LatLng(37.93911, 34.61607),
    LatLng(37.93893, 34.61603),
    LatLng(37.93879, 34.61600),
    LatLng(37.93858, 34.61606),
    LatLng(37.93843, 34.61615),
    LatLng(37.93773, 34.61686), // G-05
    LatLng(37.93732, 34.61733),
    // W:327275005 — Güney yurtlar geçişi
    LatLng(37.93675, 34.61795),
    LatLng(37.93594, 34.61885),
    LatLng(37.93565, 34.61917), // G-06
    LatLng(37.93555, 34.61941),
    LatLng(37.93548, 34.61962),
    LatLng(37.93547, 34.61981),
    LatLng(37.93548, 34.62004),
    LatLng(37.93554, 34.62023),
    LatLng(37.93559, 34.62036),
    LatLng(37.93665, 34.62183),
    LatLng(37.93821, 34.62398),
    // W:685641432 — Güneydoğu Dolmuş Ana Merkez
    LatLng(37.93883, 34.62525),
    LatLng(37.93907, 34.62609),
    LatLng(37.93937, 34.62824),
    LatLng(37.93969, 34.63053),
    LatLng(37.93980, 34.63081),
    LatLng(37.93997, 34.63102),
    LatLng(37.94009, 34.63112), // M-00
  ];

  // Gerçek OSM Bordo Hat (Kampüsten Çıkış — iç tek yönlü şerit)
  static const List<LatLng> exitRouteLatLngs = [
    // W:327275348 — Dolmuş Ana Merkez'den saat yönünde çıkış
    LatLng(37.94001, 34.63086),
    LatLng(37.93986, 34.63067),
    LatLng(37.93978, 34.63036),
    LatLng(37.93951, 34.62820),
    LatLng(37.93943, 34.62757),
    LatLng(37.93930, 34.62668),
    LatLng(37.93921, 34.62606),
    LatLng(37.93899, 34.62530),
    LatLng(37.93895, 34.62516),
    LatLng(37.93889, 34.62503),
    LatLng(37.93859, 34.62440),
    LatLng(37.93837, 34.62394), // C-01
    LatLng(37.93793, 34.62329),
    LatLng(37.93715, 34.62226), // C-02
    LatLng(37.93676, 34.62173),
    LatLng(37.93570, 34.62028),
    LatLng(37.93562, 34.62006),
    LatLng(37.93559, 34.61985),
    LatLng(37.93559, 34.61969),
    LatLng(37.93563, 34.61952),
    LatLng(37.93569, 34.61935),
    LatLng(37.93581, 34.61915),
    LatLng(37.93602, 34.61896),
    LatLng(37.93651, 34.61842), // C-03
    LatLng(37.93739, 34.61745), // C-04
    LatLng(37.93780, 34.61701),
    LatLng(37.93839, 34.61637),
    LatLng(37.93848, 34.61629),
    LatLng(37.93862, 34.61620),
    LatLng(37.93880, 34.61616),
    LatLng(37.93897, 34.61618),
    LatLng(37.93910, 34.61622),
    LatLng(37.93920, 34.61628),
    LatLng(37.93934, 34.61643), // C-05 (Eğitim — Dolum)
    LatLng(37.94040, 34.61820), // C-06 (Laboratuvar)
    LatLng(37.94132, 34.61975), // C-07 (Diş Hekimliği)
    LatLng(37.94225, 34.62130), // C-08 (Mühendislik)
    LatLng(37.94239, 34.62159),
    LatLng(37.94283, 34.62262),
    LatLng(37.94324, 34.62392), // C-09 (Çıkış)
    // W:150159326 — Kampüs Çıkış Kapısı
    LatLng(37.94340, 34.62403),
    LatLng(37.94417, 34.62385),
    LatLng(37.94449, 34.62385),
  ];

  // Tek fiziksel kart dolum noktası: Eğitim Fakültesi (C-05)
  static const TopUpPoint educationTopUpPoint = TopUpPoint(
    id: 'topup_egitim',
    name: 'Eğitim Fakültesi Kart Dolum Noktası',
    stopId: 'c05',
    locationNote: 'Eğitim Fakültesi Durağı (C-05) yanında • Bordo Hat',
    digitalAlternative: 'Çevrimiçi alternatif: Kentkart Mobil Uygulaması',
    hoursNote: 'Çalışma saatleri geliştirme sürecinde sahada teyit edilecektir.',
    lat: 37.93934,
    lng: 34.61643,
  );

  // 4 simüle edilmiş aktif kampüs otobüsü (gerçek OSM yolları üzerinde)
  static final List<BusVehicle> vehicles = [
    const BusVehicle(
      id: 'ring101',
      code: 'Ring-101',
      direction: StopDirection.entry,
      currentStopId: 'g02',
      lat: 37.94235,
      lng: 34.62123,
      occupancyPercent: 35,
      statusNote: 'Mühendislik (Giriş) sonrası Diş Hekimliği (Giriş) yönünde',
      etaByStopId: {
        'g01': 11,
        'g02': 1,
        'g03': 2,
        'g04': 4,
        'g05': 6,
        'g06': 8,
        'm00': 10,
        'c01': 12,
        'c02': 13,
        'c03': 15,
        'c04': 16,
        'c05': 17,
        'c06': 18,
        'c07': 19,
        'c08': 12,
        'c09': 21,
      },
    ),
    const BusVehicle(
      id: 'ring102',
      code: 'Ring-102',
      direction: StopDirection.exit,
      currentStopId: 'c07',
      lat: 37.94178,
      lng: 34.62052,
      occupancyPercent: 82,
      statusNote: 'Diş Hekimliği Durağı (C-07) çıkışında',
      etaByStopId: {
        'g01': 5,
        'g02': 6,
        'g03': 7,
        'g04': 9,
        'g05': 11,
        'g06': 13,
        'm00': 15,
        'c01': 16,
        'c02': 17,
        'c03': 19,
        'c04': 20,
        'c05': 21,
        'c06': 22,
        'c07': 1,
        'c08': 2,
        'c09': 3,
      },
    ),
    const BusVehicle(
      id: 'ring103',
      code: 'Ring-103',
      direction: StopDirection.exit,
      currentStopId: 'c04',
      lat: 37.93602,
      lng: 34.61896,
      occupancyPercent: 58,
      statusNote: 'Merkez Kütüphane & Fen-Edebiyat (C-04) durağına yaklaşıyor',
      etaByStopId: {
        'g01': 10,
        'g02': 11,
        'g03': 12,
        'g04': 14,
        'g05': 16,
        'g06': 18,
        'm00': 20,
        'c01': 21,
        'c02': 22,
        'c03': 2,
        'c04': 1,
        'c05': 4,
        'c06': 5,
        'c07': 6,
        'c08': 7,
        'c09': 8,
      },
    ),
    const BusVehicle(
      id: 'ring104',
      code: 'Ring-104',
      direction: StopDirection.entry,
      currentStopId: 'g05',
      lat: 37.93665,
      lng: 34.62183,
      occupancyPercent: 20,
      statusNote: 'Spor Salonu Durağı (G-05) sonrası Kız Yurdu Giriş yönünde',
      etaByStopId: {
        'g01': 8,
        'g02': 9,
        'g03': 10,
        'g04': 12,
        'g05': 1,
        'g06': 2,
        'm00': 4,
        'c01': 5,
        'c02': 6,
        'c03': 8,
        'c04': 9,
        'c05': 10,
        'c06': 11,
        'c07': 16,
        'c08': 18,
        'c09': 19,
      },
    ),
  ];

  // Başlangıç favori durak ID'leri
  static const List<String> initialFavoriteStopIds = ['c08', 'c05', 'c02'];

  // Başlangıç zamanlama notları
  static final List<FavoriteNote> initialNotes = [
    FavoriteNote(
      id: 'n1',
      stopId: 'c08',
      targetTime: '16:15',
      note: '102 kalabalıksa 7 dk sonraki 103 numaralı aracı bekle.',
      createdAt: DateTime(2026, 12, 19, 9, 10),
    ),
    FavoriteNote(
      id: 'n2',
      stopId: 'c05',
      targetTime: '12:30',
      note: 'Biniş öncesi kart bakiyesini Eğitim dolum noktasından yükle.',
      createdAt: DateTime(2026, 12, 19, 8, 45),
    ),
    FavoriteNote(
      id: 'n3',
      stopId: 'c02',
      targetTime: '08:10',
      note: '08:30 dersi için en geç 08:10’da durakta ol.',
      createdAt: DateTime(2026, 12, 18, 21, 0),
    ),
  ];

  // Kampüs ulaşım duyuruları
  static const List<Announcement> announcements = [
    Announcement(
      id: 'a1',
      title: 'Vize Haftası Ek Ring Seferleri',
      body: '08:00–19:30 saatleri arasında Yeşil (Giriş) ve Bordo (Çıkış) hatlarında ek ring araçları hizmet vermektedir.',
      dateLabel: '19 Aralık 2026',
      tag: 'ÖNEMLİ',
    ),
    Announcement(
      id: 'a2',
      title: 'Eğitim Dolum Noktası Bilgisi',
      body: 'Kampüs içerisindeki tek fiziksel kart/bilet bakiye yükleme noktası Eğitim Fakültesi durağında (C-05) yer almaktadır.',
      dateLabel: '18 Aralık 2026',
      tag: 'DOLUM',
    ),
    Announcement(
      id: 'a3',
      title: 'Doluluk Renk Göstergeleri',
      body: 'Yeşil (%0–40) rahat, turuncu (%41–75) orta ve kırmızı (%76–100) yoğun araçları temsil eder.',
      dateLabel: '15 Aralık 2026',
      tag: 'YENİ',
    ),
  ];

  // Yardımcı metotlar
  static BusStop stopById(String id) {
    return stops.firstWhere(
      (s) => s.id == id,
      orElse: () => stops.first,
    );
  }

  /// Seçili durağa göre tüm aktif otobüsleri artan varış dakikasına göre sıralar.
  static List<BusVehicle> busesSortedForStop(String stopId) {
    final sorted = List<BusVehicle>.from(vehicles);
    sorted.sort((a, b) => a.etaTo(stopId).compareTo(b.etaTo(stopId)));
    return sorted;
  }

  static List<BusVehicle> busesByDirection(StopDirection direction) {
    return vehicles.where((v) => v.direction == direction).toList();
  }

  static int averageOccupancy(List<BusVehicle> list) {
    if (list.isEmpty) return 0;
    final total = list.fold<int>(0, (sum, v) => sum + v.occupancyPercent);
    return (total / list.length).round();
  }

  /// Haversine formülüyle iki koordinat arası yaklaşık metre mesafesi (FG13 GPS analizi).
  static int distanceMeters(double lat1, double lng1, double lat2, double lng2) {
    const earthRadius = 6371000.0;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRad(lat1)) *
            math.cos(_toRad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return (earthRadius * c).round();
  }

  static double _toRad(double deg) => deg * (math.pi / 180.0);

  static int distanceMetersFromUser(BusStop stop, {double? userLat, double? userLng}) {
    return distanceMeters(
      userLat ?? mockUserLat,
      userLng ?? mockUserLng,
      stop.lat,
      stop.lng,
    );
  }

  static int walkingMinutes(int meters) => math.max(1, (meters / 80).ceil());

  static BusStop nearestStopToUser({double? userLat, double? userLng}) {
    BusStop best = stops.first;
    int bestDist = distanceMetersFromUser(best, userLat: userLat, userLng: userLng);
    for (final stop in stops.skip(1)) {
      final d = distanceMetersFromUser(stop, userLat: userLat, userLng: userLng);
      if (d < bestDist) {
        best = stop;
        bestDist = d;
      }
    }
    return best;
  }
}
