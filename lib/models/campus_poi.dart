/// OpenStreetMap Nominatim aramasından dönen kampüs içi yer/bina modeli.
class CampusPoi {
  final String placeId;
  final String displayName;
  final String shortName;
  final String category;
  final String type;
  final double lat;
  final double lng;

  const CampusPoi({
    required this.placeId,
    required this.displayName,
    required this.shortName,
    required this.category,
    required this.type,
    required this.lat,
    required this.lng,
  });

  factory CampusPoi.fromNominatimJson(Map<String, dynamic> json) {
    final display = (json['display_name'] as String?)?.trim() ?? 'Kampüs Noktası';
    final rawName = (json['name'] as String?)?.trim();
    final short = (rawName != null && rawName.isNotEmpty)
        ? rawName
        : display.split(',').first.trim();

    double parseCoord(dynamic raw) {
      if (raw is num) return raw.toDouble();
      if (raw is String) return double.tryParse(raw) ?? 0.0;
      return 0.0;
    }

    return CampusPoi(
      placeId: (json['place_id'] ?? '').toString(),
      displayName: display,
      shortName: short.isEmpty ? 'Kampüs Noktası' : short,
      category: (json['class'] ?? json['category'] ?? 'place').toString(),
      type: (json['type'] ?? 'location').toString(),
      lat: parseCoord(json['lat']),
      lng: parseCoord(json['lon'] ?? json['lng']),
    );
  }

  Map<String, dynamic> toJson() => {
        'place_id': placeId,
        'display_name': displayName,
        'name': shortName,
        'category': category,
        'type': type,
        'lat': lat,
        'lon': lng,
      };
}
