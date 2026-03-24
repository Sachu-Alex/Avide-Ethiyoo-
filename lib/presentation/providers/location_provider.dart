import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../../core/constants/app_constants.dart';

// Current device location
final currentLocationProvider = FutureProvider<LatLng?>((ref) async {
  final permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied ||
      permission == LocationPermission.deniedForever) {
    return null;
  }
  try {
    final pos = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
    );
    return LatLng(pos.latitude, pos.longitude);
  } catch (_) {
    return null;
  }
});

// Geocoding search results
class GeocodingResult {
  final String displayName;
  final LatLng position;

  const GeocodingResult({required this.displayName, required this.position});
}

class GeocodingNotifier extends AsyncNotifier<List<GeocodingResult>> {
  @override
  Future<List<GeocodingResult>> build() async => [];

  Future<void> search(String query) async {
    if (query.trim().length < 3) {
      state = const AsyncValue.data([]);
      return;
    }

    state = const AsyncValue.loading();

    try {
      final uri = Uri.parse(
        '${AppConstants.nominatimBaseUrl}?q=${Uri.encodeComponent(query)}&format=json&limit=5',
      );
      final response = await http.get(uri, headers: {
        'User-Agent': AppConstants.nominatimUserAgent,
      });

      if (response.statusCode != 200) {
        state = const AsyncValue.data([]);
        return;
      }

      final list = jsonDecode(response.body) as List<dynamic>;
      final results = list.map((item) {
        final m = item as Map<String, dynamic>;
        return GeocodingResult(
          displayName: m['display_name'] as String,
          position: LatLng(
            double.parse(m['lat'] as String),
            double.parse(m['lon'] as String),
          ),
        );
      }).toList();

      state = AsyncValue.data(results);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void clear() => state = const AsyncValue.data([]);
}

final geocodingProvider =
    AsyncNotifierProvider<GeocodingNotifier, List<GeocodingResult>>(
  GeocodingNotifier.new,
);
