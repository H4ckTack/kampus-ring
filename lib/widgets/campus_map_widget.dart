// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-harita-analiz
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;

import '../data/mock_data.dart';
import '../models/bus_stop.dart';
import '../models/bus_vehicle.dart';
import '../theme/app_theme.dart';

/// Harita katmanı filtresi.
enum MapFilter { all, entry, exit, dolum }

/// Gerçekçi NÖHÜ Merkez Yerleşkesi harita bileşeni.
/// - "Gerçek Harita" modu: API anahtarı gerektirmeyen OpenStreetMap (`flutter_map`).
/// - "Kroki" modu: Kullanıcının çizdiği gerçek yerleşke krokisine birebir uyan vektör harita.
class CampusMapWidget extends StatefulWidget {
  final List<BusStop> stops;
  final List<BusVehicle> vehicles;
  final ValueListenable<List<BusVehicle>>? vehiclesListenable;
  final String selectedStopId;
  final ValueChanged<BusStop> onStopSelected;
  final bool showGpsUser;
  final MapFilter activeFilter;
  final VoidCallback? onRequestGps;

  const CampusMapWidget({
    super.key,
    required this.stops,
    required this.vehicles,
    this.vehiclesListenable,
    required this.selectedStopId,
    required this.onStopSelected,
    this.showGpsUser = false,
    this.activeFilter = MapFilter.all,
    this.onRequestGps,
  });

  @override
  State<CampusMapWidget> createState() => _CampusMapWidgetState();
}

class _CampusMapWidgetState extends State<CampusMapWidget> {
  final MapController _mapController = MapController();
  late bool _useRealisticMap;

  bool get _isRunningInTest =>
      WidgetsBinding.instance.runtimeType.toString().contains('Test');

  @override
  void initState() {
    super.initState();
    // Test ortamında ağ bağlantısı olmadığı için vektör kroki kullanılır;
    // gerçek cihazda/Chrome'da varsayılan olarak OpenStreetMap açılır.
    _useRealisticMap = !_isRunningInTest;
  }

  @override
  void didUpdateWidget(covariant CampusMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedStopId != widget.selectedStopId &&
        _useRealisticMap &&
        !_isRunningInTest) {
      final stop = MockData.stopById(widget.selectedStopId);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        try {
          _mapController.move(
            LatLng(stop.lat, stop.lng),
            math.max(15.6, _mapController.camera.zoom),
          );
        } catch (_) {
          // Harita ilk frame'de hazır değilse sessizce geç.
        }
      });
    }
  }

  List<BusStop> get _visibleStops {
    switch (widget.activeFilter) {
      case MapFilter.entry:
        return widget.stops
            .where((s) =>
                s.direction == StopDirection.entry ||
                s.direction == StopDirection.hub)
            .toList();
      case MapFilter.exit:
        return widget.stops
            .where((s) =>
                s.direction == StopDirection.exit ||
                s.direction == StopDirection.hub)
            .toList();
      case MapFilter.dolum:
        return widget.stops.where((s) => s.hasTopUpPoint).toList();
      case MapFilter.all:
        return widget.stops;
    }
  }

  List<BusVehicle> _filterVehicles(List<BusVehicle> source) {
    switch (widget.activeFilter) {
      case MapFilter.entry:
        return source
            .where((v) => v.direction == StopDirection.entry)
            .toList();
      case MapFilter.exit:
        return source
            .where((v) => v.direction == StopDirection.exit)
            .toList();
      case MapFilter.dolum:
        return const [];
      case MapFilter.all:
        return source;
    }
  }

  BusStop _resolveStop(String stopId) {
    for (final s in widget.stops) {
      if (s.id == stopId) return s;
    }
    return MockData.stopById(stopId);
  }

  List<Marker> _buildBusMarkers(List<BusVehicle> source) {
    return _filterVehicles(source).map((bus) {
      final bg = AppColors.occupancyColor(bus.occupancyPercent);
      return Marker(
        point: LatLng(bus.lat, bus.lng),
        width: 48,
        height: 24,
        child: GestureDetector(
          onTap: () => widget.onStopSelected(_resolveStop(bus.currentStopId)),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 2,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white, width: 1.6),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.26),
                  blurRadius: 4,
                  offset: const Offset(0, 1.5),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.directions_bus_rounded,
                  size: 11,
                  color: Colors.white,
                ),
                const SizedBox(width: 2),
                Text(
                  bus.code.replaceAll('Ring-', ''),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9.2,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }

  Widget _buildSketchBuses(List<BusVehicle> source, double w, double usableH) {
    return Stack(
      children: _filterVehicles(source).map((bus) {
        final pos = _busSketchOffset(bus, w, usableH);
        final bg = AppColors.occupancyColor(bus.occupancyPercent);
        return Positioned(
          left: pos.dx - 18,
          top: pos.dy - 11,
          child: GestureDetector(
            onTap: () => widget.onStopSelected(_resolveStop(bus.currentStopId)),
            child: Container(
              width: 36,
              height: 22,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: Colors.white, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.25),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  bus.code.replaceAll('Ring-', ''),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _stopColor(BusStop stop) {
    if (stop.hasTopUpPoint) return AppColors.dolumPurple;
    switch (stop.direction) {
      case StopDirection.entry:
        return AppColors.entryGreen;
      case StopDirection.exit:
        return AppColors.exitMaroon;
      case StopDirection.hub:
        return AppColors.navy;
    }
  }

  void _zoomBy(double delta) {
    try {
      final zoom = (_mapController.camera.zoom + delta).clamp(13.5, 18.0);
      _mapController.move(_mapController.camera.center, zoom);
    } catch (_) {}
  }

  void _centerCampus() {
    try {
      _mapController.move(MockData.campusCenter, 14.6);
    } catch (_) {}
  }

  void _focusUserGps() {
    if (!widget.showGpsUser) {
      widget.onRequestGps?.call();
      return;
    }
    final nearest = MockData.nearestStopToUser();
    widget.onStopSelected(nearest);
    if (_useRealisticMap && !_isRunningInTest) {
      try {
        _mapController.move(
          const LatLng(MockData.mockUserLat, MockData.mockUserLng),
          16.0,
        );
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: isDark ? const Color(0xFF334155) : AppColors.borderLight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.08),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Ana harita içeriği
            Positioned.fill(
              child: _useRealisticMap
                  ? _buildOpenStreetMap()
                  : _buildIllustratedSketchMap(isDark),
            ),

            // Sol üst: Mod değiştirici (Gerçek Harita / Kroki)
            Positioned(
              top: 10,
              left: 10,
              child: _buildModeToggle(),
            ),

            // Sağ üst: Harita kontrolleri
            Positioned(
              top: 10,
              right: 10,
              child: Column(
                children: [
                  if (_useRealisticMap) ...[
                    _MapControlButton(
                      icon: Icons.add_rounded,
                      tooltip: 'Yakınlaştır',
                      onTap: () => _zoomBy(0.7),
                    ),
                    const SizedBox(height: 6),
                    _MapControlButton(
                      icon: Icons.remove_rounded,
                      tooltip: 'Uzaklaştır',
                      onTap: () => _zoomBy(-0.7),
                    ),
                    const SizedBox(height: 6),
                    _MapControlButton(
                      icon: Icons.center_focus_strong_rounded,
                      tooltip: 'Kampüsü ortala',
                      onTap: _centerCampus,
                    ),
                    const SizedBox(height: 6),
                  ],
                  _MapControlButton(
                    icon: widget.showGpsUser
                        ? Icons.my_location_rounded
                        : Icons.location_searching_rounded,
                    tooltip: widget.showGpsUser
                        ? 'En yakın durağa odaklan'
                        : 'GPS izni ver',
                    iconColor: widget.showGpsUser
                        ? const Color(0xFF2563EB)
                        : AppColors.navy,
                    onTap: _focusUserGps,
                  ),
                ],
              ),
            ),

            // Alt açıklama şeridi (Legend)
            Positioned(
              left: 10,
              right: 10,
              bottom: 8,
              child: _buildLegend(isDark),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeToggle() {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ModeChip(
            label: 'Gerçek Harita',
            icon: Icons.public_rounded,
            selected: _useRealisticMap,
            onTap: () => setState(() => _useRealisticMap = true),
          ),
          _ModeChip(
            label: 'Kroki',
            icon: Icons.route_rounded,
            selected: !_useRealisticMap,
            onTap: () => setState(() => _useRealisticMap = false),
          ),
        ],
      ),
    );
  }

  Widget _buildOpenStreetMap() {
    final showEntry = widget.activeFilter == MapFilter.all ||
        widget.activeFilter == MapFilter.entry;
    final showExit = widget.activeFilter == MapFilter.all ||
        widget.activeFilter == MapFilter.exit;
    final nearest = widget.showGpsUser ? MockData.nearestStopToUser() : null;

    return FlutterMap(
      mapController: _mapController,
      options: const MapOptions(
        initialCenter: MockData.campusCenter,
        initialZoom: 14.6,
        minZoom: 13.5,
        maxZoom: 18.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'tr.edu.ohu.ez.kampus_ring',
          maxNativeZoom: 19,
        ),

        // Güzergâh çizgileri (beyaz dış kontur + zarif gerçek çift şerit hat rengi)
        PolylineLayer(
          polylines: [
            if (showEntry) ...[
              Polyline(
                points: MockData.entryRouteLatLngs,
                strokeWidth: 5.5,
                strokeCap: StrokeCap.round,
                strokeJoin: StrokeJoin.round,
                color: Colors.white.withValues(alpha: 0.92),
              ),
              Polyline(
                points: MockData.entryRouteLatLngs,
                strokeWidth: 3.4,
                strokeCap: StrokeCap.round,
                strokeJoin: StrokeJoin.round,
                color: AppColors.entryGreen,
              ),
            ],
            if (showExit) ...[
              Polyline(
                points: MockData.exitRouteLatLngs,
                strokeWidth: 5.5,
                strokeCap: StrokeCap.round,
                strokeJoin: StrokeJoin.round,
                color: Colors.white.withValues(alpha: 0.92),
              ),
              Polyline(
                points: MockData.exitRouteLatLngs,
                strokeWidth: 3.4,
                strokeCap: StrokeCap.round,
                strokeJoin: StrokeJoin.round,
                color: AppColors.exitMaroon,
              ),
            ],
            if (nearest != null)
              Polyline(
                points: [
                  const LatLng(MockData.mockUserLat, MockData.mockUserLng),
                  LatLng(nearest.lat, nearest.lng),
                ],
                strokeWidth: 2.6,
                strokeCap: StrokeCap.round,
                color: const Color(0xFF2563EB),
                pattern: const StrokePattern.dotted(spacingFactor: 1.8),
              ),
          ],
        ),

        // GPS kullanıcı konumu doğruluk halkası
        if (widget.showGpsUser)
          CircleLayer(
            circles: [
              CircleMarker(
                point: const LatLng(MockData.mockUserLat, MockData.mockUserLng),
                radius: 65,
                useRadiusInMeter: true,
                color: const Color(0xFF2563EB).withValues(alpha: 0.14),
                borderColor: const Color(0xFF2563EB).withValues(alpha: 0.45),
                borderStrokeWidth: 1.5,
              ),
            ],
          ),

        // Durak, Eğitim Dolum, GPS ve Otobüs marker'ları
        MarkerLayer(
          markers: [
            // 16 durak pini (kompakt, yol isimlerini kapatmayan tasarım)
            ..._visibleStops.map((stop) {
              final isSelected = stop.id == widget.selectedStopId;
              final color = _stopColor(stop);
              final size = stop.hasTopUpPoint
                  ? 28.0
                  : isSelected
                      ? 24.0
                      : 15.0;

              return Marker(
                point: LatLng(stop.lat, stop.lng),
                width: isSelected ? 104 : size + 6,
                height: isSelected ? 46 : size + 6,
                alignment: Alignment.center,
                child: GestureDetector(
                  onTap: () => widget.onStopSelected(stop),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isSelected)
                        Container(
                          margin: const EdgeInsets.only(bottom: 2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.navy,
                            borderRadius: BorderRadius.circular(7),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 3,
                              ),
                            ],
                          ),
                          child: Text(
                            stop.code,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8.8,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      Container(
                        width: size,
                        height: size,
                        decoration: BoxDecoration(
                          color: stop.hasTopUpPoint
                              ? AppColors.dolumPurple
                              : isSelected
                                  ? AppColors.navy
                                  : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? Colors.white : color,
                            width: isSelected ? 2.4 : 2.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.22),
                              blurRadius: 4,
                              offset: const Offset(0, 1.5),
                            ),
                          ],
                        ),
                        child: Center(
                          child: stop.hasTopUpPoint
                              ? const Text(
                                  'TL',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 8.8,
                                    fontWeight: FontWeight.w900,
                                  ),
                                )
                              : isSelected
                                  ? const Icon(
                                      Icons.place_rounded,
                                      color: Colors.white,
                                      size: 13,
                                    )
                                  : stop.direction == StopDirection.hub
                                      ? const Icon(
                                          Icons.hub_rounded,
                                          color: AppColors.navy,
                                          size: 9,
                                        )
                                      : null,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            // Kullanıcı GPS noktası
            if (widget.showGpsUser)
              Marker(
                point: const LatLng(MockData.mockUserLat, MockData.mockUserLng),
                width: 24,
                height: 24,
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2563EB).withValues(alpha: 0.5),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),

        // Simüle edilen canlı otobüsler (yalnızca bu katman sık yenilenir)
        if (widget.vehiclesListenable != null)
          ValueListenableBuilder<List<BusVehicle>>(
            valueListenable: widget.vehiclesListenable!,
            builder: (context, liveVehicles, _) => MarkerLayer(
              markers: _buildBusMarkers(liveVehicles),
            ),
          )
        else
          MarkerLayer(
            markers: _buildBusMarkers(widget.vehicles),
          ),

        // OpenStreetMap küçük atıf notu
        Positioned(
          right: 6,
          bottom: 42,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.78),
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              '© OpenStreetMap',
              style: TextStyle(fontSize: 8.5, color: Color(0xFF475569)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIllustratedSketchMap(bool isDark) {
    return Container(
      color: isDark ? const Color(0xFF13222E) : const Color(0xFFE7F2EC),
      child: InteractiveViewer(
        minScale: 1.0,
        maxScale: 2.6,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            final padBottom = 40.0;
            final usableH = math.max(120.0, h - padBottom);

            Offset toOffset(double mx, double my) =>
                Offset(mx * w, my * usableH + 8);

            return Stack(
              children: [
                // Arka plan kampüs binaları, yollar, Yeşil ve Bordo hat çizimi
                Positioned.fill(
                  child: CustomPaint(
                    painter: _CampusSketchPainter(
                      isDark: isDark,
                      usableH: usableH,
                      showEntry: widget.activeFilter == MapFilter.all ||
                          widget.activeFilter == MapFilter.entry,
                      showExit: widget.activeFilter == MapFilter.all ||
                          widget.activeFilter == MapFilter.exit,
                    ),
                  ),
                ),

                // Tıklanabilir duraklar
                ..._visibleStops.map((stop) {
                  final pos = toOffset(stop.mapX, stop.mapY);
                  final isSelected = stop.id == widget.selectedStopId;
                  final color = _stopColor(stop);
                  final r = stop.hasTopUpPoint
                      ? 14.0
                      : isSelected
                          ? 12.0
                          : 8.5;

                  return Positioned(
                    left: pos.dx - r,
                    top: pos.dy - r,
                    child: GestureDetector(
                      onTap: () => widget.onStopSelected(stop),
                      child: Tooltip(
                        message: '${stop.code} • ${stop.name}',
                        child: Container(
                          width: r * 2,
                          height: r * 2,
                          decoration: BoxDecoration(
                            color: stop.hasTopUpPoint
                                ? AppColors.dolumPurple
                                : isSelected
                                    ? AppColors.navy
                                    : Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? Colors.white : color,
                              width: isSelected ? 2.5 : 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                          child: stop.hasTopUpPoint
                              ? const Center(
                                  child: Text(
                                    'TL',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 8.5,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  );
                }),

                // GPS kullanıcı noktası (kroki)
                if (widget.showGpsUser)
                  Positioned(
                    left: 0.48 * w - 9,
                    top: 0.34 * usableH + 8 - 9,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF2563EB).withValues(alpha: 0.5),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  ),

                // Otobüsler (kroki — yalnızca bu katman sık yenilenir)
                Positioned.fill(
                  child: widget.vehiclesListenable != null
                      ? ValueListenableBuilder<List<BusVehicle>>(
                          valueListenable: widget.vehiclesListenable!,
                          builder: (context, liveVehicles, _) =>
                              _buildSketchBuses(liveVehicles, w, usableH),
                        )
                      : _buildSketchBuses(widget.vehicles, w, usableH),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Offset _busSketchOffset(BusVehicle bus, double w, double usableH) {
    final stop = MockData.stopById(bus.currentStopId);
    final dx = switch (bus.id) {
      'ring101' => -0.09 * w,
      'ring102' => 0.11 * w,
      'ring103' => 0.10 * w,
      _ => 0.0,
    };
    final dy = bus.id == 'ring104' ? 0.08 * usableH : 0.0;
    return Offset(
      (stop.mapX * w + dx).clamp(24.0, w - 24.0),
      (stop.mapY * usableH + 8 + dy).clamp(20.0, usableH - 12.0),
    );
  }

  Widget _buildLegend(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: (isDark ? const Color(0xFF0F172A) : Colors.white)
            .withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? const Color(0xFF334155) : AppColors.borderLight,
        ),
      ),
      child: const FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _LegendDot(color: AppColors.entryGreen, label: 'Giriş Hattı'),
            SizedBox(width: 10),
            _LegendDot(color: AppColors.exitMaroon, label: 'Çıkış Hattı'),
            SizedBox(width: 10),
            _LegendDot(color: AppColors.dolumPurple, label: 'Eğitim Dolum'),
            SizedBox(width: 10),
            _LegendDot(color: AppColors.occupancyMid, label: 'Orta'),
            SizedBox(width: 10),
            _LegendDot(color: AppColors.occupancyHigh, label: 'Yoğun'),
          ],
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: selected ? Colors.white : AppColors.navy,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.navy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapControlButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color iconColor;

  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.iconColor = AppColors.navy,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withValues(alpha: 0.94),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: const BorderSide(color: AppColors.borderLight),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 19, color: iconColor),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8.5,
          height: 8.5,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

/// Gerçekçi gölgeli kampüs blokları ve Yeşil/Bordo hat yollarını çizen vektör ressam.
class _CampusSketchPainter extends CustomPainter {
  final bool isDark;
  final double usableH;
  final bool showEntry;
  final bool showExit;

  _CampusSketchPainter({
    required this.isDark,
    required this.usableH,
    required this.showEntry,
    required this.showExit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = usableH;

    // Kampüs dış sınır çerçevesi
    final borderPaint = Paint()
      ..color = isDark ? const Color(0xFF334155) : const Color(0xFFB6C7BE)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, h * 0.08 + 8, w * 0.88, h * 0.84),
        const Radius.circular(12),
      ),
      borderPaint,
    );

    // Gölgeli fakülte binaları
    final blocks = [
      (0.45, 0.30, 0.19, 0.13, 'Mühendislik'),
      (0.26, 0.30, 0.16, 0.12, 'Diş Hek.'),
      (0.25, 0.48, 0.14, 0.12, 'Eğitim'),
      (0.43, 0.50, 0.19, 0.12, 'Kütüphane'),
      (0.67, 0.50, 0.18, 0.12, 'Yemekhane'),
      (0.67, 0.30, 0.18, 0.12, 'Çıkış Kapısı'),
    ];
    for (final (bx, by, bw, bh, title) in blocks) {
      final rect = Rect.fromLTWH(bx * w, by * h + 8, bw * w, bh * h);
      final rr = RRect.fromRectAndRadius(rect, const Radius.circular(6));
      canvas.drawRRect(
        rr.shift(const Offset(2, 3)),
        Paint()..color = Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
      );
      canvas.drawRRect(
        rr,
        Paint()
          ..color = isDark ? const Color(0xFF243447) : const Color(0xFFDCE5DF),
      );
      canvas.drawRRect(
        rr,
        Paint()
          ..color = isDark ? const Color(0xFF475569) : const Color(0xFF9FB0A5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: title,
          style: TextStyle(
            fontSize: 8.5,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.white60 : const Color(0xFF334155),
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: rect.width - 4);
      tp.paint(
        canvas,
        Offset(
          rect.center.dx - tp.width / 2,
          rect.center.dy - tp.height / 2,
        ),
      );
    }

    // Yeşil Hat — Kampüse Giriş
    if (showEntry) {
      final entryPath = Path()
        ..moveTo(0.80 * w, 0.12 * h + 8)
        ..lineTo(0.10 * w, 0.12 * h + 8)
        ..lineTo(0.10 * w, 0.84 * h + 8)
        ..lineTo(0.80 * w, 0.84 * h + 8);
      canvas.drawPath(
        entryPath,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawPath(
        entryPath,
        Paint()
          ..color = AppColors.entryGreen
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.6
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    // Bordo Hat — Kampüsten Çıkış
    if (showExit) {
      final exitPath = Path()
        ..moveTo(0.80 * w, 0.86 * h + 8)
        ..lineTo(0.15 * w, 0.86 * h + 8)
        ..lineTo(0.15 * w, 0.70 * h + 8)
        ..lineTo(0.78 * w, 0.70 * h + 8)
        ..lineTo(0.78 * w, 0.58 * h + 8)
        ..lineTo(0.20 * w, 0.58 * h + 8)
        ..lineTo(0.20 * w, 0.24 * h + 8)
        ..lineTo(0.88 * w, 0.24 * h + 8)
        ..lineTo(0.92 * w, 0.13 * h + 8);
      canvas.drawPath(
        exitPath,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawPath(
        exitPath,
        Paint()
          ..color = AppColors.exitMaroon
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.6
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }

    // Dolmuş Ana Merkez etiketi
    final hubTp = TextPainter(
      text: TextSpan(
        text: 'Dolmuş Ana Merkez',
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w800,
          color: isDark ? Colors.white70 : AppColors.navy,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    hubTp.paint(canvas, Offset(0.68 * w, 0.90 * h + 5));
  }

  @override
  bool shouldRepaint(covariant _CampusSketchPainter oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.showEntry != showEntry ||
        oldDelegate.showExit != showExit;
  }
}
