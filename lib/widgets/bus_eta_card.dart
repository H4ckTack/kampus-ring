// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-harita-analiz
import 'package:flutter/material.dart';

import '../models/bus_stop.dart';
import '../models/bus_vehicle.dart';
import '../theme/app_theme.dart';
import 'occupancy_badge.dart';

/// Bir otobüsün seçili durağa tahmini varış süresi ve doluluk kartı.
class BusEtaCard extends StatelessWidget {
  final BusVehicle vehicle;
  final String stopId;
  final bool highlighted;
  final VoidCallback? onTap;

  const BusEtaCard({
    super.key,
    required this.vehicle,
    required this.stopId,
    this.highlighted = false,
    this.onTap,
  });

  Color get _directionColor {
    switch (vehicle.direction) {
      case StopDirection.entry:
        return AppColors.entryGreen;
      case StopDirection.exit:
        return AppColors.exitMaroon;
      case StopDirection.hub:
        return AppColors.navy;
    }
  }

  @override
  Widget build(BuildContext context) {
    final eta = vehicle.etaTo(stopId);
    final occColor = AppColors.occupancyColor(vehicle.occupancyPercent);

    if (highlighted) {
      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Ink(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.navy, Color(0xFF0F2442)],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: 0.25),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(15),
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
                          color: const Color(0xFF14B8A6).withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'EN YAKIN OTOBÜS',
                          style: TextStyle(
                            color: Color(0xFF99F6E4),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _directionColor.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          vehicle.direction.shortLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              vehicle.code,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Doluluk: %${vehicle.occupancyPercent} (${vehicle.occupancyLabel})',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '$eta dk',
                            style: TextStyle(
                              color: vehicle.occupancyPercent > 75
                                  ? const Color(0xFFFCA5A5)
                                  : const Color(0xFF86EFAC),
                              fontSize: 29,
                              fontWeight: FontWeight.w900,
                              height: 1.0,
                            ),
                          ),
                          Text(
                            'tahmini varış',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.72),
                              fontSize: 10.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: vehicle.occupancyPercent / 100.0,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        vehicle.occupancyPercent > 75
                            ? const Color(0xFFF87171)
                            : vehicle.occupancyPercent > 40
                                ? const Color(0xFFFBBF24)
                                : const Color(0xFF4ADE80),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.my_location_rounded,
                        size: 13,
                        color: Color(0xFFCBD5E1),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          vehicle.statusNote,
                          style: const TextStyle(
                            color: Color(0xFFCBD5E1),
                            fontSize: 11.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    vehicle.occupancyAdvice,
                    style: const TextStyle(
                      color: Color(0xFF99F6E4),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      margin: const EdgeInsets.only(bottom: 9),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 5, color: _directionColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: _directionColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(9),
                            ),
                            child: Icon(
                              Icons.directions_bus_rounded,
                              size: 18,
                              color: _directionColor,
                            ),
                          ),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      vehicle.code,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 14.5,
                                      ),
                                    ),
                                    const SizedBox(width: 7),
                                    OccupancyBadge(
                                      percent: vehicle.occupancyPercent,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  vehicle.direction.label,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: _directionColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '$eta dk',
                                style: TextStyle(
                                  color: occColor,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 19,
                                  height: 1.0,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'tahmini',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isDark
                                      ? Colors.white60
                                      : AppColors.mutedText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: vehicle.occupancyPercent / 100.0,
                          minHeight: 6,
                          backgroundColor: isDark
                              ? Colors.white12
                              : const Color(0xFFE2E8F0),
                          valueColor: AlwaysStoppedAnimation<Color>(occColor),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        vehicle.statusNote,
                        style: TextStyle(
                          fontSize: 11.2,
                          color: isDark ? Colors.white70 : AppColors.mutedText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
