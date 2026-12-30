// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-asama2-arama-provider
import 'package:flutter/material.dart';

import '../providers/transit_provider.dart';
import '../theme/app_theme.dart';

/// Ekran içeriğini gizlemeden canlı veri durumunu bildiren küçük şerit.
///
/// Veri yükleniyorsa bilgi, son istek hata verdiyse uyarı + "Yenile" gösterir;
/// her şey yolundaysa yer kaplamaz.
class TransitStatusBanner extends StatelessWidget {
  final TransitProvider transit;
  final EdgeInsetsGeometry margin;

  const TransitStatusBanner({
    super.key,
    required this.transit,
    this.margin = const EdgeInsets.fromLTRB(16, 4, 16, 8),
  });

  @override
  Widget build(BuildContext context) {
    final error = transit.errorMessage;
    final isLoading =
        !transit.hasData &&
        (transit.status == LoadStatus.initial ||
            transit.status == LoadStatus.loading);
    if (error == null && !isLoading) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = error != null ? AppColors.occupancyMid : AppColors.teal;

    return Container(
      margin: margin,
      padding: const EdgeInsets.fromLTRB(12, 4, 4, 4),
      constraints: const BoxConstraints(minHeight: 44),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.24 : 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          if (error != null)
            Icon(Icons.cloud_off, size: 18, color: color)
          else
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2, color: color),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              error ?? 'Canlı otobüs verileri yükleniyor...',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (error != null)
            TextButton(
              // Eldeki veri varsa ekranda kalsın diye yenileme olarak çağrılır.
              onPressed: transit.isRefreshing
                  ? null
                  : () => transit.loadAll(isRefresh: true),
              child: const Text('Yenile'),
            ),
        ],
      ),
    );
  }
}
