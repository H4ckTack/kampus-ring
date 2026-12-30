// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-duraklar-favoriler
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/mock_data.dart';
import '../models/announcement.dart';
import '../models/bus_stop.dart';
import '../providers/transit_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state_widget.dart';
import '../widgets/stop_list_card.dart';
import '../widgets/transit_status_banner.dart';

/// 6. Ayarlar & Ulaşım Duyuruları Ekranı.
class SettingsScreen extends StatelessWidget {
  final AppState appState;

  const SettingsScreen({super.key, required this.appState});

  Future<void> _pickDefaultStop(BuildContext context) async {
    final transit = context.read<TransitProvider>();
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) => _DefaultStopSheet(
        // API'ye ulaşılamadıysa ayar yine yapılabilsin diye yerleşik liste kullanılır.
        stops: transit.hasData ? transit.stops : MockData.stops,
        currentStopId: appState.defaultStopId,
      ),
    );
    if (selected != null) {
      appState.setDefaultStop(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final transit = context.watch<TransitProvider>();

    // Ayarlar ekranı Navigator ile açıldığı için durum değişimlerini kendisi dinler.
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        final muted = isDark ? Colors.white70 : AppColors.mutedText;
        final defaultStop = transit.stopById(appState.defaultStopId);
        final nearest = transit.nearestStopToUser();
        final nearestDistance = transit.distanceMetersFromUser(nearest);

        return Scaffold(
          appBar: AppBar(title: const Text('Ayarlar & Duyurular')),
          body: RefreshIndicator(
            onRefresh: () => transit.loadAll(isRefresh: true),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                const _GroupLabel(text: 'Görünüm'),
                Card(
                  child: SwitchListTile(
                    key: const Key('dark_mode_switch'),
                    secondary: _LeadingIcon(
                      icon: isDark ? Icons.dark_mode : Icons.light_mode,
                      color: AppColors.navy,
                    ),
                    title: const Text('Koyu Tema'),
                    subtitle: const Text('Gece kullanımı için karanlık arayüz'),
                    value: appState.isDarkMode,
                    onChanged: appState.toggleDarkMode,
                  ),
                ),
                const SizedBox(height: 16),
                const _GroupLabel(text: 'Simülasyon & Durak'),
                Card(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        child: Row(
                          children: [
                            const _LeadingIcon(
                              icon: Icons.speed,
                              color: AppColors.teal,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Simülasyon Hızı',
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                  Text(
                                    'Otobüs hareket animasyonu hızı',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SegmentedButton<double>(
                              key: const Key('simulation_speed_selector'),
                              showSelectedIcon: false,
                              segments: const [
                                ButtonSegment(value: 1.0, label: Text('1x')),
                                ButtonSegment(value: 2.0, label: Text('2x')),
                              ],
                              selected: {appState.simulationSpeed},
                              onSelectionChanged: (values) =>
                                  appState.setSimulationSpeed(values.first),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        key: const Key('default_stop_tile'),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 4,
                        ),
                        leading: _LeadingIcon(
                          icon: Icons.star_outline,
                          color: StopListCard.accentFor(defaultStop),
                        ),
                        title: const Text('Varsayılan Durak'),
                        subtitle: Text(
                          '${defaultStop.code} • ${defaultStop.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _pickDefaultStop(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const _GroupLabel(text: 'Konum'),
                Card(
                  child: Column(
                    children: [
                      SwitchListTile(
                        key: const Key('gps_switch'),
                        secondary: _LeadingIcon(
                          icon: appState.gpsPermissionGranted
                              ? Icons.my_location
                              : Icons.location_disabled,
                          color: AppColors.entryGreen,
                        ),
                        title: const Text('GPS İzni (Simülasyon)'),
                        subtitle: Text(
                          appState.gpsPermissionGranted
                              ? 'Konum izni verildi'
                              : 'En yakın durağı bulmak için izin verin',
                        ),
                        value: appState.gpsPermissionGranted,
                        onChanged: appState.setGpsPermission,
                      ),
                      AnimatedCrossFade(
                        duration: const Duration(milliseconds: 220),
                        crossFadeState: appState.gpsPermissionGranted
                            ? CrossFadeState.showSecond
                            : CrossFadeState.showFirst,
                        firstChild: const SizedBox(width: double.infinity),
                        secondChild: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.entryGreen.withValues(
                              alpha: isDark ? 0.22 : 0.1,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.near_me,
                                size: 18,
                                color: isDark
                                    ? Colors.white
                                    : AppColors.entryGreen,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'En yakın durak: ${nearest.code} • ${nearest.name}\n'
                                  '$nearestDistance m • yaklaşık '
                                  '${transit.walkingMinutes(nearestDistance)} dk yürüme',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    height: 1.4,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Expanded(
                      child: _GroupLabel(text: 'NÖHÜ Kampüs Ulaşım Duyuruları'),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${transit.announcements.length} duyuru',
                      style: theme.textTheme.labelSmall?.copyWith(color: muted),
                    ),
                  ],
                ),
                TransitStatusBanner(
                  transit: transit,
                  margin: const EdgeInsets.only(bottom: 8),
                ),
                if (transit.announcements.isNotEmpty)
                  ...transit.announcements.map(
                    (a) => _AnnouncementCard(announcement: a),
                  )
                else if (transit.errorMessage == null &&
                    (transit.status == LoadStatus.success ||
                        transit.status == LoadStatus.empty))
                  const EmptyStateWidget(
                    icon: Icons.campaign_outlined,
                    title: 'Güncel duyuru yok',
                    message: 'Yeni ulaşım duyuruları burada görünecek.',
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _GroupLabel extends StatelessWidget {
  final String text;

  const _GroupLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 6),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 0.6,
          color: theme.brightness == Brightness.dark
              ? theme.colorScheme.primary
              : AppColors.navy,
        ),
      ),
    );
  }
}

class _LeadingIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _LeadingIcon({required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.3 : 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 22, color: isDark ? Colors.white : color),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final Announcement announcement;

  const _AnnouncementCard({required this.announcement});

  static (Color, IconData) _styleFor(String tag) {
    switch (tag) {
      case 'ÖNEMLİ':
        return (AppColors.occupancyHigh, Icons.priority_high);
      case 'DOLUM':
        return (AppColors.dolumPurple, Icons.credit_card);
      case 'YENİ':
        return (AppColors.teal, Icons.fiber_new);
      default:
        return (AppColors.navy, Icons.campaign_outlined);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? Colors.white70 : AppColors.mutedText;
    final (color, icon) = _styleFor(announcement.tag);

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        key: PageStorageKey('announcement_${announcement.id}'),
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withValues(alpha: isDark ? 0.3 : 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: isDark ? Colors.white : color, size: 20),
        ),
        title: Text(
          announcement.title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: isDark ? 0.35 : 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  announcement.tag,
                  style: TextStyle(
                    color: isDark ? Colors.white : color,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                announcement.dateLabel,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
        children: [
          Text(
            announcement.body,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _DefaultStopSheet extends StatelessWidget {
  final List<BusStop> stops;
  final String currentStopId;

  const _DefaultStopSheet({required this.stops, required this.currentStopId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sortedStops = List<BusStop>.from(stops)
      ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, controller) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Row(
              children: [
                Text(
                  'Varsayılan Durak Seç',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: RadioGroup<String>(
              groupValue: currentStopId,
              onChanged: (value) {
                if (value != null) Navigator.of(context).pop(value);
              },
              child: ListView.builder(
                controller: controller,
                itemCount: sortedStops.length,
                itemBuilder: (context, index) {
                  final stop = sortedStops[index];
                  final accent = StopListCard.accentFor(stop);
                  return RadioListTile<String>(
                    value: stop.id,
                    title: Text(stop.name),
                    subtitle: Text(
                      '${stop.code} • ${stop.direction.label}'
                      '${stop.hasTopUpPoint ? ' • Dolum' : ''}',
                    ),
                    secondary: CircleAvatar(radius: 6, backgroundColor: accent),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
