import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kampus_ring/data/mock_data.dart';
import 'package:kampus_ring/main.dart';
import 'package:kampus_ring/providers/transit_provider.dart';
import 'package:kampus_ring/services/kampus_api_service.dart';
import 'package:kampus_ring/services/weather_service.dart';

TransitProvider _buildMockTransitProvider({int statusCode = 200, bool emptyStops = false}) {
  final apiClient = MockClient((request) async {
    if (statusCode != 200) {
      return http.Response('Server Error', statusCode);
    }
    final path = request.url.path;
    if (path.endsWith('stops.json')) {
      final list = emptyStops
          ? const []
          : MockData.stops.map((s) => s.toJson()).toList();
      return http.Response.bytes(utf8.encode(jsonEncode(list)), 200);
    }
    if (path.endsWith('vehicles.json')) {
      final list = MockData.vehicles.map((v) => v.toJson()).toList();
      return http.Response.bytes(utf8.encode(jsonEncode(list)), 200);
    }
    if (path.endsWith('topup_point.json')) {
      return http.Response.bytes(
        utf8.encode(jsonEncode(MockData.educationTopUpPoint.toJson())),
        200,
      );
    }
    if (path.endsWith('announcements.json')) {
      final list = MockData.announcements.map((a) => a.toJson()).toList();
      return http.Response.bytes(utf8.encode(jsonEncode(list)), 200);
    }
    return http.Response('Not Found', 404);
  });

  final weatherClient = MockClient((request) async {
    return http.Response.bytes(
      utf8.encode(jsonEncode({
        'current': {
          'temperature_2m': 12.4,
          'apparent_temperature': 10.8,
          'relative_humidity_2m': 55,
          'weather_code': 2,
          'wind_speed_10m': 11.2,
        },
        'hourly': {
          'time': ['2026-12-30T13:00', '2026-12-30T14:00'],
          'temperature_2m': [12.0, 13.0],
          'weather_code': [2, 1],
        },
      })),
      200,
    );
  });

  return TransitProvider(
    apiService: KampusApiService(client: apiClient),
    weatherService: WeatherService(client: weatherClient),
  );
}

void main() {
  testWidgets('KampusRingApp renders 4 NavigationBar destinations and live weather', (
    WidgetTester tester,
  ) async {
    final transit = _buildMockTransitProvider();
    await transit.loadAll();

    await tester.pumpWidget(KampusRingApp(transitProvider: transit));
    await tester.pumpAndSettle();

    expect(find.text('Harita'), findsOneWidget);
    expect(find.text('Duraklar'), findsOneWidget);
    expect(find.text('Analiz'), findsOneWidget);
    expect(find.text('Favoriler'), findsOneWidget);
    expect(find.textContaining('Niğde: 12°C'), findsOneWidget);
  });

  testWidgets('Error state displays Tekrar Dene button and recovers on retry', (
    WidgetTester tester,
  ) async {
    var shouldFail = true;
    final apiClient = MockClient((request) async {
      if (shouldFail) {
        return http.Response('Unavailable', 503);
      }
      final path = request.url.path;
      if (path.endsWith('stops.json')) {
        return http.Response.bytes(
          utf8.encode(jsonEncode(MockData.stops.map((s) => s.toJson()).toList())),
          200,
        );
      }
      if (path.endsWith('vehicles.json')) {
        return http.Response.bytes(
          utf8.encode(jsonEncode(MockData.vehicles.map((v) => v.toJson()).toList())),
          200,
        );
      }
      if (path.endsWith('topup_point.json')) {
        return http.Response.bytes(
          utf8.encode(jsonEncode(MockData.educationTopUpPoint.toJson())),
          200,
        );
      }
      return http.Response.bytes(
        utf8.encode(jsonEncode(MockData.announcements.map((a) => a.toJson()).toList())),
        200,
      );
    });
    final weatherClient = MockClient((_) async => http.Response('err', 500));
    final transit = TransitProvider(
      apiService: KampusApiService(client: apiClient),
      weatherService: WeatherService(client: weatherClient),
    );
    await transit.loadAll();

    await tester.pumpWidget(KampusRingApp(transitProvider: transit));
    await tester.pumpAndSettle();

    expect(find.text('Tekrar Dene'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Tekrar Dene'));
    await tester.pumpAndSettle();

    expect(find.text('Tümü (16)'), findsOneWidget);
  });

  test('MockData holds 16 real NOHU stops and 1 Education top-up point', () {
    expect(MockData.stops.length, 16);
    expect(
      MockData.stops.where((s) => s.hasTopUpPoint).map((s) => s.code).toList(),
      ['C-05'],
    );
    expect(MockData.busesSortedForStop('c08').length, 4);
  });
}
