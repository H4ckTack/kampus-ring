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

  BusVehicle copyWith({
    String? id,
    String? code,
    StopDirection? direction,
    String? currentStopId,
    double? lat,
    double? lng,
    int? occupancyPercent,
    String? statusNote,
    Map<String, int>? etaByStopId,
  }) {
    return BusVehicle(
      id: id ?? this.id,
      code: code ?? this.code,
      direction: direction ?? this.direction,
      currentStopId: currentStopId ?? this.currentStopId,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      occupancyPercent: occupancyPercent ?? this.occupancyPercent,
      statusNote: statusNote ?? this.statusNote,
      etaByStopId: etaByStopId ?? this.etaByStopId,
    );
  }

  factory BusVehicle.fromJson(Map<String, dynamic> json) {
    final rawEtas = (json['etaByStopId'] as Map?) ?? const {};
    final parsedEtas = <String, int>{};
    rawEtas.forEach((k, v) {
      if (k != null && v is num) {
        parsedEtas[k.toString()] = v.toInt();
      }
    });
    final occ = ((json['occupancyPercent'] as num?)?.toInt() ?? 0).clamp(0, 100);
    return BusVehicle(
      id: (json['id'] as String?)?.trim() ?? '',
      code: (json['code'] as String?)?.trim() ?? 'Ring',
      direction: StopDirectionExt.fromString(
        (json['direction'] as String?)?.trim() ?? 'entry',
      ),
      currentStopId: (json['currentStopId'] as String?)?.trim() ?? '',
      lat: (json['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] as num?)?.toDouble() ?? 0.0,
      occupancyPercent: occ,
      statusNote: (json['statusNote'] as String?)?.trim() ?? '',
      etaByStopId: parsedEtas,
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
