import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../models/announcement.dart';
import '../models/bus_stop.dart';
import '../models/bus_vehicle.dart';
import '../models/favorite_note.dart';
import '../models/topup_point.dart';

/// NÖHÜ Merkez Yerleşkesi ortak geçici veri seti (Aşama 1 / Faz 0).
/// Koordinatlar yerleşke merkezi (~37.9411, 34.6219) etrafında
/// gerçek kroki geometrisine (Yeşil Giriş / Bordo Çıkış) uygun yerleştirilmiştir.
/// Aşama 2'de REST API ve canlı GPS verisiyle değiştirilecektir.
class MockData {
  // NÖHÜ Merkez Yerleşkesi harita merkezi
  static const LatLng campusCenter = LatLng(37.9410, 34.6215);

  // Örnek kullanıcı GPS konumu (Mühendislik Fakültesi çevresi)
  static const double mockUserLat = 37.94225;
  static const double mockUserLng = 34.62235;

  // Örnek hava durumu (Aşama 2'de Open-Meteo REST API'den gelecek)
  static const String weatherTempText = '11°C';
  static const String weatherDescText = 'Parçalı Bulutlu';

  // Gerçek NÖHÜ krokisindeki 16 durak noktası
  static const List<BusStop> stops = [
    // YEŞİL HAT — Kampüse Giriş (Giriş -> Dolmuş Ana Merkez)
    BusStop(
      id: 'g01',
      code: 'G-01',
      name: 'Kampüs Giriş Durağı (Nizamiye)',
      subtitle: 'Kampüse giriş başlangıç noktası',
      direction: StopDirection.entry,
      lat: 37.94420,
      lng: 34.62540,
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
      lat: 37.94418,
      lng: 34.62240,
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
      lat: 37.94415,
      lng: 34.61980,
      mapX: 0.27,
      mapY: 0.12,
      distanceToTopUpMeters: 350,
      orderIndex: 3,
    ),
    BusStop(
      id: 'g04',
      code: 'G-04',
      name: 'Külçek Durağı',
      subtitle: 'Sol üst çevre yolu durağı',
      direction: StopDirection.entry,
      lat: 37.94285,
      lng: 34.61775,
      mapX: 0.10,
      mapY: 0.28,
      distanceToTopUpMeters: 290,
      orderIndex: 4,
    ),
    BusStop(
      id: 'g05',
      code: 'G-05',
      name: 'Spor Salonu Durağı',
      subtitle: 'Sol orta çevre yolu durağı',
      direction: StopDirection.entry,
      lat: 37.94095,
      lng: 34.61775,
      mapX: 0.10,
      mapY: 0.48,
      distanceToTopUpMeters: 240,
      orderIndex: 5,
    ),
    BusStop(
      id: 'g06',
      code: 'G-06',
      name: 'Kız Yurdu Giriş Durağı',
      subtitle: 'Sol alt çevre yolu — yurtlar girişi',
      direction: StopDirection.entry,
      lat: 37.93905,
      lng: 34.61775,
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
      lat: 37.93780,
      lng: 34.62540,
      mapX: 0.80,
      mapY: 0.84,
      distanceToTopUpMeters: 640,
      orderIndex: 7,
    ),
    // BORDO HAT — Kampüsten Çıkış (Dolmuş Ana Merkez -> Çıkış)
    BusStop(
      id: 'c01',
      code: 'C-01',
      name: 'Kız Yurdu 2. Durak',
      subtitle: 'Alt koridor sağ (yurtlar dönüşü)',
      direction: StopDirection.exit,
      lat: 37.93800,
      lng: 34.62230,
      mapX: 0.50,
      mapY: 0.86,
      distanceToTopUpMeters: 470,
      orderIndex: 8,
    ),
    BusStop(
      id: 'c02',
      code: 'C-02',
      name: 'Kız Yurdu 1. Durak',
      subtitle: 'Alt koridor sol (yurtlar bölgesi)',
      direction: StopDirection.exit,
      lat: 37.93800,
      lng: 34.61975,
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
      lat: 37.93935,
      lng: 34.62385,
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
      lat: 37.94040,
      lng: 34.62130,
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
      lat: 37.94085,
      lng: 34.61910,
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
      lat: 37.94210,
      lng: 34.61910,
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
      lat: 37.94295,
      lng: 34.62075,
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
      lat: 37.94295,
      lng: 34.62310,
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
      lat: 37.94305,
      lng: 34.62580,
      mapX: 0.85,
      mapY: 0.24,
      distanceToTopUpMeters: 590,
      orderIndex: 16,
    ),
  ];

  // Yeşil Hat (Giriş) güzergâh çizgisi koordinatları
  static const List<LatLng> entryRouteLatLngs = [
    LatLng(37.94420, 34.62540), // G-01 Giriş
    LatLng(37.94418, 34.62240), // G-02 Müh (Giriş)
    LatLng(37.94415, 34.61980), // G-03 Diş (Giriş)
    LatLng(37.94415, 34.61775), // Sol üst köşe
    LatLng(37.94285, 34.61775), // G-04 Külçek
    LatLng(37.94095, 34.61775), // G-05 Spor Salonu
    LatLng(37.93905, 34.61775), // G-06 Kız Yurdu Giriş
    LatLng(37.93780, 34.61775), // Sol alt köşe
    LatLng(37.93780, 34.62540), // M-00 Dolmuş Ana Merkez
  ];

  // Bordo Hat (Çıkış) güzergâh çizgisi koordinatları
  static const List<LatLng> exitRouteLatLngs = [
    LatLng(37.93780, 34.62540), // M-00 Dolmuş Ana Merkez
    LatLng(37.93800, 34.62230), // C-01 Kız Yurdu 2
    LatLng(37.93800, 34.61975), // C-02 Kız Yurdu 1
    LatLng(37.93800, 34.61825), // Dönüş
    LatLng(37.93935, 34.61825),
    LatLng(37.93935, 34.62500), // C-03 Yemekhane & Çarşı dönüşü
    LatLng(37.94040, 34.62500),
    LatLng(37.94040, 34.61910), // C-04 Kütüphane -> C-05 Eğitim
    LatLng(37.94085, 34.61910), // C-05 Eğitim (Dolum)
    LatLng(37.94210, 34.61910), // C-06 Laboratuvar
    LatLng(37.94295, 34.61910), // Sol iç köşe
    LatLng(37.94295, 34.62075), // C-07 Diş Hekimliği
    LatLng(37.94295, 34.62310), // C-08 Mühendislik
    LatLng(37.94305, 34.62580), // C-09 Çıkış
    LatLng(37.94420, 34.62690), // Kampüs dışına çıkış oku
  ];

  // Tek fiziksel kart dolum noktası: Eğitim Fakültesi (C-05)
  static const TopUpPoint educationTopUpPoint = TopUpPoint(
    id: 'topup_egitim',
    name: 'Eğitim Fakültesi Kart Dolum Noktası',
    stopId: 'c05',
    locationNote: 'Eğitim Fakültesi Durağı (C-05) yanında • Bordo Hat',
    digitalAlternative: 'Çevrimiçi alternatif: Kentkart Mobil Uygulaması',
    hoursNote: 'Çalışma saatleri geliştirme sürecinde sahada teyit edilecektir.',
    lat: 37.94085,
    lng: 34.61910,
  );

  // 4 simüle edilmiş aktif kampüs otobüsü
  static final List<BusVehicle> vehicles = [
    const BusVehicle(
      id: 'ring101',
      code: 'Ring-101',
      direction: StopDirection.entry,
      currentStopId: 'g02',
      lat: 37.94418,
      lng: 34.62130,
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
      lat: 37.94295,
      lng: 34.62195,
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
      lat: 37.94040,
      lng: 34.62260,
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
      lat: 37.94010,
      lng: 34.61775,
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
