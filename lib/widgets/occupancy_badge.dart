// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-harita-analiz
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Doluluk oranı rozeti (%0–40 Rahat, %41–75 Orta, %76–100 Yoğun).
class OccupancyBadge extends StatelessWidget {
  final int percent;

  const OccupancyBadge({super.key, required this.percent});

  String get _label {
    if (percent <= 40) return 'Rahat';
    if (percent <= 75) return 'Orta';
    return 'Yoğun';
  }

  @override
  Widget build(BuildContext context) {
    final fg = AppColors.occupancyColor(percent);
    final bg = AppColors.occupancyBgColor(percent);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '%$percent $_label',
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
