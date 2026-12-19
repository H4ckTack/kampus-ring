// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-duraklar-favoriler
import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/mock_data.dart';
import '../widgets/stop_list_card.dart';
import 'stop_detail_screen.dart';

/// 2. Duraklar & Arama / Yön Filtreleme Ekranı (Faz 0 iskeleti).
class StopsScreen extends StatelessWidget {
  final AppState appState;

  const StopsScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Duraklar & Arama')),
      body: ListView.builder(
        itemCount: MockData.stops.length,
        itemBuilder: (context, index) {
          final stop = MockData.stops[index];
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
