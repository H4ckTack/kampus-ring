import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kampus_ring/data/app_state.dart';
import 'package:kampus_ring/data/mock_data.dart';
import 'package:kampus_ring/providers/campus_search_provider.dart';
import 'package:kampus_ring/providers/transit_provider.dart';
import 'package:kampus_ring/screens/favorites_screen.dart';
import 'package:kampus_ring/screens/settings_screen.dart';
import 'package:kampus_ring/screens/stop_detail_screen.dart';
import 'package:kampus_ring/screens/stops_screen.dart';
import 'package:kampus_ring/services/api_exception.dart';
import 'package:kampus_ring/services/campus_search_service.dart';
import 'package:kampus_ring/services/kampus_api_service.dart';
import 'package:kampus_ring/services/weather_service.dart';
import 'package:provider/provider.dart';

const _library = {
  'place_id': 209792731,
  'name': 'Kütüphane',
  'display_name': 'Kütüphane, Niğde Merkez, Niğde',
  'class': 'amenity',
  'type': 'library',
  'lat': '37.9379904',
  'lon': '34.6195472',
};

http.Response _json(Object? body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

CampusSearchService _service(MockClientHandler handler) =>
    CampusSearchService(client: MockClient(handler));

/// Testlerde debounce'u kısaltılmış sağlayıcı.
CampusSearchProvider _provider(MockClientHandler handler) =>
    CampusSearchProvider(
      service: _service(handler),
      debounce: const Duration(milliseconds: 10),
    );

Future<void> _settle() => Future.delayed(const Duration(milliseconds: 60));

TransitProvider _transit({
  bool Function()? fail,
  bool emptyAnnouncements = false,
}) {
  final api = MockClient((request) async {
    if (fail?.call() ?? false) return http.Response('err', 503);
    final path = request.url.path;
    if (path.endsWith('stops.json')) {
      return _json(MockData.stops.map((s) => s.toJson()).toList());
    }
    if (path.endsWith('vehicles.json')) {
      // MockData'dan ayırt edilebilsin diye tüm ETA'lar 77 dk, doluluk %33.
      return _json(
        MockData.vehicles
            .map(
              (v) => {
                ...v.toJson(),
                'occupancyPercent': 33,
                'etaByStopId': v.etaByStopId.map((k, _) => MapEntry(k, 77)),
              },
            )
            .toList(),
      );
    }
    if (path.endsWith('topup_point.json')) {
      return _json(MockData.educationTopUpPoint.toJson());
    }
    return _json(
      emptyAnnouncements
          ? const []
          : [
              {'id': 'x1', 'title': 'API Duyurusu', 'body': 'API gövdesi'},
            ],
    );
  });
  return TransitProvider(
    apiService: KampusApiService(client: api),
    weatherService: WeatherService(
      client: MockClient((_) async => http.Response('err', 500)),
    ),
  );
}

Widget _app(TransitProvider transit, Widget home, {AppState? appState}) =>
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: appState ?? AppState()),
        ChangeNotifierProvider<TransitProvider>.value(value: transit),
      ],
      child: MaterialApp(home: home),
    );

void main() {
  group('CampusSearchService', () {
    test('HTTP 200 listesini CampusPoi olarak döndürür', () async {
      late http.Request sent;
      final results = await _service((request) async {
        sent = request;
        return _json([_library]);
      }).search('  kütüphane ');

      expect(results.single.shortName, 'Kütüphane');
      expect(results.single.lat, closeTo(37.93799, 0.0001));
      expect(sent.url.host, 'nominatim.openstreetmap.org');
      expect(sent.url.path, '/search');
      expect(sent.url.queryParameters, {
        'q': 'kütüphane',
        'format': 'json',
        'limit': '8',
        'viewbox': '34.610,37.948,34.630,37.930',
        'bounded': '1',
        'accept-language': 'tr',
      });
      expect(
        sent.headers['User-Agent'],
        'KampusRingNOHU/2.0 (student-project)',
      );
    });

    test('boş liste ve koordinatsız kayıtlar için boş liste döner', () async {
      expect(await _service((_) async => _json([])).search('yok'), isEmpty);
      final noCoords = _service(
        (_) async => _json([
          {'place_id': 1, 'name': 'Bozuk'},
        ]),
      );
      expect(await noCoords.search('bozuk'), isEmpty);
    });

    for (final code in [429, 500]) {
      test('HTTP $code ApiException fırlatır', () {
        expect(
          _service((_) async => http.Response('err', code)).search('kantin'),
          throwsA(
            isA<ApiException>().having((e) => e.statusCode, 'statusCode', code),
          ),
        );
      });
    }

    test('bozuk JSON ve liste olmayan yanıt ApiException fırlatır', () async {
      for (final body in ['{bozuk', '{"error":"x"}']) {
        await expectLater(
          _service((_) async => http.Response(body, 200)).search('kantin'),
          throwsA(isA<ApiException>()),
        );
      }
    });

    test('ağ hatası isNetworkError ile bildirilir', () {
      expect(
        _service((_) async => throw http.ClientException('x')).search('kantin'),
        throwsA(
          isA<ApiException>().having((e) => e.isNetworkError, 'ağ', isTrue),
        ),
      );
    });

    test('boş veya 1 karakterli sorguda istek atılmaz', () async {
      var calls = 0;
      final service = _service((_) async {
        calls++;
        return _json([]);
      });
      for (final query in ['', '   ', 'k', ' k ']) {
        expect(await service.search(query), isEmpty);
      }
      expect(calls, 0);
    });
  });

  group('CampusSearchProvider', () {
    test('loading -> success', () async {
      final provider = _provider((_) async => _json([_library]));
      addTearDown(provider.dispose);
      expect(provider.status, SearchStatus.idle);

      provider.search('kütüphane');
      expect(provider.status, SearchStatus.loading);
      await _settle();
      expect(provider.status, SearchStatus.success);
      expect(provider.results, hasLength(1));
      expect(provider.lastQuery, 'kütüphane');
    });

    test('sonuç yoksa empty', () async {
      final provider = _provider((_) async => _json([]));
      addTearDown(provider.dispose);
      provider.search('yok');
      await _settle();
      expect(provider.status, SearchStatus.empty);
    });

    test('error sonrası retry başarılı olur', () async {
      var fail = true;
      final provider = _provider(
        (_) async => fail ? http.Response('err', 500) : _json([_library]),
      );
      addTearDown(provider.dispose);
      provider.search('kütüphane');
      await _settle();
      expect(provider.status, SearchStatus.error);
      expect(provider.errorMessage, contains('500'));

      fail = false;
      final retry = provider.retry();
      expect(provider.status, SearchStatus.loading);
      await retry;
      expect(provider.status, SearchStatus.success);
      expect(provider.errorMessage, isNull);
    });

    test('debounce ardışık yazımda yalnızca son sorguyu gönderir', () async {
      final queries = <String?>[];
      final provider = _provider((request) async {
        queries.add(request.url.queryParameters['q']);
        return _json([_library]);
      });
      addTearDown(provider.dispose);
      for (final q in ['kü', 'küt', 'kütüp']) {
        provider.search(q);
      }
      await _settle();
      expect(queries, ['kütüp']);
    });

    test('clear bekleyen aramayı iptal eder', () async {
      var calls = 0;
      final provider = _provider((_) async {
        calls++;
        return _json([_library]);
      });
      addTearDown(provider.dispose);
      provider.search('kütüphane');
      provider.clear();
      await _settle();
      expect(calls, 0);
      expect(provider.status, SearchStatus.idle);
      expect(provider.results, isEmpty);
      expect(provider.lastQuery, isEmpty);
    });

    test('geç gelen eski yanıt yeni sonucu ezmez', () async {
      final slow = Completer<http.Response>();
      final provider = _provider(
        (request) => request.url.queryParameters['q'] == 'eski'
            ? slow.future
            : Future.value(_json([_library])),
      );
      addTearDown(provider.dispose);
      provider.search('eski');
      await _settle();
      provider.search('yeni');
      await _settle();
      slow.complete(_json([]));
      await _settle();
      expect(provider.status, SearchStatus.success);
      expect(provider.lastQuery, 'yeni');
    });

    test('dispose bekleyen isteği iptal eder', () async {
      var calls = 0;
      final provider = _provider((_) async {
        calls++;
        return _json([]);
      });
      provider.search('kütüphane');
      provider.dispose();
      await _settle();
      expect(calls, 0);
    });
  });

  group('Canlı veri ekranları', () {
    testWidgets('Duraklar: hata, tekrar dene, filtre ve Türkçe arama', (
      tester,
    ) async {
      var fail = true;
      final transit = _transit(fail: () => fail);
      await tester.pumpWidget(_app(transit, StopsScreen(appState: AppState())));
      expect(find.text('Duraklar yükleniyor...'), findsOneWidget);

      await transit.loadAll();
      await tester.pumpAndSettle();
      fail = false;
      await tester.tap(find.text('Tekrar Dene'));
      await tester.pumpAndSettle();
      expect(find.text('16 durak listeleniyor'), findsOneWidget);
      expect(find.text('77'), findsWidgets);

      await tester.tap(find.byKey(const Key('stop_filter_dolum')));
      await tester.pumpAndSettle();
      expect(find.text('1 durak listeleniyor'), findsOneWidget);
      await tester.tap(find.byKey(const Key('stop_filter_all')));
      await tester.enterText(
        find.byKey(const Key('stops_search_field')),
        'KULCEK',
      );
      await tester.pumpAndSettle();
      expect(find.text('Külçek Durağı'), findsOneWidget);
    });

    testWidgets('Yer araması en yakın durağın detayına götürür', (
      tester,
    ) async {
      final transit = _transit();
      await transit.loadAll();
      final appState = AppState();
      var calls = 0;
      await tester.pumpWidget(
        _app(
          transit,
          StopsScreen(
            appState: appState,
            searchService: _service((_) async {
              calls++;
              return calls == 1 ? http.Response('', 500) : _json([_library]);
            }),
          ),
          appState: appState,
        ),
      );
      await tester.enterText(
        find.byKey(const Key('stops_search_field')),
        'kütüphane',
      );
      await tester.pump(const Duration(seconds: 1));
      expect(calls, 0, reason: 'Duraklar sekmesinde Nominatim çağrılmamalı');

      await tester.tap(find.text('Bina/Yer Ara'));
      await tester.pump();
      expect(find.text('Kampüste aranıyor...'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Tekrar Dene'));
      await tester.tap(find.text('Tekrar Dene'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('poi_209792731')));
      await tester.pumpAndSettle();

      final nearest = transit.nearestStopToUser(
        userLat: 37.9379904,
        userLng: 34.6195472,
      );
      expect(find.text(nearest.name), findsOneWidget);
      expect(find.textContaining('dk yürüme'), findsOneWidget);
      await tester.tap(find.byKey(const Key('poi_open_stop_button')));
      await tester.pumpAndSettle();
      final detail = tester.widget<StopDetailScreen>(
        find.byType(StopDetailScreen),
      );
      expect(detail.stop.id, nearest.id);
    });

    testWidgets('Favoriler: API hatasında notlar kalır, CRUD çalışır', (
      tester,
    ) async {
      var fail = true;
      final transit = _transit(fail: () => fail);
      await transit.loadAll();
      final appState = AppState();
      await tester.pumpWidget(
        _app(transit, FavoritesScreen(appState: appState)),
      );
      expect(find.text('Yenile'), findsOneWidget);
      expect(find.text('Zamanlama Notları'), findsOneWidget);
      expect(find.text('dk'), findsNothing);

      fail = false;
      await tester.tap(find.text('Yenile'));
      await tester.pumpAndSettle();
      expect(find.text('Yenile'), findsNothing);
      expect(find.text('77'), findsNWidgets(3));
      expect(find.text('%33'), findsNWidgets(3));

      await tester.tap(find.byKey(const Key('add_note_fab')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('note_save_button')));
      await tester.pumpAndSettle();
      expect(find.text('Lütfen hedef saati girin.'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('note_time_field')), '07:45');
      await tester.enterText(
        find.byKey(const Key('note_text_field')),
        'Test notu',
      );
      await tester.tap(find.byKey(const Key('note_save_button')));
      await tester.pumpAndSettle();
      final added = appState.notes.first;
      expect(added.note, 'Test notu');

      final card = find.byKey(ValueKey('note_${added.id}'));
      await tester.scrollUntilVisible(card, 200);
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Test notu'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('note_text_field')),
        'Yeni metin',
      );
      await tester.tap(find.byKey(const Key('note_save_button')));
      await tester.pumpAndSettle();
      expect(appState.notes.first.note, 'Yeni metin');

      await tester.tap(
        find.descendant(of: card, matching: find.byIcon(Icons.more_vert)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sil'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Sil'));
      await tester.pumpAndSettle();
      expect(appState.notes.any((n) => n.id == added.id), isFalse);
    });

    testWidgets('Ayarlar: API duyuruları, boş durum ve anahtarlar', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 3000);
      addTearDown(tester.view.resetPhysicalSize);
      final appState = AppState();
      final transit = _transit();
      await transit.loadAll();
      await tester.pumpWidget(
        _app(transit, SettingsScreen(appState: appState)),
      );
      expect(find.text('API Duyurusu'), findsOneWidget);
      expect(find.text(MockData.announcements.first.title), findsNothing);

      await tester.tap(find.byKey(const Key('dark_mode_switch')));
      await tester.tap(find.text('2x'));
      await tester.tap(find.byKey(const Key('gps_switch')));
      await tester.pumpAndSettle();
      expect(appState.isDarkMode, isTrue);
      expect(appState.simulationSpeed, 2.0);
      expect(appState.gpsPermissionGranted, isTrue);
      await tester.tap(find.byKey(const Key('default_stop_tile')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Külçek Durağı'));
      await tester.pumpAndSettle();
      expect(appState.defaultStopId, 'g03');

      final empty = _transit(emptyAnnouncements: true);
      await empty.loadAll();
      await tester.pumpWidget(_app(empty, SettingsScreen(appState: appState)));
      await tester.pumpAndSettle();
      expect(find.text('Güncel duyuru yok'), findsOneWidget);

      final failing = _transit(fail: () => true);
      await failing.loadAll();
      await tester.pumpWidget(
        _app(failing, SettingsScreen(appState: appState)),
      );
      await tester.pumpAndSettle();
      expect(find.text('Yenile'), findsOneWidget);
      expect(find.text('Güncel duyuru yok'), findsNothing);
    });
  });
}
