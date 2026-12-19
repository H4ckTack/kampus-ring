// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-duraklar-favoriler
import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/mock_data.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/stop_list_card.dart';
import 'stop_detail_screen.dart';

/// 4. Favorilerim & Zamanlama Notları Ekranı (Faz 0 iskeleti).
class FavoritesScreen extends StatelessWidget {
  final AppState appState;

  const FavoritesScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final favStops = MockData.stops
        .where((stop) => appState.isFavorite(stop.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorilerim & Notlar')),
      body: favStops.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.favorite_border,
              title: 'Henüz favori durak yok',
              message: 'Durak detayından favori ekleyebilirsiniz.',
            )
          : ListView.builder(
              itemCount: favStops.length,
              itemBuilder: (context, index) {
                final stop = favStops[index];
                return StopListCard(
                  stop: stop,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => StopDetailScreen(
                          stop: stop,
                          appState: appState,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
