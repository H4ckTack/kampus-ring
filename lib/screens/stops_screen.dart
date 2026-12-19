// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-duraklar-favoriler
import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/mock_data.dart';
import '../models/bus_stop.dart';
import '../theme/app_theme.dart';
import '../widgets/dolum_info_card.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/stop_list_card.dart';
import 'stop_detail_screen.dart';

/// Duraklar ekranındaki yön filtreleri.
enum StopFilter { all, entry, exit, dolum }

extension StopFilterExt on StopFilter {
  String get label {
    switch (this) {
      case StopFilter.all:
        return 'Tümü';
      case StopFilter.entry:
        return 'Giriş';
      case StopFilter.exit:
        return 'Çıkış';
      case StopFilter.dolum:
        return 'Dolum';
    }
  }

  IconData get icon {
    switch (this) {
      case StopFilter.all:
        return Icons.apps;
      case StopFilter.entry:
        return Icons.login;
      case StopFilter.exit:
        return Icons.logout;
      case StopFilter.dolum:
        return Icons.credit_card;
    }
  }

  Color get color {
    switch (this) {
      case StopFilter.all:
        return AppColors.teal;
      case StopFilter.entry:
        return AppColors.entryGreen;
      case StopFilter.exit:
        return AppColors.exitMaroon;
      case StopFilter.dolum:
        return AppColors.dolumPurple;
    }
  }

  bool matches(BusStop stop) {
    switch (this) {
      case StopFilter.all:
        return true;
      case StopFilter.entry:
        return stop.direction == StopDirection.entry;
      case StopFilter.exit:
        return stop.direction == StopDirection.exit;
      case StopFilter.dolum:
        return stop.hasTopUpPoint;
    }
  }
}

/// Türkçe karakterlere duyarsız arama için metni sadeleştirir
/// (ör. "Külçek" → "kulcek", "İŞ" → "is").
String normalizeForSearch(String input) {
  const map = {
    'ç': 'c',
    'ğ': 'g',
    'ı': 'i',
    'ö': 'o',
    'ş': 's',
    'ü': 'u',
  };
  final lowered =
      input.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase().trim();
  final buffer = StringBuffer();
  for (final ch in lowered.split('')) {
    buffer.write(map[ch] ?? ch);
  }
  return buffer.toString();
}

/// 2. Duraklar & Arama / Yön Filtreleme Ekranı.
class StopsScreen extends StatefulWidget {
  final AppState appState;

  const StopsScreen({super.key, required this.appState});

  @override
  State<StopsScreen> createState() => _StopsScreenState();
}

class _StopsScreenState extends State<StopsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  StopFilter _filter = StopFilter.all;
  String _query = '';

  AppState get appState => widget.appState;

  @override
  void initState() {
    super.initState();
    _searchFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<BusStop> get _filteredStops {
    final q = normalizeForSearch(_query);
    final list = MockData.stops.where((stop) {
      if (!_filter.matches(stop)) return false;
      if (q.isEmpty) return true;
      return normalizeForSearch(stop.name).contains(q) ||
          normalizeForSearch(stop.code).contains(q) ||
          normalizeForSearch(stop.subtitle).contains(q);
    }).toList();
    list.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return list;
  }

  int _countFor(StopFilter filter) =>
      MockData.stops.where(filter.matches).length;

  void _setQuery(String value) {
    setState(() => _query = value);
  }

  void _applyRecent(String value) {
    _searchController.text = value;
    _searchController.selection =
        TextSelection.collapsed(offset: value.length);
    _setQuery(value);
    appState.addRecentSearch(value);
    _searchFocus.unfocus();
  }

  void _clearSearch() {
    _searchController.clear();
    _setQuery('');
  }

  void _openStop(BusStop stop) {
    if (_query.trim().isNotEmpty) {
      appState.addRecentSearch(_query);
    }
    _searchFocus.unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ListenableBuilder(
          listenable: appState,
          builder: (_, _) => StopDetailScreen(stop: stop, appState: appState),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final stops = _filteredStops;
        final showRecents = _searchFocus.hasFocus &&
            _query.isEmpty &&
            appState.recentSearches.isNotEmpty;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Duraklar & Arama'),
          ),
          body: Column(
            children: [
              _buildSearchHeader(context),
              if (showRecents) _buildRecentSearches(context),
              Expanded(child: _buildList(context, stops)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchHeader(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: theme.scaffoldBackgroundColor,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              key: const Key('stops_search_field'),
              controller: _searchController,
              focusNode: _searchFocus,
              textInputAction: TextInputAction.search,
              onChanged: _setQuery,
              onSubmitted: (value) {
                appState.addRecentSearch(value);
                _searchFocus.unfocus();
              },
              decoration: InputDecoration(
                hintText: 'Durak adı veya kodu ara (ör. Külçek, C-05)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Aramayı temizle',
                        icon: const Icon(Icons.close),
                        onPressed: _clearSearch,
                      ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: StopFilter.values.map((filter) {
                  final selected = _filter == filter;
                  final color = filter.color;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      key: Key('stop_filter_${filter.name}'),
                      selected: selected,
                      showCheckmark: false,
                      avatar: Icon(
                        filter.icon,
                        size: 18,
                        color: selected
                            ? Colors.white
                            : (isDark ? Colors.white70 : color),
                      ),
                      label: Text('${filter.label} (${_countFor(filter)})'),
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: selected ? Colors.white : null,
                      ),
                      selectedColor: color,
                      side: BorderSide(
                        color: selected
                            ? color
                            : color.withValues(alpha: isDark ? 0.6 : 0.35),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSearches(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.brightness == Brightness.dark
        ? Colors.white70
        : AppColors.mutedText;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.history, size: 16, color: muted),
              const SizedBox(width: 6),
              Text(
                'Son Aramalar',
                style: theme.textTheme.labelLarge?.copyWith(color: muted),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: appState.recentSearches
                .map(
                  (term) => ActionChip(
                    avatar: const Icon(Icons.north_west, size: 14),
                    label: Text(term),
                    onPressed: () => _applyRecent(term),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, List<BusStop> stops) {
    if (stops.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.search_off,
        title: 'Sonuç bulunamadı',
        message: _query.isEmpty
            ? '"${_filter.label}" filtresine uyan durak yok.'
            : '"$_query" için ${_filter == StopFilter.all ? '' : '${_filter.label} filtresinde '}eşleşen durak bulunamadı.',
        actionLabel: 'Filtreleri temizle',
        actionIcon: Icons.filter_alt_off,
        onAction: () {
          _clearSearch();
          setState(() => _filter = StopFilter.all);
        },
      );
    }

    final theme = Theme.of(context);
    final muted = theme.brightness == Brightness.dark
        ? Colors.white70
        : AppColors.mutedText;

    return ListView(
      padding: const EdgeInsets.only(top: 4, bottom: 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (_filter == StopFilter.dolum)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: DolumInfoCard(
              point: MockData.educationTopUpPoint,
              onShowOnMap: () => appState
                  .focusStopOnMap(MockData.educationTopUpPoint.stopId),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
          child: Text(
            '${stops.length} durak listeleniyor',
            style: theme.textTheme.labelMedium?.copyWith(color: muted),
          ),
        ),
        ...stops.map(
          (stop) => StopListCard(
            key: ValueKey('stop_card_${stop.id}'),
            stop: stop,
            isFavorite: appState.isFavorite(stop.id),
            onFavoriteToggle: () => appState.toggleFavorite(stop.id),
            isDefault: appState.defaultStopId == stop.id,
            onTap: () => _openStop(stop),
          ),
        ),
      ],
    );
  }
}
