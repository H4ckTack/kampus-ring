import 'package:flutter/material.dart';

import '../models/favorite_note.dart';
import 'mock_data.dart';

/// Uygulama geneli ortak durum (Faz 0 sözleşmesi).
/// Aşama 2–3'te Provider + SQLite + SharedPreferences + GPS servisleriyle beslenecektir.
class AppState extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;
  double _simulationSpeed = 1.0;
  String _defaultStopId = 'c08';
  bool _gpsPermissionGranted = false;
  int _selectedTabIndex = 0;
  String _focusedStopId = 'c08';
  final Set<String> _favoriteStopIds = Set<String>.from(MockData.initialFavoriteStopIds);
  final List<FavoriteNote> _notes = List<FavoriteNote>.from(MockData.initialNotes);
  final List<String> _recentSearches = ['Eğitim', 'Külçek', 'Mühendislik'];

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  double get simulationSpeed => _simulationSpeed;
  String get defaultStopId => _defaultStopId;
  bool get gpsPermissionGranted => _gpsPermissionGranted;
  int get selectedTabIndex => _selectedTabIndex;
  String get focusedStopId => _focusedStopId;
  Set<String> get favoriteStopIds => Set.unmodifiable(_favoriteStopIds);
  List<FavoriteNote> get notes => List.unmodifiable(_notes);
  List<String> get recentSearches => List.unmodifiable(_recentSearches);

  void toggleDarkMode(bool enabled) {
    _themeMode = enabled ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  void setSimulationSpeed(double speed) {
    _simulationSpeed = speed;
    notifyListeners();
  }

  void setDefaultStop(String stopId) {
    _defaultStopId = stopId;
    _focusedStopId = stopId;
    notifyListeners();
  }

  void setGpsPermission(bool granted) {
    _gpsPermissionGranted = granted;
    if (granted) {
      _focusedStopId = MockData.nearestStopToUser().id;
    }
    notifyListeners();
  }

  void setSelectedTab(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void setFocusedStop(String stopId) {
    _focusedStopId = stopId;
    notifyListeners();
  }

  /// Herhangi bir ekrandan "Haritada Göster" tıklandığında Harita sekmesine geçip durağı odaklar.
  void focusStopOnMap(String stopId) {
    _focusedStopId = stopId;
    _selectedTabIndex = 0;
    notifyListeners();
  }

  bool isFavorite(String stopId) => _favoriteStopIds.contains(stopId);

  void toggleFavorite(String stopId) {
    if (_favoriteStopIds.contains(stopId)) {
      _favoriteStopIds.remove(stopId);
    } else {
      _favoriteStopIds.add(stopId);
    }
    notifyListeners();
  }

  void addNote({
    required String stopId,
    required String targetTime,
    required String note,
  }) {
    _notes.insert(
      0,
      FavoriteNote(
        id: 'n_${DateTime.now().microsecondsSinceEpoch}',
        stopId: stopId,
        targetTime: targetTime,
        note: note,
        createdAt: DateTime.now(),
      ),
    );
    _favoriteStopIds.add(stopId);
    notifyListeners();
  }

  void updateNote({
    required String id,
    required String stopId,
    required String targetTime,
    required String note,
  }) {
    final idx = _notes.indexWhere((item) => item.id == id);
    if (idx == -1) return;
    _notes[idx] = _notes[idx].copyWith(
      stopId: stopId,
      targetTime: targetTime,
      note: note,
    );
    notifyListeners();
  }

  void deleteNote(String id) {
    _notes.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void addRecentSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.length < 2) return;
    _recentSearches.remove(trimmed);
    _recentSearches.insert(0, trimmed);
    if (_recentSearches.length > 6) {
      _recentSearches.removeLast();
    }
    notifyListeners();
  }
}
