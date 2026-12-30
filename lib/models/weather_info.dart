/// Saatlik hava durumu tahmini noktası (Open-Meteo API).
class HourlyWeatherPoint {
  final String timeLabel; // örn. "14:00"
  final double temperatureC;
  final int weatherCode;
  final String conditionText;

  const HourlyWeatherPoint({
    required this.timeLabel,
    required this.temperatureC,
    required this.weatherCode,
    required this.conditionText,
  });

  factory HourlyWeatherPoint.fromJson(Map<String, dynamic> json) {
    final code = (json['weatherCode'] as num?)?.toInt() ?? 0;
    return HourlyWeatherPoint(
      timeLabel: json['timeLabel'] as String? ?? '--:--',
      temperatureC: (json['temperatureC'] as num?)?.toDouble() ?? 0.0,
      weatherCode: code,
      conditionText: json['conditionText'] as String? ??
          WeatherInfo.describeWmoCode(code),
    );
  }

  Map<String, dynamic> toJson() => {
        'timeLabel': timeLabel,
        'temperatureC': temperatureC,
        'weatherCode': weatherCode,
        'conditionText': conditionText,
      };
}

/// NÖHÜ Merkez Yerleşkesi anlık ve saatlik hava durumu modeli (Open-Meteo).
class WeatherInfo {
  final double temperatureC;
  final double apparentTempC;
  final int humidityPercent;
  final double windSpeedKmh;
  final int weatherCode;
  final String conditionText;
  final DateTime fetchedAt;
  final List<HourlyWeatherPoint> hourlyForecast;

  const WeatherInfo({
    required this.temperatureC,
    required this.apparentTempC,
    required this.humidityPercent,
    required this.windSpeedKmh,
    required this.weatherCode,
    required this.conditionText,
    required this.fetchedAt,
    this.hourlyForecast = const [],
  });

  String get shortTempText => '${temperatureC.round()}°C';

  factory WeatherInfo.fromOpenMeteoJson(
    Map<String, dynamic> json, {
    DateTime? now,
  }) {
    final current = json['current'] as Map<String, dynamic>? ?? const {};
    final code = (current['weather_code'] as num?)?.toInt() ?? 0;
    final temp = (current['temperature_2m'] as num?)?.toDouble() ?? 0.0;
    final apparent =
        (current['apparent_temperature'] as num?)?.toDouble() ?? temp;
    final humidity = (current['relative_humidity_2m'] as num?)?.toInt() ?? 0;
    final wind = (current['wind_speed_10m'] as num?)?.toDouble() ?? 0.0;

    final hourlyMap = json['hourly'] as Map<String, dynamic>? ?? const {};
    final times = (hourlyMap['time'] as List?) ?? const [];
    final temps = (hourlyMap['temperature_2m'] as List?) ?? const [];
    final codes = (hourlyMap['weather_code'] as List?) ?? const [];

    final currentTime = now ?? DateTime.now();
    final points = <HourlyWeatherPoint>[];
    final count = [times.length, temps.length, codes.length]
        .reduce((a, b) => a < b ? a : b);

    for (var i = 0; i < count; i++) {
      final rawTime = times[i]?.toString() ?? '';
      final parsed = DateTime.tryParse(rawTime);
      if (parsed != null && parsed.hour < currentTime.hour && parsed.day == currentTime.day) {
        continue;
      }
      final hh = parsed != null
          ? '${parsed.hour.toString().padLeft(2, '0')}:00'
          : (rawTime.length >= 16 ? rawTime.substring(11, 16) : '--:--');
      final hCode = (codes[i] as num?)?.toInt() ?? code;
      final hTemp = (temps[i] as num?)?.toDouble() ?? temp;
      points.add(
        HourlyWeatherPoint(
          timeLabel: hh,
          temperatureC: hTemp,
          weatherCode: hCode,
          conditionText: describeWmoCode(hCode),
        ),
      );
      if (points.length >= 8) break;
    }

    return WeatherInfo(
      temperatureC: temp,
      apparentTempC: apparent,
      humidityPercent: humidity,
      windSpeedKmh: wind,
      weatherCode: code,
      conditionText: describeWmoCode(code),
      fetchedAt: currentTime,
      hourlyForecast: points,
    );
  }

  Map<String, dynamic> toJson() => {
        'temperatureC': temperatureC,
        'apparentTempC': apparentTempC,
        'humidityPercent': humidityPercent,
        'windSpeedKmh': windSpeedKmh,
        'weatherCode': weatherCode,
        'conditionText': conditionText,
        'fetchedAt': fetchedAt.toIso8601String(),
        'hourlyForecast': hourlyForecast.map((e) => e.toJson()).toList(),
      };

  static String describeWmoCode(int code) {
    if (code == 0) return 'Açık';
    if (code == 1 || code == 2) return 'Parçalı Bulutlu';
    if (code == 3) return 'Kapalı';
    if (code == 45 || code == 48) return 'Sisli';
    if (code >= 51 && code <= 67) return 'Yağmurlu';
    if (code >= 71 && code <= 77) return 'Karlı';
    if (code >= 80 && code <= 82) return 'Sağanak';
    if (code >= 85 && code <= 86) return 'Kar Sağanağı';
    if (code >= 95) return 'Fırtınalı';
    return 'Bulutlu';
  }
}
