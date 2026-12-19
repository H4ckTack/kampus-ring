// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-harita-analiz
import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/mock_data.dart';
import '../models/bus_stop.dart';
import '../widgets/bus_eta_card.dart';

/// 5. Durak Detay & Tüm Otobüs Tahminleri Ekranı (Faz 0 iskeleti).
class StopDetailScreen extends StatelessWidget {
  final BusStop stop;
  final AppState appState;

  const StopDetailScreen({
    super.key,
    required this.stop,
    required this.appState,
  });

  @override
  Widget build(BuildContext context) {
    final sortedBuses = MockData.busesSortedForStop(stop.id);
    final isFav = appState.isFavorite(stop.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(stop.name),
        actions: [
          IconButton(
            tooltip: isFav ? 'Favoriden çıkar' : 'Favoriye ekle',
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
            onPressed: () => appState.toggleFavorite(stop.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: ListTile(
              title: Text('${stop.code} • ${stop.direction.label}'),
              subtitle: Text(stop.subtitle),
            ),
          ),
          const SizedBox(height: 8),
          ...sortedBuses.asMap().entries.map(
                (entry) => BusEtaCard(
                  vehicle: entry.value,
                  stopId: stop.id,
                  highlighted: entry.key == 0,
                ),
              ),
        ],
      ),
    );
  }
}
