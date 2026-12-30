// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-harita-analiz
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/app_state.dart';
import '../data/mock_data.dart';
import '../models/bus_stop.dart';
import '../providers/transit_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/bus_eta_card.dart';

/// 5. Durak Detay & Tüm Otobüs Tahminleri Ekranı.
class StopDetailScreen extends StatelessWidget {
  final BusStop stop;
  final AppState appState;

  const StopDetailScreen({
    super.key,
    required this.stop,
    required this.appState,
  });

  Future<void> _openQuickNoteModal(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final timeCtrl = TextEditingController(text: '16:15');
    final noteCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            4,
            18,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Zamanlama Notu Ekle',
                  style: Theme.of(ctx)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  '${stop.code} • ${stop.name}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.mutedText,
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: timeCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Hedef Biniş Saati (örn. 08:15)',
                    prefixIcon: Icon(Icons.access_time_rounded),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Lütfen bir saat girin.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: noteCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notunuz',
                    hintText: 'Örn. 102 yoğunsa sonraki 103 aracını bekle.',
                    prefixIcon: Icon(Icons.edit_note_rounded),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().length < 5) {
                      return 'Lütfen en az 5 karakterlik bir not yazın.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      appState.addNote(
                        stopId: stop.id,
                        targetTime: timeCtrl.text.trim(),
                        note: noteCtrl.text.trim(),
                      );
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Zamanlama notu kaydedildi.'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    child: const Text(
                      'Notu Kaydet',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    timeCtrl.dispose();
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AppState, TransitProvider>(
      builder: (context, appState, transit, _) {
        final sortedBuses = transit.busesSortedForStop(stop.id);
        final nearestBus = sortedBuses.isNotEmpty ? sortedBuses.first : null;
        final otherBuses =
            sortedBuses.length > 1 ? sortedBuses.skip(1).toList() : const [];
        final isFav = appState.isFavorite(stop.id);
        final distFromUser = transit.distanceMetersFromUser(stop);
        final stopNotes =
            appState.notes.where((n) => n.stopId == stop.id).toList();
        final weather = transit.weather;
        final dirColor = stop.direction == StopDirection.entry
            ? AppColors.entryGreen
            : stop.direction == StopDirection.exit
                ? AppColors.exitMaroon
                : AppColors.navy;

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stop.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Durak ${stop.code} • ${stop.direction.label}',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: isFav ? 'Favoriden çıkar' : 'Favoriye ekle',
                icon: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFav ? const Color(0xFFFCA5A5) : Colors.white,
                ),
                onPressed: () => appState.toggleFavorite(stop.id),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () => transit.loadAll(isRefresh: true),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
              children: [
                // Durak bilgi & konum kartı
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: dirColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${stop.code} • ${stop.direction.label}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: dirColor,
                                ),
                              ),
                            ),
                            const Spacer(),
                            Text(
                              weather != null
                                  ? '${weather.shortTempText} ${weather.conditionText}'
                                  : 'Hava durumu alınıyor...',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.teal,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(stop.subtitle, style: const TextStyle(fontSize: 13)),
                        const SizedBox(height: 6),
                        Text(
                          'Konum: ${stop.lat.toStringAsFixed(5)}° K, ${stop.lng.toStringAsFixed(5)}° D'
                          '${appState.gpsPermissionGranted ? " • Sizden $distFromUser m (~${transit.walkingMinutes(distFromUser)} dk)" : ""}',
                          style: const TextStyle(
                            fontSize: 11.2,
                            color: AppColors.mutedText,
                          ),
                        ),
                        if (weather != null &&
                            weather.hourlyForecast.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Text(
                            'Saatlik Tahmin (Open-Meteo • Rüzgâr ${weather.windSpeedKmh.round()} km/s)',
                            style: const TextStyle(
                              fontSize: 10.8,
                              fontWeight: FontWeight.w700,
                              color: AppColors.mutedText,
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: 54,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: weather.hourlyForecast.length,
                              itemBuilder: (context, idx) {
                                final h = weather.hourlyForecast[idx];
                                return Container(
                                  margin: const EdgeInsets.only(right: 6),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.teal.withValues(alpha: 0.08),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color:
                                          AppColors.teal.withValues(alpha: 0.25),
                                    ),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        h.timeLabel,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: AppColors.mutedText,
                                        ),
                                      ),
                                      Text(
                                        '${h.temperatureC.round()}°C',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.teal,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () {
                            appState.focusStopOnMap(
                              transit.topUpPoint?.stopId ??
                                  MockData.educationTopUpPoint.stopId,
                            );
                            Navigator.of(context).pop();
                          },
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.dolumPurpleBg,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.credit_card_rounded,
                                  size: 17,
                                  color: AppColors.dolumPurple,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    stop.hasTopUpPoint
                                        ? 'Bu durakta fiziksel Kart Dolum Noktası bulunur.'
                                        : 'Tek Dolum Noktası: Eğitim Fak. (C-05 • ~${stop.distanceToTopUpMeters} m)',
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.dolumPurple,
                                    ),
                                  ),
                                ),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 12,
                                  color: AppColors.dolumPurple,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                if (nearestBus != null) ...[
                  // En yakın otobüs vurgulu kart
                  BusEtaCard(
                    vehicle: nearestBus,
                    stopId: stop.id,
                    highlighted: true,
                  ),
                  const SizedBox(height: 16),
                ] else
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Bu durak için aktif otobüs verisi bulunamadı.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.mutedText),
                    ),
                  ),

              // Diğer tüm otobüslerin tahmini varış süreleri
              Row(
                children: [
                  const Text(
                    'Diğer Tüm Otobüslerin Tahmini Varış Süreleri',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  Text(
                    '${otherBuses.length} araç',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.mutedText,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...otherBuses.map(
                (bus) => BusEtaCard(vehicle: bus, stopId: stop.id),
              ),

              const SizedBox(height: 6),

              // Doluluk renk açıklaması
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: AppColors.navy.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    children: [
                      Text(
                        'Doluluk Rehberi:  ',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      _GuideDot(
                        color: AppColors.occupancyLow,
                        text: '%0–40 Rahat',
                      ),
                      SizedBox(width: 10),
                      _GuideDot(
                        color: AppColors.occupancyMid,
                        text: '%41–75 Orta',
                      ),
                      SizedBox(width: 10),
                      _GuideDot(
                        color: AppColors.occupancyHigh,
                        text: '%76–100 Yoğun',
                      ),
                    ],
                  ),
                ),
              ),

              // Kayıtlı zamanlama notları
              if (stopNotes.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Bu Durak İçin Zamanlama Notlarınız',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                ...stopNotes.map(
                  (n) => Card(
                    margin: const EdgeInsets.only(bottom: 7),
                    child: ListTile(
                      leading: const Icon(
                        Icons.alarm_rounded,
                        color: AppColors.occupancyMid,
                      ),
                      title: Text(
                        n.note,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text('Hedef saat: ${n.targetTime}'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () => appState.deleteNote(n.id),
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // Alt aksiyon butonları
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.teal,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        appState.focusStopOnMap(stop.id);
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(Icons.map_rounded, size: 18),
                      label: const Text(
                        'Haritada Göster',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.dolumPurple,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => _openQuickNoteModal(context),
                      icon: const Icon(Icons.add_alarm_rounded, size: 18),
                      label: const Text(
                        'Not Ekle',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
            ),
          ),
        );
      },
    );
  }
}

class _GuideDot extends StatelessWidget {
  final Color color;
  final String text;

  const _GuideDot({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}
