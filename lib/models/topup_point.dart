/// Kampüs içi kart/bilet para yükleme noktası modeli (Tek fiziksel nokta: Eğitim Fak.).
class TopUpPoint {
  final String id;
  final String name;
  final String stopId;
  final String locationNote;
  final String digitalAlternative;
  final String hoursNote;
  final double lat;
  final double lng;

  const TopUpPoint({
    required this.id,
    required this.name,
    required this.stopId,
    required this.locationNote,
    required this.digitalAlternative,
    required this.hoursNote,
    required this.lat,
    required this.lng,
  });

  factory TopUpPoint.fromJson(Map<String, dynamic> json) {
    return TopUpPoint(
      id: json['id'] as String,
      name: json['name'] as String,
      stopId: json['stopId'] as String,
      locationNote: json['locationNote'] as String,
      digitalAlternative: json['digitalAlternative'] as String,
      hoursNote: json['hoursNote'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'stopId': stopId,
        'locationNote': locationNote,
        'digitalAlternative': digitalAlternative,
        'hoursNote': hoursNote,
        'lat': lat,
        'lng': lng,
      };
}
