import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapPickerWidget extends StatefulWidget {
  final LatLng initialCenter;
  final LatLng? selectedPosition;
  final double radius;
  final ValueChanged<LatLng> onPositionSelected;

  const MapPickerWidget({
    super.key,
    required this.initialCenter,
    required this.selectedPosition,
    required this.radius,
    required this.onPositionSelected,
  });

  @override
  State<MapPickerWidget> createState() => _MapPickerWidgetState();
}

class _MapPickerWidgetState extends State<MapPickerWidget> {
  late final MapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
  }

  @override
  void didUpdateWidget(MapPickerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedPosition != null &&
        widget.selectedPosition != oldWidget.selectedPosition) {
      _mapController.move(widget.selectedPosition!, 15);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final selected = widget.selectedPosition;

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.initialCenter,
              initialZoom: 13,
              onTap: (_, point) => widget.onPositionSelected(point),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.apps.avide_ethiyo',
              ),
              if (selected != null) ...[
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: selected,
                      radius: widget.radius,
                      useRadiusInMeter: true,
                      color: colorScheme.primary.withAlpha(40),
                      borderColor: colorScheme.primary,
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: selected,
                      width: 40,
                      height: 40,
                      child: Icon(
                        Icons.location_on,
                        color: colorScheme.primary,
                        size: 40,
                        shadows: const [
                          Shadow(blurRadius: 4, offset: Offset(0, 2))
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
          Positioned(
            bottom: 8,
            right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(220),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '© OpenStreetMap',
                style: TextStyle(fontSize: 10, color: Colors.black54),
              ),
            ),
          ),
          if (selected == null)
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withAlpha(160),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Tap the map to place a pin',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
