// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-duraklar-favoriler
import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/mock_data.dart';

/// 6. Ayarlar & Ulaşım Duyuruları Ekranı (Faz 0 iskeleti).
class SettingsScreen extends StatelessWidget {
  final AppState appState;

  const SettingsScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar & Duyurular')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: SwitchListTile(
              title: const Text('Koyu Tema Modu'),
              subtitle: const Text('Gece kullanımı için karanlık arayüz'),
              value: appState.isDarkMode,
              onChanged: appState.toggleDarkMode,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'NÖHÜ Kampüs Ulaşım Duyuruları',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          ...MockData.announcements.map(
            (a) => Card(
              child: ListTile(
                title: Text(a.title),
                subtitle: Text('${a.dateLabel} • ${a.body}'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
