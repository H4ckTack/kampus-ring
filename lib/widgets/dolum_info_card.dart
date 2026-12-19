// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-duraklar-favoriler
import 'package:flutter/material.dart';

import '../models/topup_point.dart';
import '../theme/app_theme.dart';

/// Tek fiziksel kart dolum noktası (Eğitim Fakültesi) bilgi kartı.
class DolumInfoCard extends StatelessWidget {
  final TopUpPoint point;
  final VoidCallback onShowOnMap;

  /// Kullanıcının bulunduğu duraktan dolum noktasına yürüme mesafesi (isteğe bağlı).
  final int? distanceMeters;

  const DolumInfoCard({
    super.key,
    required this.point,
    required this.onShowOnMap,
    this.distanceMeters,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? Colors.white70 : AppColors.mutedText;
    final purpleBg = isDark
        ? AppColors.dolumPurple.withValues(alpha: 0.22)
        : AppColors.dolumPurpleBg;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: purpleBg,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.dolumPurple,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.credit_card,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'KAMPÜSTEKİ TEK DOLUM NOKTASI',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isDark
                              ? const Color(0xFFC4B5FD)
                              : AppColors.dolumPurple,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        point.name,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.place_outlined,
                  text: point.locationNote,
                  color: muted,
                ),
                _InfoRow(
                  icon: Icons.phone_iphone,
                  text: point.digitalAlternative,
                  color: muted,
                ),
                _InfoRow(
                  icon: Icons.schedule,
                  text: point.hoursNote,
                  color: muted,
                ),
                if (distanceMeters != null)
                  _InfoRow(
                    icon: Icons.directions_walk,
                    text: 'Yaklaşık $distanceMeters m yürüme mesafesi',
                    color: muted,
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.dolumPurple,
                  foregroundColor: Colors.white,
                ),
                onPressed: onShowOnMap,
                icon: const Icon(Icons.map_outlined, size: 18),
                label: const Text('Haritada Göster'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;

  const _InfoRow({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: color,
                    height: 1.3,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
