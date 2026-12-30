// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-duraklar-favoriler
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../models/bus_stop.dart';
import '../models/campus_poi.dart';
import '../providers/campus_search_provider.dart';
import '../providers/transit_provider.dart';
import '../services/campus_search_service.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state_widgets.dart';
import '../widgets/dolum_info_card.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/stop_list_card.dart';
import '../widgets/transit_status_banner.dart';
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
  const map = {'ç': 'c', 'ğ': 'g', 'ı': 'i', 'ö': 'o', 'ş': 's', 'ü': 'u'};
  final lowered = input
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .trim();
  final buffer = StringBuffer();
  for (final ch in lowered.split('')) {
    buffer.write(map[ch] ?? ch);
  }
  return buffer.toString();
}

/// 2. Duraklar & Arama / Yön Filtreleme Ekranı.
class StopsScreen extends StatelessWidget {
  final AppState appState;

  /// Testlerde sahte HTTP istemcili servis vermek için.
  final CampusSearchService? searchService;

  const StopsScreen({super.key, required this.appState, this.searchService});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CampusSearchProvider(service: searchService),
      child: _StopsView(appState: appState),
    );
  }
}

/// Arama kutusunun hangi kaynakta çalıştığı.
enum _SearchMode { stops, places }

class _StopsView extends StatefulWidget {
  final AppState appState;

  const _StopsView({required this.appState});

  @override
  State<_StopsView> createState() => _StopsViewState();
}

class _StopsViewState extends State<_StopsView> {
  _SearchMode _mode = _SearchMode.stops;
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

  List<BusStop> _filterStops(List<BusStop> stops) {
    final q = normalizeForSearch(_query);
    final list = stops.where((stop) {
      if (!_filter.matches(stop)) return false;
      if (q.isEmpty) return true;
      return normalizeForSearch(stop.name).contains(q) ||
          normalizeForSearch(stop.code).contains(q) ||
          normalizeForSearch(stop.subtitle).contains(q);
    }).toList();
    list.sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return list;
  }

  void _setQuery(String value) {
    setState(() => _query = value);
    // Nominatim'e yalnızca yer arama sekmesi açıkken istek gider.
    if (_mode == _SearchMode.places) {
      context.read<CampusSearchProvider>().search(value);
    }
  }

  void _setMode(_SearchMode mode) {
    setState(() => _mode = mode);
    if (mode == _SearchMode.places) {
      context.read<CampusSearchProvider>().search(_query);
    }
  }

  Future<void> _openPoi(CampusPoi poi) async {
    appState.addRecentSearch(_query);
    _searchFocus.unfocus();
    final stop = await showModalBottomSheet<BusStop>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _PoiNearestStopSheet(poi: poi),
    );
    if (stop != null && mounted) _pushDetail(stop);
  }

  void _applyRecent(String value) {
    _searchController.text = value;
    _searchController.selection = TextSelection.collapsed(offset: value.length);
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
    _pushDetail(stop);
  }

  void _pushDetail(BusStop stop) {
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
    final transit = context.watch<TransitProvider>();

    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final showRecents =
            _searchFocus.hasFocus &&
            _query.isEmpty &&
            appState.recentSearches.isNotEmpty;

        return Scaffold(
          appBar: AppBar(title: const Text('Duraklar & Arama')),
          body: Column(
            children: [
              _buildSearchHeader(context, transit),
              if (showRecents) _buildRecentSearches(context),
              Expanded(
                child: _mode == _SearchMode.stops
                    ? _buildStopsBody(context, transit)
                    : _buildPlacesBody(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchHeader(BuildContext context, TransitProvider transit) {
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
                hintText: _mode == _SearchMode.stops
                    ? 'Durak adı veya kodu ara (ör. Külçek, C-05)'
                    : 'Bina veya yer ara (ör. Kütüphane)',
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
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<_SearchMode>(
                key: const Key('search_mode_selector'),
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: _SearchMode.stops,
                    icon: Icon(Icons.directions_bus_outlined),
                    label: Text('Duraklar'),
                  ),
                  ButtonSegment(
                    value: _SearchMode.places,
                    icon: Icon(Icons.travel_explore),
                    label: Text('Bina/Yer Ara'),
                  ),
                ],
                selected: {_mode},
                onSelectionChanged: (values) => _setMode(values.first),
              ),
            ),
            const SizedBox(height: 8),
            if (_mode == _SearchMode.places)
              Text(
                'Kampüste Bina/Yer Ara (Canlı API)',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              )
            else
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
                        label: Text(
                          '${filter.label} (${transit.stops.where(filter.matches).length})',
                        ),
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

  /// Durak listesinin yükleniyor / hata / boş / dolu durumlarını yönetir.
  Widget _buildStopsBody(BuildContext context, TransitProvider transit) {
    if (!transit.hasData) {
      switch (transit.status) {
        case LoadStatus.initial:
        case LoadStatus.loading:
          return const LoadingStateWidget(message: 'Duraklar yükleniyor...');
        case LoadStatus.error:
          return SingleChildScrollView(
            child: ErrorRetryWidget(
              message: transit.errorMessage ?? 'Duraklar yüklenemedi.',
              onRetry: transit.retry,
            ),
          );
        case LoadStatus.empty:
        case LoadStatus.success:
          return EmptyStateWidget(
            icon: Icons.directions_bus_outlined,
            title: 'Durak bulunamadı',
            message: 'Sunucuda kayıtlı durak yok.',
            actionLabel: 'Yenile',
            actionIcon: Icons.refresh,
            onAction: transit.retry,
          );
      }
    }
    return RefreshIndicator(
      onRefresh: () => transit.loadAll(isRefresh: true),
      child: _buildList(context, transit),
    );
  }

  /// Nominatim aramasının durumlarını yönetir.
  Widget _buildPlacesBody(BuildContext context) {
    final search = context.watch<CampusSearchProvider>();
    switch (search.status) {
      case SearchStatus.idle:
        return const EmptyStateWidget(
          icon: Icons.travel_explore,
          title: 'Kampüste bir yer arayın',
          message:
              'En az 2 karakter yazın. Seçtiğiniz binaya en yakın durağı '
              've yürüme mesafesini göstereceğiz.',
        );
      case SearchStatus.loading:
        return const LoadingStateWidget(message: 'Kampüste aranıyor...');
      case SearchStatus.empty:
        return EmptyStateWidget(
          icon: Icons.search_off,
          title: 'Sonuç bulunamadı',
          message:
              'Kampüs sınırları içinde "${search.lastQuery}" ile eşleşen '
              'yer yok.',
        );
      case SearchStatus.error:
        return SingleChildScrollView(
          child: ErrorRetryWidget(
            title: 'Arama Yapılamadı',
            message: search.errorMessage ?? 'Arama yapılamadı.',
            onRetry: search.retry,
          ),
        );
      case SearchStatus.success:
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            ...search.results.map(
              (poi) => Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  key: ValueKey('poi_${poi.placeId}'),
                  leading: const Icon(Icons.place, color: AppColors.teal),
                  title: Text(
                    poi.shortName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    poi.displayName,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openPoi(poi),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // OpenStreetMap lisansı (ODbL) kaynak gösterimini zorunlu tutar.
            Text(
              'Veriler © OpenStreetMap katkıcıları',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ],
        );
    }
  }

  Widget _buildList(BuildContext context, TransitProvider transit) {
    final stops = _filterStops(transit.stops);
    final topUpPoint = transit.topUpPoint;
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
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 4, bottom: 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        TransitStatusBanner(transit: transit),
        if (_filter == StopFilter.dolum && topUpPoint != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: DolumInfoCard(
              point: topUpPoint,
              onShowOnMap: () => appState.focusStopOnMap(topUpPoint.stopId),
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
            nearestVehicle: transit.busesSortedForStop(stop.id).firstOrNull,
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

/// Seçilen yere en yakın durağı ve yürüme mesafesini gösterir;
/// kullanıcı durağa gitmek isterse o durakla kapanır.
class _PoiNearestStopSheet extends StatelessWidget {
  final CampusPoi poi;

  const _PoiNearestStopSheet({required this.poi});

  @override
  Widget build(BuildContext context) {
    final transit = context.watch<TransitProvider>();
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            poi.shortName,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(poi.displayName, style: theme.textTheme.bodySmall),
          const SizedBox(height: 16),
          if (transit.hasData)
            ..._buildNearestStop(context, transit)
          else
            TransitStatusBanner(transit: transit, margin: EdgeInsets.zero),
        ],
      ),
    );
  }

  List<Widget> _buildNearestStop(
    BuildContext context,
    TransitProvider transit,
  ) {
    final stop = transit.nearestStopToUser(userLat: poi.lat, userLng: poi.lng);
    final meters = transit.distanceMetersFromUser(
      stop,
      userLat: poi.lat,
      userLng: poi.lng,
    );
    return [
      Text('En yakın durak', style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 4),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: StopListCard.accentFor(stop),
          child: const Icon(Icons.directions_bus, color: Colors.white),
        ),
        title: Text(
          stop.name,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(
          '${stop.code} • ${stop.direction.shortLabel}\n'
          'Yaklaşık $meters m (kuş uçuşu) • '
          '${transit.walkingMinutes(meters)} dk yürüme',
        ),
        isThreeLine: true,
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        key: const Key('poi_open_stop_button'),
        onPressed: () => Navigator.of(context).pop(stop),
        icon: const Icon(Icons.arrow_forward),
        label: const Text('Durak Detayına Git'),
      ),
    ];
  }
}
