import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../models/announcement.dart';
import '../models/bus_stop.dart';
import '../models/bus_vehicle.dart';
import '../models/favorite_note.dart';
import '../models/topup_point.dart';

/// NÖHÜ Merkez Yerleşkesi ortak veri seti (Aşama 1).
/// Güzergâh ve durak koordinatları OpenStreetMap üzerindeki gerçek NÖHÜ
/// yol düğümlerinden (W:150159315, W:685641432, W:327275005, W:753627234,
/// W:753627232, W:622106394, W:753627233, W:327275348, W:150159326)
/// ve kampüs içi gözlem çizimlerinden birebir alınmıştır.
/// Aşama 2'de REST API ve canlı GPS verisiyle değiştirilecektir.
class MockData {
  // NÖHÜ Merkez Yerleşkesi harita merkezi (Nizamiye <-> Kız Yurtları tam sığar)
  static const LatLng campusCenter = LatLng(37.9385, 34.6206);

  // Örnek kullanıcı GPS konumu (Mühendislik Fakültesi çevresi)
  static const double mockUserLat = 37.94175;
  static const double mockUserLng = 34.62185;

  // Örnek hava durumu (Aşama 2'de Open-Meteo REST API'den gelecek)
  static const String weatherTempText = '11°C';
  static const String weatherDescText = 'Parçalı Bulutlu';

  // Gerçek NÖHÜ OSM yolları ve yurtlar/merkez konumuna oturtulmuş 16 durak noktası
  static const List<BusStop> stops = [
    // YEŞİL HAT — Kampüse Giriş (Mühendislik -> Diş -> Külçek -> Spor Salonu -> Tıp -> Yurtlar -> Merkez)
    BusStop(
      id: 'g01',
      code: 'G-01',
      name: 'Mühendislik (Giriş) Durağı',
      subtitle: 'Kampüs Çıkış (C-09) karşısı — ilk giriş durağı',
      direction: StopDirection.entry,
      lat: 37.94303,
      lng: 34.62295,
      mapX: 0.58,
      mapY: 0.12,
      distanceToTopUpMeters: 842,
      orderIndex: 1,
    ),
    BusStop(
      id: 'g02',
      code: 'G-02',
      name: 'Diş Hekimliği (Giriş) Durağı',
      subtitle: 'Üst koridor — Diş Hekimliği yönü',
      direction: StopDirection.entry,
      lat: 37.94181,
      lng: 34.62029,
      mapX: 0.36,
      mapY: 0.12,
      distanceToTopUpMeters: 636,
      orderIndex: 2,
    ),
    BusStop(
      id: 'g03',
      code: 'G-03',
      name: 'Külçek Durağı',
      subtitle: 'Batı çevre yolu — Diş Hekimliği (C-07) karşısı',
      direction: StopDirection.entry,
      lat: 37.94025,
      lng: 34.61770,
      mapX: 0.10,
      mapY: 0.28,
      distanceToTopUpMeters: 457,
      orderIndex: 3,
    ),
    BusStop(
      id: 'g04',
      code: 'G-04',
      name: 'Spor Salonu Durağı',
      subtitle: 'Batı orta çevre yolu durağı',
      direction: StopDirection.entry,
      lat: 37.93773,
      lng: 34.61686,
      mapX: 0.10,
      mapY: 0.44,
      distanceToTopUpMeters: 235,
      orderIndex: 4,
    ),
    BusStop(
      id: 'g05',
      code: 'G-05',
      name: 'Tıp Fakültesi Durağı',
      subtitle: 'Tıp Fakültesi önü — Eğitim Fakültesi (C-05) karşısı',
      direction: StopDirection.entry,
      lat: 37.93612,
      lng: 34.61865,
      mapX: 0.10,
      mapY: 0.57,
      distanceToTopUpMeters: 14,
      orderIndex: 5,
    ),
    BusStop(
      id: 'g06',
      code: 'G-06',
      name: 'Kız Yurdu Giriş Durağı',
      subtitle: 'Tenis kortları sağ kenarı — yurtlar girişi',
      direction: StopDirection.entry,
      lat: 37.93385,
      lng: 34.61980,
      mapX: 0.10,
      mapY: 0.72,
      distanceToTopUpMeters: 279,
      orderIndex: 6,
    ),
    // MERKEZ (Kız Yurtları doğu ucu — pembe daireyle işaretlenen binanın yanı)
    BusStop(
      id: 'm00',
      code: 'M-00',
      name: 'Dolmuş Ana Merkez',
      subtitle: 'Hareket merkezi — Yurtlar yanı (Giriş sonu / Çıkış başlangıcı)',
      direction: StopDirection.hub,
      lat: 37.93475,
      lng: 34.62280,
      mapX: 0.80,
      mapY: 0.84,
      distanceToTopUpMeters: 392,
      orderIndex: 7,
    ),
    // BORDO HAT — Kampüsten Çıkış (Merkez -> Yurtlar -> Kısa U-Dönüşü -> Eğitim -> Lab -> Diş -> Müh -> Çıkış)
    BusStop(
      id: 'c01',
      code: 'C-01',
      name: 'Kız Yurdu 2. Durak',
      subtitle: 'Kız yurtları önü (merkez sonrası ilk çıkış durağı)',
      direction: StopDirection.exit,
      lat: 37.93414,
      lng: 34.62191,
      mapX: 0.50,
      mapY: 0.86,
      distanceToTopUpMeters: 362,
      orderIndex: 8,
    ),
    BusStop(
      id: 'c02',
      code: 'C-02',
      name: 'Kız Yurdu 1. Durak',
      subtitle: 'Kız yurtları batı ucu (tenis kortları yakını)',
      direction: StopDirection.exit,
      lat: 37.93345,
      lng: 34.62090,
      mapX: 0.27,
      mapY: 0.86,
      distanceToTopUpMeters: 362,
      orderIndex: 9,
    ),
    BusStop(
      id: 'c03',
      code: 'C-03',
      name: 'Merkez Yemekhane & Çarşı Durağı',
      subtitle: 'Kız yurdundan sonraki ilk durak (C-04 karşısı)',
      direction: StopDirection.exit,
      lat: 37.93622,
      lng: 34.62124,
      mapX: 0.63,
      mapY: 0.70,
      distanceToTopUpMeters: 219,
      orderIndex: 10,
    ),
    BusStop(
      id: 'c04',
      code: 'C-04',
      name: 'Merkez Kütüphane & Fen-Edebiyat Durağı',
      subtitle: 'Kavşak U-dönüşü sonrası dönüş şeridi',
      direction: StopDirection.exit,
      lat: 37.93632,
      lng: 34.62113,
      mapX: 0.39,
      mapY: 0.58,
      distanceToTopUpMeters: 210,
      orderIndex: 11,
    ),
    BusStop(
      id: 'c05',
      code: 'C-05',
      name: 'Eğitim Fakültesi Durağı',
      subtitle: 'Kart / bilet para yükleme noktası burada',
      direction: StopDirection.exit,
      lat: 37.93622,
      lng: 34.61874,
      mapX: 0.20,
      mapY: 0.50,
      hasTopUpPoint: true,
      distanceToTopUpMeters: 0,
      orderIndex: 12,
    ),
    BusStop(
      id: 'c06',
      code: 'C-06',
      name: 'Merkezi Araştırma Laboratuvarı Durağı',
      subtitle: 'Merkezi Araştırma Laboratuvarı önü',
      direction: StopDirection.exit,
      lat: 37.93780,
      lng: 34.61701,
      mapX: 0.20,
      mapY: 0.36,
      distanceToTopUpMeters: 232,
      orderIndex: 13,
    ),
    BusStop(
      id: 'c07',
      code: 'C-07',
      name: 'Diş Hekimliği Durağı',
      subtitle: 'Üst iç koridor — Külçek (G-03) karşısı',
      direction: StopDirection.exit,
      lat: 37.94016,
      lng: 34.61779,
      mapX: 0.35,
      mapY: 0.24,
      distanceToTopUpMeters: 446,
      orderIndex: 14,
    ),
    BusStop(
      id: 'c08',
      code: 'C-08',
      name: 'Mühendislik Fakültesi Durağı',
      subtitle: 'Mühendislik Fakültesi önü — G-02 sağ çaprazı',
      direction: StopDirection.exit,
      lat: 37.94194,
      lng: 34.62078,
      mapX: 0.58,
      mapY: 0.24,
      distanceToTopUpMeters: 661,
      orderIndex: 15,
    ),
    BusStop(
      id: 'c09',
      code: 'C-09',
      name: 'Kampüs Çıkış Durağı',
      subtitle: 'Kampüs çıkış kapısı öncesi son durak',
      direction: StopDirection.exit,
      lat: 37.94292,
      lng: 34.62302,
      mapX: 0.85,
      mapY: 0.24,
      distanceToTopUpMeters: 834,
      orderIndex: 16,
    ),
  ];

  // Gerçek OSM Yeşil Hat (Kampüse Giriş -> Mühendislik -> Diş -> Külçek -> Spor -> Tıp -> Yurtlar -> Merkez)
  static const List<LatLng> entryRouteLatLngs = [
    // W:150159315 — Kampüs giriş yolu (kapıda durak yok)
    LatLng(37.94443, 34.62361),
    LatLng(37.94337, 34.62389),
    // W:685641432 — Kuzeybatı ve batı çevre yolu
    LatLng(37.94321, 34.62342),
    LatLng(37.94303, 34.62295), // G-01 Mühendislik (Giriş) — C-09 karşısı
    LatLng(37.94235, 34.62123),
    LatLng(37.94181, 34.62029), // G-02 Diş Hekimliği (Giriş)
    LatLng(37.94120, 34.61927),
    LatLng(37.94025, 34.61770), // G-03 Külçek
    LatLng(37.93941, 34.61633),
    LatLng(37.93936, 34.61628),
    LatLng(37.93923, 34.61613),
    LatLng(37.93911, 34.61607),
    LatLng(37.93893, 34.61603),
    LatLng(37.93879, 34.61600),
    LatLng(37.93858, 34.61606),
    LatLng(37.93843, 34.61615),
    LatLng(37.93773, 34.61686), // G-04 Spor Salonu
    LatLng(37.93732, 34.61733),
    // W:327275005 — Güney sapağına yaklaşım
    LatLng(37.93675, 34.61795),
    LatLng(37.93612, 34.61865), // G-05 Tıp Fakültesi — C-05 Eğitim karşısı
    LatLng(37.93594, 34.61885),
    LatLng(37.93565, 34.61917),
    // W:753627234 — Güneye Kız Yurtları sapağına iniş
    LatLng(37.93547, 34.61930),
    LatLng(37.93536, 34.61938),
    LatLng(37.93510, 34.61951),
    LatLng(37.93483, 34.61963),
    // W:753627232 — İki yeşil tenis kortunun sağından iniş
    LatLng(37.93385, 34.61980), // G-06 Kız Yurdu Giriş
    LatLng(37.93291, 34.61996),
    // W:622106394 — Kız Yurtları önünden Dolmuş Ana Merkez'e
    LatLng(37.93295, 34.62015),
    LatLng(37.93305, 34.62034),
    LatLng(37.93398, 34.62171),
    LatLng(37.93414, 34.62195),
    LatLng(37.93475, 34.62284), // M-00 Dolmuş Ana Merkez
  ];

  // Gerçek OSM Bordo Hat (Dolmuş Ana Merkez -> Yurtlar -> Tenis Kortları -> Mavi U-Dönüşü -> Eğitim -> Çıkış)
  static const List<LatLng> exitRouteLatLngs = [
    // M-00 çıkışı — Kız Yurtları boyunca güneybatıya (hafif sağ şerit ofseti)
    LatLng(37.93479, 34.62276),
    LatLng(37.93418, 34.62187), // C-01 yakını
    LatLng(37.93349, 34.62086), // C-02 yakını
    LatLng(37.93309, 34.62026),
    LatLng(37.93295, 34.62004),
    // W:753627232 — Tenis kortlarının sağından kuzeye çıkış
    LatLng(37.93483, 34.61968),
    // W:753627233 (ow=yes) — Ana ringe katılım
    LatLng(37.93501, 34.61967),
    LatLng(37.93514, 34.61974),
    LatLng(37.93524, 34.61988),
    LatLng(37.93541, 34.62013),
    LatLng(37.93559, 34.62036),
    // Kısa U-Dönüşü — gerçek OSM kavşak bağlantı yolu (way:753627236) üzerinden döner
    LatLng(37.93622, 34.62124), // C-03 Merkez Yemekhane & Çarşı (C-04 karşısı)
    LatLng(37.93665, 34.62183),
    LatLng(37.93676, 34.62173), // way:753627236 karşı şerit (W:327275348)
    LatLng(37.93632, 34.62113), // C-04 Merkez Kütüphane & Fen-Edebiyat
    LatLng(37.93570, 34.62028),
    LatLng(37.93559, 34.61985),
    LatLng(37.93559, 34.61969),
    LatLng(37.93569, 34.61935),
    LatLng(37.93602, 34.61896),
    // Eğitim (C-05, Tek Fiziksel TL Dolum) -> Merkezi Araştırma Lab (C-06) -> Diş (C-07) -> Müh (C-08) -> Çıkış (C-09)
    LatLng(37.93622, 34.61874), // C-05 Eğitim (Tek Fiziksel Dolum)
    LatLng(37.93651, 34.61842),
    LatLng(37.93739, 34.61745),
    LatLng(37.93780, 34.61701), // C-06 Merkezi Araştırma Laboratuvarı
    LatLng(37.93839, 34.61637),
    LatLng(37.93862, 34.61620),
    LatLng(37.93897, 34.61618),
    LatLng(37.93920, 34.61628),
    LatLng(37.93934, 34.61643),
    LatLng(37.94016, 34.61779), // C-07 Diş Hekimliği (G-03 Külçek karşısı)
    LatLng(37.94040, 34.61820),
    LatLng(37.94194, 34.62078), // C-08 Mühendislik Fakültesi
    LatLng(37.94225, 34.62130),
    LatLng(37.94239, 34.62159),
    LatLng(37.94256, 34.62198),
    LatLng(37.94283, 34.62262),
    LatLng(37.94292, 34.62302), // C-09 Kampüs Çıkış
    LatLng(37.94324, 34.62392),
    // W:150159326 — Kampüs Çıkış Kapısı
    LatLng(37.94340, 34.62403),
    LatLng(37.94417, 34.62385),
    LatLng(37.94449, 34.62385),
  ];

  // Tek fiziksel kart dolum noktası: Eğitim Fakültesi (C-05 — Ekran görüntüsü 10)
  static const TopUpPoint educationTopUpPoint = TopUpPoint(
    id: 'topup_egitim',
    name: 'Eğitim Fakültesi Kart Dolum Noktası',
    stopId: 'c05',
    locationNote: 'Eğitim Fakültesi Durağı (C-05) yanında • Bordo Hat',
    digitalAlternative: 'Çevrimiçi alternatif: Kentkart Mobil Uygulaması',
    hoursNote: 'Çalışma saatleri geliştirme sürecinde sahada teyit edilecektir.',
    lat: 37.93622,
    lng: 34.61874,
  );

  // 4 simüle edilmiş aktif kampüs otobüsü (gerçek yeni OSM rotası üzerinde)
  static final List<BusVehicle> vehicles = [
    const BusVehicle(
      id: 'ring101',
      code: 'Ring-101',
      direction: StopDirection.entry,
      currentStopId: 'g01',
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
      lat: 37.94040,
      lng: 34.61820,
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
      lat: 37.93632,
      lng: 34.62113,
      occupancyPercent: 58,
      statusNote: 'Kavşak U-dönüşünden Merkez Kütüphane (C-04) yönüne dönüyor',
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
      currentStopId: 'g06',
      lat: 37.93398,
      lng: 34.61982,
      occupancyPercent: 20,
      statusNote: 'Tenis kortları yanından Kız Yurtları / Merkez yönünde',
      etaByStopId: {
        'g01': 8,
        'g02': 9,
        'g03': 10,
        'g04': 12,
        'g05': 14,
        'g06': 1,
        'm00': 3,
        'c01': 4,
        'c02': 5,
        'c03': 7,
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
