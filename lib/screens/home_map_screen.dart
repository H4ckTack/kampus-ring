// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-harita-analiz
import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/mock_data.dart';
import '../models/bus_stop.dart';
import '../theme/app_theme.dart';
import '../widgets/bus_eta_card.dart';
import '../widgets/campus_map_widget.dart';
import 'settings_screen.dart';
import 'stop_detail_screen.dart';

/// 1. Ana Ekran — NÖHÜ Kampüs Haritası & Canlı Ring Takibi.
class HomeMapScreen extends StatefulWidget {
  final AppState appState;

  const HomeMapScreen({super.key, required this.appState});

  @override
  State<HomeMapScreen> createState() => _HomeMapScreenState();
}

class _HomeMapScreenState extends State<HomeMapScreen> {
  MapFilter _filter = MapFilter.all;

  Future<void> _showGpsPermissionDialog() async {
    final alreadyGranted = widget.appState.gpsPermissionGranted;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          icon: const Icon(
            Icons.location_on_rounded,
            size: 36,
            color: Color(0xFF2563EB),
          ),
          title: Text(
            alreadyGranted
                ? 'GPS Konum İzni Açık'
                : 'Kampüs İçi Konum İzni',
            textAlign: TextAlign.center,
          ),
          content: Text(
            alreadyGranted
                ? 'En yakın NÖHÜ durağı anlık konumunuza göre otomatik belirleniyor (simülasyon modu). Konum takibini kapatmak ister misiniz?'
                : 'Bulunduğunuz konuma en yakın NÖHÜ durağını ve yürüyüş süresini otomatik hesaplamak için konum izni (Aşama 2: geolocator) kullanılacaktır. Şimdi izin verilsin mi?',
            textAlign: TextAlign.center,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(alreadyGranted ? 'Kapat' : 'Şimdi Değil'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor:
                    alreadyGranted ? AppColors.navy : const Color(0xFF2563EB),
              ),
              child: Text(alreadyGranted ? 'Açık Kalsın' : 'İzin Ver'),
            ),
          ],
        );
      },
    );

    if (result == null || !mounted) return;
    widget.appState.setGpsPermission(result);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result
              ? 'GPS aktif! En yakın durak: ${MockData.nearestStopToUser().name}'
              : 'GPS kapatıldı. İstediğiniz durağı manuel seçebilirsiniz.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _selectFilter(MapFilter next) {
    setState(() => _filter = next);
    if (next == MapFilter.dolum) {
      widget.appState.setFocusedStop(MockData.educationTopUpPoint.stopId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    final selectedStop = MockData.stopById(appState.focusedStopId);
    final sortedBuses = MockData.busesSortedForStop(selectedStop.id);
    final nearestBus = sortedBuses.first;
    final otherBuses = sortedBuses.skip(1).toList();
    final nearestStop = MockData.nearestStopToUser();
    final nearestStopDist = MockData.distanceMetersFromUser(nearestStop);
    final selectedDist = MockData.distanceMetersFromUser(selectedStop);
    final isFav = appState.isFavorite(selectedStop.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Kampüs Ring',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
            Text(
              'NÖHÜ Merkez Yerleşke • Yeşil & Bordo Hat',
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.78),
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 14),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.entryGreen.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF86EFAC).withValues(alpha: 0.6),
              ),
            ),
            child: Center(
              child: Text(
                'CANLI ${appState.simulationSpeed.toStringAsFixed(0)}x',
                style: const TextStyle(
                  color: Color(0xFFBBF7D0),
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: appState.gpsPermissionGranted
                ? 'GPS Aktif — Yönet'
                : 'GPS Konum İzni Ver',
            icon: Icon(
              appState.gpsPermissionGranted
                  ? Icons.my_location_rounded
                  : Icons.location_searching_rounded,
              color: appState.gpsPermissionGranted
                  ? const Color(0xFF93C5FD)
                  : Colors.white,
            ),
            onPressed: _showGpsPermissionDialog,
          ),
          IconButton(
            tooltip: 'Ayarlar & Duyurular',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(appState: appState),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
        children: [
          // Üst bilgi şeridi: Hava Durumu + GPS En Yakın Durak
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? AppColors.cardDark : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? const Color(0xFF334155) : AppColors.borderLight,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.wb_cloudy_rounded,
                  size: 18,
                  color: AppColors.teal,
                ),
                const SizedBox(width: 6),
                const Expanded(
                  child: Text(
                    'Niğde: ${MockData.weatherTempText} • ${MockData.weatherDescText}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: appState.gpsPermissionGranted
                      ? () => appState.setFocusedStop(nearestStop.id)
                      : _showGpsPermissionDialog,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: appState.gpsPermissionGranted
                          ? const Color(0xFFDBEAFE)
                          : AppColors.surfaceLight,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: appState.gpsPermissionGranted
                            ? const Color(0xFF2563EB).withValues(alpha: 0.4)
                            : AppColors.borderLight,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          appState.gpsPermissionGranted
                              ? Icons.near_me_rounded
                              : Icons.gps_fixed_rounded,
                          size: 12.5,
                          color: appState.gpsPermissionGranted
                              ? const Color(0xFF1D4ED8)
                              : AppColors.navy,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          appState.gpsPermissionGranted
                              ? '${nearestStop.code} • ${nearestStopDist}m'
                              : 'GPS İzni Ver',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            color: appState.gpsPermissionGranted
                                ? const Color(0xFF1D4ED8)
                                : AppColors.navy,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 9),

          // Filtre çipleri
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChipItem(
                  label: 'Tümü (16)',
                  selected: _filter == MapFilter.all,
                  activeColor: AppColors.teal,
                  onTap: () => _selectFilter(MapFilter.all),
                ),
                const SizedBox(width: 7),
                _FilterChipItem(
                  label: 'Giriş (Yeşil)',
                  selected: _filter == MapFilter.entry,
                  activeColor: AppColors.entryGreen,
                  onTap: () => _selectFilter(MapFilter.entry),
                ),
                const SizedBox(width: 7),
                _FilterChipItem(
                  label: 'Çıkış (Bordo)',
                  selected: _filter == MapFilter.exit,
                  activeColor: AppColors.exitMaroon,
                  onTap: () => _selectFilter(MapFilter.exit),
                ),
                const SizedBox(width: 7),
                _FilterChipItem(
                  label: 'Eğitim Dolum',
                  selected: _filter == MapFilter.dolum,
                  activeColor: AppColors.dolumPurple,
                  onTap: () => _selectFilter(MapFilter.dolum),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Gerçekçi interaktif NÖHÜ kampüs haritası
          SizedBox(
            height: 365,
            child: CampusMapWidget(
              stops: MockData.stops,
              vehicles: MockData.vehicles,
              selectedStopId: selectedStop.id,
              showGpsUser: appState.gpsPermissionGranted,
              activeFilter: _filter,
              onRequestGps: _showGpsPermissionDialog,
              onStopSelected: (stop) => appState.setFocusedStop(stop.id),
            ),
          ),

          const SizedBox(height: 12),

          // Seçili durak özet kartı
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                        color: AppColors.borderLight,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selectedStop.direction ==
                                            StopDirection.entry
                                        ? AppColors.entryGreenBg
                                        : selectedStop.direction ==
                                                StopDirection.exit
                                            ? AppColors.exitMaroonBg
                                            : AppColors.surfaceLight,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    '${selectedStop.code} • ${selectedStop.direction.shortLabel}',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: selectedStop.direction ==
                                              StopDirection.entry
                                          ? AppColors.entryGreen
                                          : selectedStop.direction ==
                                                  StopDirection.exit
                                              ? AppColors.exitMaroon
                                              : AppColors.navy,
                                    ),
                                  ),
                                ),
                                if (selectedStop.hasTopUpPoint) ...[
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.dolumPurpleBg,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'DOLUM NOKTASI',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.dolumPurple,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 5),
                            Text(
                              selectedStop.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              selectedStop.hasTopUpPoint
                                  ? 'Bu durakta fiziksel kart dolum noktası var.'
                                  : 'Eğitim Dolum Noktasına ~${selectedStop.distanceToTopUpMeters} m'
                                      '${appState.gpsPermissionGranted ? " • Sizden ${selectedDist}m (${MockData.walkingMinutes(selectedDist)} dk yürüme)" : ""}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: selectedStop.hasTopUpPoint
                                    ? AppColors.dolumPurple
                                    : AppColors.mutedText,
                                fontWeight: selectedStop.hasTopUpPoint
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: isFav ? 'Favoriden çıkar' : 'Favoriye ekle',
                        icon: Icon(
                          isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFav ? AppColors.occupancyHigh : null,
                        ),
                        onPressed: () =>
                            appState.toggleFavorite(selectedStop.id),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // En yakın otobüs vurgu kartı
                  BusEtaCard(
                    vehicle: nearestBus,
                    stopId: selectedStop.id,
                    highlighted: true,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => StopDetailScreen(
                            stop: selectedStop,
                            appState: appState,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 10),

                  // Diğer tüm otobüsler önizlemesi
                  Text(
                    'Diğer Tüm Otobüslerin Tahmini Varış Süreleri:',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white70 : AppColors.mutedText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: otherBuses.map((bus) {
                      final fg = AppColors.occupancyColor(bus.occupancyPercent);
                      final bg =
                          AppColors.occupancyBgColor(bus.occupancyPercent);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: isDark ? fg.withValues(alpha: 0.2) : bg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: fg.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Text(
                          '${bus.code} • ${bus.etaTo(selectedStop.id)} dk (%${bus.occupancyPercent})',
                          style: TextStyle(
                            color: fg,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => StopDetailScreen(
                              stop: selectedStop,
                              appState: appState,
                            ),
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.navy,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: const Icon(Icons.schedule_rounded, size: 18),
                      label: const Text(
                        'Durak Detayı & Tüm Tahminler',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool selected;
  final Color activeColor;
  final VoidCallback onTap;

  const _FilterChipItem({
    required this.label,
    required this.selected,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : null,
        ),
      ),
      selected: selected,
      selectedColor: activeColor,
      checkmarkColor: Colors.white,
      onSelected: (_) => onTap(),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    );
  }
}
