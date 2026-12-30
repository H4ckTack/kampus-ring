import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/app_state.dart';
import 'providers/transit_provider.dart';
import 'screens/favorites_screen.dart';
import 'screens/gate_analysis_screen.dart';
import 'screens/home_map_screen.dart';
import 'screens/stops_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(KampusRingApp());
}

class KampusRingApp extends StatefulWidget {
  final AppState? appState;
  final TransitProvider? transitProvider;

  const KampusRingApp({
    super.key,
    this.appState,
    this.transitProvider,
  });

  @override
  State<KampusRingApp> createState() => _KampusRingAppState();
}

class _KampusRingAppState extends State<KampusRingApp> {
  late final AppState _appState;
  late final bool _ownsAppState;
  late final TransitProvider _transitProvider;
  late final bool _ownsTransitProvider;
  double _lastSyncedSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _ownsAppState = widget.appState == null;
    _appState = widget.appState ?? AppState();

    _ownsTransitProvider = widget.transitProvider == null;
    _transitProvider = widget.transitProvider ?? TransitProvider();

    _lastSyncedSpeed = _appState.simulationSpeed;
    _transitProvider.setSimulationSpeed(_lastSyncedSpeed);
    _appState.addListener(_onAppStateChanged);

    // Gerçek uygulamada açılışta API verilerini çek ve canlı simülasyonu başlat.
    // Testlerde dışarıdan enjekte edilen TransitProvider kontrol edilir.
    if (_ownsTransitProvider) {
      _transitProvider.loadAll();
      _transitProvider.startSimulation();
    }
  }

  void _onAppStateChanged() {
    if (_appState.simulationSpeed != _lastSyncedSpeed) {
      _lastSyncedSpeed = _appState.simulationSpeed;
      _transitProvider.setSimulationSpeed(_lastSyncedSpeed);
    }
  }

  @override
  void dispose() {
    _appState.removeListener(_onAppStateChanged);
    if (_ownsTransitProvider) {
      _transitProvider.dispose();
    }
    if (_ownsAppState) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AppState>.value(value: _appState),
        ChangeNotifierProvider<TransitProvider>.value(value: _transitProvider),
      ],
      child: Consumer<AppState>(
        builder: (context, appState, _) {
          return MaterialApp(
            title: 'Kampüs Ring — NÖHÜ',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: appState.themeMode,
            home: MainShell(appState: appState),
          );
        },
      ),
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
