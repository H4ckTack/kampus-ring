// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-asama2-arama-provider
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/campus_poi.dart';
import '../services/api_exception.dart';
import '../services/campus_search_service.dart';

/// Kampüs içi canlı yer aramasının durumları.
enum SearchStatus { idle, loading, success, empty, error }

/// Nominatim aramasını debounce ile yöneten `ChangeNotifier`.
class CampusSearchProvider extends ChangeNotifier {
  static const Duration defaultDebounce = Duration(milliseconds: 450);

  final CampusSearchService _service;
  final bool _ownsService;
  final Duration _debounce;

  Timer? _debounceTimer;
  SearchStatus _status = SearchStatus.idle;
  List<CampusPoi> _results = const [];
  String? _errorMessage;
  String _lastQuery = '';
  bool _disposed = false;

  /// Her yeni arama/temizlemede artar; geç gelen eski yanıtlar böylece yok sayılır.
  int _generation = 0;

  CampusSearchProvider({
    CampusSearchService? service,
    this._debounce = defaultDebounce,
  }) : _service = service ?? CampusSearchService(),
       _ownsService = service == null;

  SearchStatus get status => _status;
  List<CampusPoi> get results => List.unmodifiable(_results);
  String? get errorMessage => _errorMessage;
  String get lastQuery => _lastQuery;

  /// Sorguyu debounce süresi sonunda çalıştırır; çok kısa sorguda [clear] gibi davranır.
  void search(String query) {
    final trimmed = query.trim();
    if (trimmed.length < CampusSearchService.minQueryLength) {
      clear();
      return;
    }
    // Aynı sorgu zaten bekliyor ya da sonuçlandıysa yeni istek atma.
    if (trimmed == _lastQuery &&
        _status != SearchStatus.idle &&
        _status != SearchStatus.error) {
      return;
    }
    final generation = _begin(trimmed);
    _debounceTimer = Timer(_debounce, () => _run(trimmed, generation));
  }

  /// Son sorguyu beklemeden yeniden dener.
  Future<void> retry() async {
    if (_lastQuery.isEmpty) return;
    await _run(_lastQuery, _begin(_lastQuery));
  }

  /// Bekleyen aramayı iptal eder ve başlangıç durumuna döner.
  void clear() {
    _debounceTimer?.cancel();
    _generation++;
    _lastQuery = '';
    _setState(SearchStatus.idle);
  }

  int _begin(String query) {
    _debounceTimer?.cancel();
    _lastQuery = query;
    _setState(SearchStatus.loading);
    return ++_generation;
  }

  Future<void> _run(String query, int generation) async {
    try {
      final found = await _service.search(query);
      if (generation != _generation) return;
      _setState(
        found.isEmpty ? SearchStatus.empty : SearchStatus.success,
        results: found,
      );
    } on ApiException catch (e) {
      if (generation != _generation) return;
      _setState(SearchStatus.error, errorMessage: e.message);
    } catch (_) {
      if (generation != _generation) return;
      _setState(
        SearchStatus.error,
        errorMessage: 'Arama sırasında beklenmeyen bir hata oluştu.',
      );
    }
  }

  void _setState(
    SearchStatus status, {
    List<CampusPoi> results = const [],
    String? errorMessage,
  }) {
    if (_disposed) return;
    _status = status;
    _results = results;
    _errorMessage = errorMessage;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounceTimer?.cancel();
    if (_ownsService) _service.dispose();
    super.dispose();
  }
}
