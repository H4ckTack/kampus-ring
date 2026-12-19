// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-duraklar-favoriler
import 'package:flutter/material.dart';

import '../data/mock_data.dart';
import '../models/bus_stop.dart';
import '../theme/app_theme.dart';

/// Durak listeleme kartı başlangıç iskeleti.
class StopListCard extends StatelessWidget {
  final BusStop stop;
  final VoidCallback onTap;

  const StopListCard({
    super.key,
    required this.stop,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final sorted = MockData.busesSortedForStop(stop.id);
    final nearest = sorted.first;
    final accent = stop.hasTopUpPoint
        ? AppColors.dolumPurple
        : stop.direction == StopDirection.entry
            ? AppColors.entryGreen
            : stop.direction == StopDirection.exit
                ? AppColors.exitMaroon
                : AppColors.navy;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: accent.withValues(alpha: 0.14),
          child: Text(
            stop.code,
            style: TextStyle(
              color: accent,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(stop.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${stop.direction.label} • ${stop.subtitle}'),
        trailing: Text(
          '${nearest.etaTo(stop.id)} dk',
          style: TextStyle(
            color: AppColors.occupancyColor(nearest.occupancyPercent),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
