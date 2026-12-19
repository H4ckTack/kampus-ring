import 'package:flutter/material.dart';

import 'data/app_state.dart';
import 'screens/favorites_screen.dart';
import 'screens/gate_analysis_screen.dart';
import 'screens/home_map_screen.dart';
import 'screens/stops_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(KampusRingApp());
}

class KampusRingApp extends StatelessWidget {
  final AppState appState;

  KampusRingApp({super.key, AppState? appState})
      : appState = appState ?? AppState();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'Kampüs Ring — NÖHÜ',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: appState.themeMode,
          home: MainShell(appState: appState),
        );
      },
    );
  }
}

class MainShell extends StatelessWidget {
  final AppState appState;

  const MainShell({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeMapScreen(appState: appState),
      StopsScreen(appState: appState),
      GateAnalysisScreen(appState: appState),
      FavoritesScreen(appState: appState),
    ];

    return Scaffold(
      body: IndexedStack(
        index: appState.selectedTabIndex,
        children: pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: appState.selectedTabIndex,
        onDestinationSelected: appState.setSelectedTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Harita',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_bus_outlined),
            selectedIcon: Icon(Icons.directions_bus),
            label: 'Duraklar',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Analiz',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoriler',
          ),
        ],
      ),
    );
  }
}
