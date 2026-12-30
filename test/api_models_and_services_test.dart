import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kampus_ring/models/announcement.dart';
import 'package:kampus_ring/models/bus_stop.dart';
import 'package:kampus_ring/models/bus_vehicle.dart';
import 'package:kampus_ring/models/campus_poi.dart';
import 'package:kampus_ring/models/topup_point.dart';
import 'package:kampus_ring/models/weather_info.dart';
import 'package:kampus_ring/providers/transit_provider.dart';
import 'package:kampus_ring/services/api_exception.dart';
import 'package:kampus_ring/services/kampus_api_service.dart';
import 'package:kampus_ring/services/weather_service.dart';

void main() {
  group('Null-safe JSON models', () {
    test('BusStop handles missing/null optional fields', () {
      final stop = BusStop.fromJson({'id': 'c08', 'code': 'C-08'});
      expect(stop.id, 'c08');
      expect(stop.name, 'Bilinmeyen Durak');
      expect(stop.hasTopUpPoint, false);
      expect(stop.direction, StopDirection.hub);
    });

    test('BusVehicle clamps occupancy and parses ETA map safely', () {
      final bus = BusVehicle.fromJson({
        'id': 'r1',
        'code': 'Ring-101',
        'direction': 'entry',
        'occupancyPercent': 140,
        'etaByStopId': {'c08': 5, 'bad': 'x'},
      });
      expect(bus.occupancyPercent, 100);
      expect(bus.etaTo('c08'), 5);
      expect(bus.etaTo('missing'), 20);
    });

    test('TopUpPoint and Announcement parse gracefully', () {
      final tp = TopUpPoint.fromJson({'id': 't1'});
      final ann = Announcement.fromJson({'id': 'a1', 'title': 'Test'});
      expect(tp.stopId, 'c05');
      expect(ann.tag, 'BİLGİ');
    });

    test('WeatherInfo parses Open-Meteo JSON and WMO code', () {
      final info = WeatherInfo.fromOpenMeteoJson(
        {
          'current': {
            'temperature_2m': 9.6,
            'apparent_temperature': 7.2,
            'relative_humidity_2m': 68,
            'weather_code': 61,
            'wind_speed_10m': 14.3,
          },
          'hourly': {
            'time': ['2026-12-30T15:00', '2026-12-30T16:00'],
            'temperature_2m': [10.0, 9.0],
            'weather_code': [61, 3],
          },
        },
        now: DateTime(2026, 12, 30, 12, 0),
      );
      expect(info.shortTempText, '10°C');
      expect(info.conditionText, 'Yağmurlu');
      expect(info.humidityPercent, 68);
      expect(info.hourlyForecast.length, 2);
      expect(info.hourlyForecast.last.conditionText, 'Kapalı');
    });

    test('CampusPoi parses Nominatim string lat/lon safely', () {
      final poi = CampusPoi.fromNominatimJson({
        'place_id': 12345,
        'name': 'Mühendislik Fakültesi',
        'display_name': 'Mühendislik Fakültesi, Niğde',
        'class': 'building',
        'type': 'university',
        'lat': '37.94225',
        'lon': '34.62130',
      });
      expect(poi.shortName, 'Mühendislik Fakültesi');
      expect(poi.lat, closeTo(37.94225, 0.00001));
      expect(poi.lng, closeTo(34.62130, 0.00001));
    });
  });

  group('WeatherService & KampusApiService', () {
    test('WeatherService returns WeatherInfo on HTTP 200', () async {
      final client = MockClient((_) async {
        return http.Response.bytes(
          utf8.encode(jsonEncode({
            'current': {'temperature_2m': 8.2, 'weather_code': 0},
          })),
          200,
        );
      });
      final service = WeatherService(client: client);
      final w = await service.fetchCampusWeather();
      expect(w.conditionText, 'Açık');
      expect(w.shortTempText, '8°C');
    });

    test('WeatherService throws ApiException on HTTP 500 and invalid JSON', () async {
      final errService = WeatherService(
        client: MockClient((_) async => http.Response('err', 500)),
      );
      await expectLater(
        errService.fetchCampusWeather(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500)),
      );

      final badJsonService = WeatherService(
        client: MockClient((_) async => http.Response('{not-json', 200)),
      );
      await expectLater(
        badJsonService.fetchCampusWeather(),
        throwsA(isA<ApiException>()),
      );
    });

    test('KampusApiService throws ApiException on HTTP 404', () async {
      final service = KampusApiService(
        client: MockClient((_) async => http.Response('Not Found', 404)),
      );
      await expectLater(
        service.fetchStops(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 404)),
      );
    });
  });

  group('TransitProvider state transitions', () {
    test('transitions to empty when stops list is empty', () async {
      final apiClient = MockClient((request) async {
        if (request.url.path.endsWith('stops.json')) {
          return http.Response('[]', 200);
        }
        if (request.url.path.endsWith('vehicles.json')) {
          return http.Response('[]', 200);
        }
        if (request.url.path.endsWith('topup_point.json')) {
          return http.Response('{"id":"t1"}', 200);
        }
        return http.Response('[]', 200);
      });
      final weatherClient = MockClient((_) async => http.Response('{"current":{"temperature_2m":5,"weather_code":1}}', 200));
      final provider = TransitProvider(
        apiService: KampusApiService(client: apiClient),
        weatherService: WeatherService(client: weatherClient),
      );

      await provider.loadAll();
      expect(provider.status, LoadStatus.empty);
      expect(provider.stops, isEmpty);
      expect(provider.weather?.shortTempText, '5°C');
    });

    test('transitions to error on API failure and recovers on retry', () async {
      var fail = true;
      final apiClient = MockClient((request) async {
        if (fail) return http.Response('fail', 500);
        if (request.url.path.endsWith('stops.json')) {
          return http.Response.bytes(
            utf8.encode(jsonEncode([{'id': 'c08', 'code': 'C-08', 'name': 'Müh', 'direction': 'exit'}])),
            200,
          );
        }
        if (request.url.path.endsWith('vehicles.json')) {
          return http.Response('[]', 200);
        }
        if (request.url.path.endsWith('topup_point.json')) {
          return http.Response('{"id":"t1","stopId":"c05"}', 200);
        }
        return http.Response('[]', 200);
      });
      final weatherClient = MockClient((_) async => http.Response('err', 500));
      final provider = TransitProvider(
        apiService: KampusApiService(client: apiClient),
        weatherService: WeatherService(client: weatherClient),
      );

      await provider.loadAll();
      expect(provider.status, LoadStatus.error);
      expect(provider.errorMessage, isNotNull);

      fail = false;
      await provider.retry();
      expect(provider.status, LoadStatus.success);
      expect(provider.stops.length, 1);
    });
  });
}
