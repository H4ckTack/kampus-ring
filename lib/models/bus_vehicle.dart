import 'bus_stop.dart';

/// Kampüs içi simüle edilmiş otobüs aracı modeli.
class BusVehicle {
  final String id;
  final String code;
  final StopDirection direction;
  final String currentStopId;
  final double lat;
  final double lng;
  final int occupancyPercent; // 0..100
  final String statusNote;
  final Map<String, int> etaByStopId; // stopId -> tahmini varış süresi (dk)

  const BusVehicle({
    required this.id,
    required this.code,
    required this.direction,
    required this.currentStopId,
    required this.lat,
    required this.lng,
    required this.occupancyPercent,
    required this.statusNote,
    required this.etaByStopId,
  });

  int etaTo(String stopId) => etaByStopId[stopId] ?? 20;

  String get occupancyLabel {
    if (occupancyPercent <= 40) return 'Rahat';
    if (occupancyPercent <= 75) return 'Orta';
    return 'Yoğun';
  }

  String get occupancyAdvice {
    if (occupancyPercent <= 40) return 'Oturma yeri bulunabilir.';
    if (occupancyPercent <= 75) return 'Orta yoğunlukta, binilebilir.';
    return 'Yoğun; sonraki araç daha rahat olabilir.';
  }

  factory BusVehicle.fromJson(Map<String, dynamic> json) {
    final rawEtas = (json['etaByStopId'] as Map<String, dynamic>? ?? {});
    return BusVehicle(
      id: json['id'] as String,
      code: json['code'] as String,
      direction: StopDirectionExt.fromString(json['direction'] as String),
      currentStopId: json['currentStopId'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      occupancyPercent: (json['occupancyPercent'] as num).toInt(),
      statusNote: json['statusNote'] as String,
      etaByStopId: rawEtas.map((k, v) => MapEntry(k, (v as num).toInt())),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'direction': direction.apiValue,
        'currentStopId': currentStopId,
        'lat': lat,
        'lng': lng,
        'occupancyPercent': occupancyPercent,
        'statusNote': statusNote,
        'etaByStopId': etaByStopId,
      };
}
