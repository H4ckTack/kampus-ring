import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_ring/data/mock_data.dart';
import 'package:kampus_ring/main.dart';

void main() {
  testWidgets('KampusRingApp renders 4 NavigationBar destinations', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(KampusRingApp());

    expect(find.text('Harita'), findsOneWidget);
    expect(find.text('Duraklar'), findsOneWidget);
    expect(find.text('Analiz'), findsOneWidget);
    expect(find.text('Favoriler'), findsOneWidget);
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
