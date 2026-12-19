// Sahip: Zekeriya Hekimhan (@H4ckTack) — Branch: feat/zekeriya-harita-analiz
import 'package:flutter/material.dart';

import '../models/bus_stop.dart';
import '../models/bus_vehicle.dart';

/// NÖHÜ kampüs haritası (OpenStreetMap / flutter_map + şematik kroki) başlangıç iskeleti.
class CampusMapWidget extends StatelessWidget {
  final List<BusStop> stops;
  final List<BusVehicle> vehicles;
  final String selectedStopId;
  final ValueChanged<BusStop> onStopSelected;
  final bool showGpsUser;

  const CampusMapWidget({
    super.key,
    required this.stops,
    required this.vehicles,
    required this.selectedStopId,
    required this.onStopSelected,
    this.showGpsUser = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: Text(
            'CampusMapWidget iskeleti\n${stops.length} durak • ${vehicles.length} otobüs • GPS: ${showGpsUser ? "Açık" : "Kapalı"}',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
