// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-harita-analiz
import 'package:flutter/material.dart';

import '../models/bus_stop.dart';
import '../models/bus_vehicle.dart';
import 'occupancy_badge.dart';

/// Bir otobüsün seçili durağa tahmini varış süresi ve doluluk kartı iskeleti.
class BusEtaCard extends StatelessWidget {
  final BusVehicle vehicle;
  final String stopId;
  final bool highlighted;

  const BusEtaCard({
    super.key,
    required this.vehicle,
    required this.stopId,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.directions_bus),
        title: Text('${vehicle.code} • ${vehicle.direction.shortLabel}'),
        subtitle: Text(vehicle.statusNote),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OccupancyBadge(percent: vehicle.occupancyPercent),
            const SizedBox(width: 8),
            Text(
              '${vehicle.etaTo(stopId)} dk',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}
