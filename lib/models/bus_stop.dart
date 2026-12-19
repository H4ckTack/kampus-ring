/// Kampüs içi durak ve otobüs hat yönü.
enum StopDirection {
  entry, // Yeşil Hat — Kampüse Giriş
  exit,  // Bordo Hat — Kampüsten Çıkış
  hub,   // Dolmuş Ana Merkez (Aktarma / Başlangıç-Bitiş)
}

extension StopDirectionExt on StopDirection {
  String get label {
    switch (this) {
      case StopDirection.entry:
        return 'Giriş (Yeşil Hat)';
      case StopDirection.exit:
        return 'Çıkış (Bordo Hat)';
      case StopDirection.hub:
        return 'Ana Merkez';
    }
  }

  String get shortLabel {
    switch (this) {
      case StopDirection.entry:
        return 'Giriş';
      case StopDirection.exit:
        return 'Çıkış';
      case StopDirection.hub:
        return 'Merkez';
    }
  }

  String get apiValue => name;

  static StopDirection fromString(String value) {
    switch (value) {
      case 'entry':
        return StopDirection.entry;
      case 'exit':
        return StopDirection.exit;
      default:
        return StopDirection.hub;
    }
  }
}

/// NÖHÜ Merkez Yerleşke kampüs içi otobüs durağı modeli.
class BusStop {
  final String id;
  final String code;
  final String name;
  final String subtitle;
  final StopDirection direction;
  final double lat;
  final double lng;
  final double mapX; // 0..1 arası şematik kroki X konumu
  final double mapY; // 0..1 arası şematik kroki Y konumu
  final bool hasTopUpPoint;
  final int distanceToTopUpMeters;
  final int orderIndex;

  const BusStop({
    required this.id,
    required this.code,
    required this.name,
    required this.subtitle,
    required this.direction,
    required this.lat,
    required this.lng,
    required this.mapX,
    required this.mapY,
    this.hasTopUpPoint = false,
    required this.distanceToTopUpMeters,
    required this.orderIndex,
  });

  factory BusStop.fromJson(Map<String, dynamic> json) {
    return BusStop(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      subtitle: json['subtitle'] as String,
      direction: StopDirectionExt.fromString(json['direction'] as String),
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      mapX: (json['mapX'] as num).toDouble(),
      mapY: (json['mapY'] as num).toDouble(),
      hasTopUpPoint: json['hasTopUpPoint'] as bool? ?? false,
      distanceToTopUpMeters: (json['distanceToTopUpMeters'] as num).toInt(),
      orderIndex: (json['orderIndex'] as num).toInt(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'subtitle': subtitle,
        'direction': direction.apiValue,
        'lat': lat,
        'lng': lng,
        'mapX': mapX,
        'mapY': mapY,
        'hasTopUpPoint': hasTopUpPoint,
        'distanceToTopUpMeters': distanceToTopUpMeters,
        'orderIndex': orderIndex,
      };
}
