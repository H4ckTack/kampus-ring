// Sahip: Ertuğrul Sarı (@Rainbow23ss) — Branch: feat/ertugrul-duraklar-favoriler
import 'package:flutter/material.dart';

import '../models/topup_point.dart';
import '../theme/app_theme.dart';

/// Tek fiziksel kart dolum noktası (Eğitim Fakültesi) bilgi kartı iskeleti.
class DolumInfoCard extends StatelessWidget {
  final TopUpPoint point;
  final VoidCallback onShowOnMap;

  const DolumInfoCard({
    super.key,
    required this.point,
    required this.onShowOnMap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              point.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.dolumPurple,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 6),
            Text(point.locationNote),
            const SizedBox(height: 4),
            Text(point.digitalAlternative),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: onShowOnMap,
              icon: const Icon(Icons.map_outlined),
              label: const Text('Haritada Göster'),
            ),
          ],
        ),
      ),
    );
  }
}
