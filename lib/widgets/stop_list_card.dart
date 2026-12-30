// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-duraklar-favoriler
import 'package:flutter/material.dart';

import '../models/bus_stop.dart';
import '../models/bus_vehicle.dart';
import '../theme/app_theme.dart';
import 'occupancy_badge.dart';

/// Durak listeleme kartı: kod rozeti, yön/dolum etiketleri ve en yakın aracın varış süresi.
class StopListCard extends StatelessWidget {
  final BusStop stop;
  final VoidCallback onTap;

  /// Durağa en yakın araç; canlı veri yoksa `null` bırakılır ve ETA gizlenir.
  final BusVehicle? nearestVehicle;

  /// Verilirse sağ üstte favori kalp butonu gösterilir.
  final bool? isFavorite;
  final VoidCallback? onFavoriteToggle;

  /// Varsayılan durak ise küçük bir "Varsayılan" etiketi gösterilir.
  final bool isDefault;

  const StopListCard({
    super.key,
    required this.stop,
    required this.onTap,
    this.nearestVehicle,
    this.isFavorite,
    this.onFavoriteToggle,
    this.isDefault = false,
  });

  /// Durağın yönüne göre vurgu rengi (dolum noktası her zaman mor).
  static Color accentFor(BusStop stop) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? Colors.white70 : AppColors.mutedText;
    final accent = accentFor(stop);
    final directionColor = switch (stop.direction) {
      StopDirection.entry => AppColors.entryGreen,
      StopDirection.exit => AppColors.exitMaroon,
      StopDirection.hub => isDark ? const Color(0xFF93C5FD) : AppColors.navy,
    };

    final nearest = nearestVehicle;
    final eta = nearest?.etaTo(stop.id);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 5, color: accent),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
                  child: Row(
                    children: [
                      _CodeBadge(
                        code: stop.code,
                        color: accent,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              stop.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              stop.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: muted,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                _Tag(
                                  label: stop.direction.shortLabel,
                                  color: directionColor,
                                  isDark: isDark,
                                ),
                                if (stop.hasTopUpPoint)
                                  _Tag(
                                    label: 'Dolum',
                                    icon: Icons.credit_card,
                                    color: AppColors.dolumPurple,
                                    isDark: isDark,
                                  ),
                                if (nearest != null)
                                  OccupancyBadge(
                                    percent: nearest.occupancyPercent,
                                    compact: true,
                                  ),
                                if (isDefault)
                                  _Tag(
                                    label: 'Varsayılan',
                                    icon: Icons.star,
                                    color: AppColors.teal,
                                    isDark: isDark,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (eta != null && nearest != null)
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$eta',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: AppColors.occupancyColor(
                                  nearest.occupancyPercent,
                                ),
                                height: 1,
                              ),
                            ),
                            Text(
                              'dk',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: muted,
                              ),
                            ),
                          ],
                        ),
                      if (isFavorite != null && onFavoriteToggle != null)
                        IconButton(
                          tooltip: isFavorite!
                              ? 'Favoriden çıkar'
                              : 'Favoriye ekle',
                          onPressed: onFavoriteToggle,
                          icon: Icon(
                            isFavorite!
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: isFavorite! ? AppColors.exitMaroon : muted,
                          ),
                        )
                      else
                        Icon(Icons.chevron_right, color: muted),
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

class _CodeBadge extends StatelessWidget {
  final String code;
  final Color color;
  final bool isDark;

  const _CodeBadge({
    required this.code,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 52,
      height: 52,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.28 : 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        code,
        style: TextStyle(
          color: isDark ? Colors.white : color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final Color color;
  final bool isDark;
  final IconData? icon;

  const _Tag({
    required this.label,
    required this.color,
    required this.isDark,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final fg = isDark ? Colors.white : color;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.35 : 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 11, color: fg),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
