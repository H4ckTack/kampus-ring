// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-harita-analiz
import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/mock_data.dart';
import '../models/bus_stop.dart';
import '../widgets/dolum_info_card.dart';

/// 3. Giriş / Çıkış Analizi & Eğitim Kart Dolum Ekranı (Faz 0 iskeleti).
class GateAnalysisScreen extends StatelessWidget {
  final AppState appState;

  const GateAnalysisScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final entryBuses = MockData.busesByDirection(StopDirection.entry);
    final exitBuses = MockData.busesByDirection(StopDirection.exit);

    return Scaffold(
      appBar: AppBar(title: const Text('Giriş / Çıkış Analizi')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: ListTile(
              title: const Text('Kampüse Giren (Yeşil Hat)'),
              subtitle: Text(
                '${entryBuses.length} aktif araç • Ort. doluluk %${MockData.averageOccupancy(entryBuses)}',
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('Kampüsten Çıkan (Bordo Hat)'),
              subtitle: Text(
                '${exitBuses.length} aktif araç • Ort. doluluk %${MockData.averageOccupancy(exitBuses)}',
              ),
            ),
          ),
          const SizedBox(height: 12),
          DolumInfoCard(
            point: MockData.educationTopUpPoint,
            onShowOnMap: () =>
                appState.focusStopOnMap(MockData.educationTopUpPoint.stopId),
          ),
        ],
      ),
    );
  }
}
