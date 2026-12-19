// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-harita-analiz
import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/mock_data.dart';
import '../widgets/bus_eta_card.dart';
import '../widgets/campus_map_widget.dart';
import 'settings_screen.dart';
import 'stop_detail_screen.dart';

/// 1. Ana Ekran — NÖHÜ Kampüs Haritası & Canlı Ring Takibi (Faz 0 iskeleti).
class HomeMapScreen extends StatelessWidget {
  final AppState appState;

  const HomeMapScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final selectedStop = MockData.stopById(appState.focusedStopId);
    final sortedBuses = MockData.busesSortedForStop(selectedStop.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kampüs Ring'),
        actions: [
          IconButton(
            tooltip: 'Ayarlar & Duyurular',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(appState: appState),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          SizedBox(
            height: 260,
            child: CampusMapWidget(
              stops: MockData.stops,
              vehicles: MockData.vehicles,
              selectedStopId: selectedStop.id,
              showGpsUser: appState.gpsPermissionGranted,
              onStopSelected: (stop) => appState.setFocusedStop(stop.id),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Seçili Durak: ${selectedStop.name}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  BusEtaCard(
                    vehicle: sortedBuses.first,
                    stopId: selectedStop.id,
                    highlighted: true,
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => StopDetailScreen(
                              stop: selectedStop,
                              appState: appState,
                            ),
                          ),
                        );
                      },
                      child: const Text('Durak Detayı & Tüm Tahminler'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
