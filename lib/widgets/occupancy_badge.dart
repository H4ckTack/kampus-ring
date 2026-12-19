// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-harita-analiz
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Doluluk oranı rozeti (%0–40 Rahat, %41–75 Orta, %76–100 Yoğun).
class OccupancyBadge extends StatelessWidget {
  final int percent;
  final bool compact;

  const OccupancyBadge({
    super.key,
    required this.percent,
    this.compact = false,
  });

  String get _label {
    if (percent <= 40) return 'Rahat';
    if (percent <= 75) return 'Orta';
    return 'Yoğun';
  }

  IconData get _icon {
    if (percent <= 40) return Icons.event_seat_rounded;
    if (percent <= 75) return Icons.groups_rounded;
    return Icons.warning_amber_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = AppColors.occupancyColor(percent);
    final bg = isDark
        ? fg.withValues(alpha: 0.22)
        : AppColors.occupancyBgColor(percent);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 7 : 9,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: fg.withValues(alpha: isDark ? 0.55 : 0.25),
          width: 0.8,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_icon, size: compact ? 12 : 14, color: fg),
          const SizedBox(width: 4),
          Text(
            compact ? '%$percent' : '%$percent • $_label',
            style: TextStyle(
              color: fg,
              fontSize: compact ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
