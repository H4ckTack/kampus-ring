// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-harita-analiz
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/mock_data.dart';
import '../models/bus_stop.dart';
import '../providers/transit_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/async_state_widgets.dart';
import '../widgets/dolum_info_card.dart';
import '../widgets/empty_state_widget.dart';
import 'stop_detail_screen.dart';

/// 3. Giriş / Çıkış Analizi & Eğitim Kart Dolum Noktası Ekranı.
class GateAnalysisScreen extends StatelessWidget {
  final AppState appState;

  const GateAnalysisScreen({super.key, required this.appState});

  @override
  Widget build(BuildContext context) {
    final transit = context.watch<TransitProvider>();
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        Widget buildBody() {
          if ((transit.status == LoadStatus.initial ||
                  transit.status == LoadStatus.loading) &&
              !transit.hasData) {
            return const LoadingStateWidget(
              message: 'Giriş ve çıkış analiz verileri yükleniyor...',
            );
          }

          if (transit.status == LoadStatus.error && !transit.hasData) {
            return ErrorRetryWidget(
              message: transit.errorMessage ??
                  'Analiz verileri alınamadı. Lütfen bağlantınızı kontrol edin.',
              onRetry: transit.retry,
            );
          }

          if (transit.status == LoadStatus.empty || !transit.hasData) {
            return EmptyStateWidget(
              icon: Icons.analytics_outlined,
              title: 'Analiz verisi bulunamadı',
              message: 'Sunucudan aktif otobüs veya durak bilgisi dönmedi.',
              actionLabel: 'Yenile',
              onAction: transit.retry,
            );
          }

          final entryBuses = transit.busesByDirection(StopDirection.entry);
          final exitBuses = transit.busesByDirection(StopDirection.exit);

          final entryAvg = transit.averageOccupancy(entryBuses);
          final exitAvg = transit.averageOccupancy(exitBuses);

          final gateIn = transit.stopById('g01');
          final gateOut = transit.stopById('c09');

          final sortedForGateIn = List.of(entryBuses)
            ..sort((a, b) => a.etaTo(gateIn.id).compareTo(b.etaTo(gateIn.id)));
          final sortedForGateOut = List.of(exitBuses)
            ..sort((a, b) => a.etaTo(gateOut.id).compareTo(b.etaTo(gateOut.id)));

          final nearestStop = transit.nearestStopToUser();
          final nearestDist = transit.distanceMetersFromUser(nearestStop);
          final sortedForNearest = transit.busesSortedForStop(nearestStop.id);
          final nearestBusToUserStop =
              sortedForNearest.isNotEmpty ? sortedForNearest.first : null;
          final topUpPoint = transit.topUpPoint ?? MockData.educationTopUpPoint;

          return RefreshIndicator(
            onRefresh: () => transit.loadAll(isRefresh: true),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
              children: [
                // GPS En Yakın Durak Analiz Kartı (FG13)
                Card(
                  color: appState.gpsPermissionGranted
                      ? const Color(0xFFEFF6FF)
                      : null,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: appState.gpsPermissionGranted
                          ? const Color(0xFF2563EB).withValues(alpha: 0.5)
                          : AppColors.borderLight,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(13),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF2563EB).withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            appState.gpsPermissionGranted
                                ? Icons.my_location_rounded
                                : Icons.location_off_outlined,
                            color: const Color(0xFF1D4ED8),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                appState.gpsPermissionGranted
                                    ? 'En Yakın Durak (GPS): ${nearestStop.name}'
                                    : 'GPS Konum İzni Kapalı',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                appState.gpsPermissionGranted
                                    ? '$nearestDist m (~${transit.walkingMinutes(nearestDist)} dk yürüme)'
                                        '${nearestBusToUserStop != null ? " • En yakın araç: ${nearestBusToUserStop.code} (${nearestBusToUserStop.etaTo(nearestStop.id)} dk)" : ""}'
                                    : 'Size en yakın durağı otomatik bulup otobüs analizini görmek için izin verin.',
                                style: const TextStyle(
                                  fontSize: 11.2,
                                  color: AppColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (appState.gpsPermissionGranted)
                          IconButton(
                            tooltip: 'Durak detayı',
                            icon: const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 16,
                              color: AppColors.navy,
                            ),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => StopDetailScreen(
                                    stop: nearestStop,
                                    appState: appState,
                                  ),
                                ),
                              );
                            },
                          )
                        else
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                            ),
                            onPressed: () => appState.setGpsPermission(true),
                            child: const Text(
                              'İzin Ver',
                              style: TextStyle(fontSize: 11.5),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // KAMPÜSE GİREN OTOBÜSLER (YEŞİL HAT)
                _DirectionAnalysisCard(
                  title: 'KAMPÜSE GİREN OTOBÜSLER (Yeşil Hat)',
                  headerColor: AppColors.entryGreen,
                  activeCount: entryBuses.length,
                  avgOccupancy: entryAvg,
                  gateLabel: '${gateIn.name} (${gateIn.code})',
                  primaryText: sortedForGateIn.isNotEmpty
                      ? 'En Yakın: ${sortedForGateIn.first.code} • ${sortedForGateIn.first.etaTo(gateIn.id)} dk (%${sortedForGateIn.first.occupancyPercent} ${sortedForGateIn.first.occupancyLabel})'
                      : 'Aktif giriş aracı bulunamadı.',
                  secondaryText: sortedForGateIn.length > 1
                      ? 'Sonraki Giren: ${sortedForGateIn[1].code} • ${sortedForGateIn[1].etaTo(gateIn.id)} dk (%${sortedForGateIn[1].occupancyPercent} ${sortedForGateIn[1].occupancyLabel})'
                      : 'Başka aktif giriş aracı yok.',
                  advice: entryAvg <= 40
                      ? 'Giriş yönü şu an rahat; ilk gelen araca binebilirsiniz.'
                      : 'Giriş yönünde orta/yoğunluk var; araçların doluluğunu kontrol edin.',
                  adviceBg: AppColors.entryGreenBg,
                  adviceFg: const Color(0xFF14532D),
                  onOpenGateDetail: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => StopDetailScreen(
                          stop: gateIn,
                          appState: appState,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                // KAMPÜSTEN ÇIKAN OTOBÜSLER (BORDO HAT)
                _DirectionAnalysisCard(
                  title: 'KAMPÜSTEN ÇIKAN OTOBÜSLER (Bordo Hat)',
                  headerColor: AppColors.exitMaroon,
                  activeCount: exitBuses.length,
                  avgOccupancy: exitAvg,
                  gateLabel: 'Kampüs Çıkış (C-09)',
                  primaryText: sortedForGateOut.isNotEmpty
                      ? 'En Yakın: ${sortedForGateOut.first.code} • ${sortedForGateOut.first.etaTo(gateOut.id)} dk (%${sortedForGateOut.first.occupancyPercent} ${sortedForGateOut.first.occupancyLabel})'
                      : 'Aktif çıkış aracı bulunamadı.',
                  secondaryText: sortedForGateOut.length > 1
                      ? 'Sonraki Çıkan: ${sortedForGateOut[1].code} • ${sortedForGateOut[1].etaTo(gateOut.id)} dk (%${sortedForGateOut[1].occupancyPercent} ${sortedForGateOut[1].occupancyLabel})'
                      : 'Başka aktif çıkış aracı yok.',
                  advice: sortedForGateOut.isNotEmpty &&
                          sortedForGateOut.first.occupancyPercent >= 76 &&
                          sortedForGateOut.length > 1
                      ? 'Öneri: ${sortedForGateOut.first.code} yoğun (%${sortedForGateOut.first.occupancyPercent}); ${(sortedForGateOut[1].etaTo(gateOut.id) - sortedForGateOut.first.etaTo(gateOut.id)).abs()} dk sonraki ${sortedForGateOut[1].code} daha rahat.'
                      : 'Çıkış yönünde ilk gelen araca rahatça binebilirsiniz.',
                  adviceBg: AppColors.occupancyMidBg,
                  adviceFg: const Color(0xFF92400E),
                  onOpenGateDetail: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => StopDetailScreen(
                          stop: gateOut,
                          appState: appState,
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                // Pik Saat Yoğunluk Özeti
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.insights_rounded,
                              size: 18,
                              color: AppColors.navy,
                            ),
                            SizedBox(width: 7),
                            Text(
                              'Pik Saat Yoğunluk Analizi (Simülasyon)',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const _PeakHourBar(
                          label: '08:00 – 09:30 (Kampüse Giriş)',
                          ratio: 0.85,
                          color: AppColors.occupancyHigh,
                        ),
                        const SizedBox(height: 7),
                        const _PeakHourBar(
                          label: '12:00 – 13:30 (Öğle / Yemekhane)',
                          ratio: 0.58,
                          color: AppColors.occupancyMid,
                        ),
                        const SizedBox(height: 7),
                        const _PeakHourBar(
                          label: '16:00 – 18:00 (Kampüsten Çıkış)',
                          ratio: 0.90,
                          color: AppColors.exitMaroon,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                // Kampüs içi tek fiziksel kart dolum noktası
                const Padding(
                  padding: EdgeInsets.only(left: 2, bottom: 6),
                  child: Text(
                    'Kampüs İçi Kart Para Yükleme Noktası',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                ),
                DolumInfoCard(
                  point: topUpPoint,
                  onShowOnMap: () => appState.focusStopOnMap(topUpPoint.stopId),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Giriş / Çıkış Analizi',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                ),
                Text(
                  'Kapı Yoğunluğu & Eğitim Kart Dolum Noktası',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
          body: buildBody(),
        );
      },
    );
  }
}

class _DirectionAnalysisCard extends StatelessWidget {
  final String title;
  final Color headerColor;
  final int activeCount;
  final int avgOccupancy;
  final String gateLabel;
  final String primaryText;
  final String secondaryText;
  final String advice;
  final Color adviceBg;
  final Color adviceFg;
  final VoidCallback onOpenGateDetail;

  const _DirectionAnalysisCard({
    required this.title,
    required this.headerColor,
    required this.activeCount,
    required this.avgOccupancy,
    required this.gateLabel,
    required this.primaryText,
    required this.secondaryText,
    required this.advice,
    required this.adviceBg,
    required this.adviceFg,
    required this.onOpenGateDetail,
  });

  @override
  Widget build(BuildContext context) {
    final occColor = AppColors.occupancyColor(avgOccupancy);
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: headerColor, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            color: headerColor,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 12.2,
                letterSpacing: 0.3,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Aktif Araç: $activeCount',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Ort. Doluluk: %$avgOccupancy',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12.5,
                        color: occColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '$gateLabel — $primaryText',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  secondaryText,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 9),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: avgOccupancy / 100.0,
                    minHeight: 8,
                    backgroundColor: const Color(0xFFE2E8F0),
                    valueColor: AlwaysStoppedAnimation<Color>(occColor),
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: adviceBg,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    advice,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: adviceFg,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onOpenGateDetail,
                    icon: const Icon(Icons.open_in_new_rounded, size: 16),
                    label: Text('$gateLabel Detayı'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PeakHourBar extends StatelessWidget {
  final String label;
  final double ratio;
  final Color color;

  const _PeakHourBar({
    required this.label,
    required this.ratio,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '%${(ratio * 100).round()}',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 7,
            backgroundColor: const Color(0xFFE2E8F0),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
