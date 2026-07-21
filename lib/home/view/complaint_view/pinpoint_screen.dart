import 'dart:async';
import 'dart:convert';

import 'package:spazasure/home/controller/chatbot_notifier.dart';
import 'package:spazasure/home/controller/map_notifier.dart';
import 'package:spazasure/home/widgets/styled_place_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart' as gl;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:mapbox_autocomplete_place_search/mapbox_autocomplete_place_search.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mp;


String get _mapboxToken =>
    dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '';

class PinPointStoreLocationScreen extends ConsumerStatefulWidget {
  const PinPointStoreLocationScreen({super.key});

  @override
  ConsumerState<PinPointStoreLocationScreen> createState() =>
      _PinPointStoreLocationScreenState();
}

class _PinPointStoreLocationScreenState
    extends ConsumerState<PinPointStoreLocationScreen> {
  mp.MapboxMap? _mapController;
  StreamSubscription? _locationStream;

  // Store circles (visual reference only)

  // Pinned location
  mp.CircleAnnotationManager? _pinManager;
  mp.CircleAnnotation? _pinnedAnnotation;
  mp.Point? _pinnedPoint;
  String _pinnedAddress = '';
  bool _isReverseGeocoding = false;

  @override
  void dispose() {
    _locationStream?.cancel();
    super.dispose();
  }

  Future<void> _onMapCreated(mp.MapboxMap controller) async {
    _mapController = controller;

    await _moveCameraToCurrentLocation();

    controller.location.updateSettings(
      mp.LocationComponentSettings(enabled: true, pulsingEnabled: true),
    );

    // Separate manager for the user-placed pin
    _pinManager =
        await controller.annotations.createCircleAnnotationManager();

    await ref.read(mapNotifierProvider.notifier).fetchAllStores();
    final stores = ref.read(mapNotifierProvider.notifier).stores;

    final storeManager =
        await controller.annotations.createCircleAnnotationManager();

    for (final store in stores) {
      try {
        final parts = store.coordinates.split(',');
        if (parts.length != 2) continue;
        final double lng = double.parse(parts[0].trim());
        final double lat = double.parse(parts[1].trim());

        await storeManager.create(
          mp.CircleAnnotationOptions(
            geometry: mp.Point(coordinates: mp.Position(lng, lat)),
            circleRadius: 12.0,
            circleColor: 0xFF00C853,
            circleOpacity: 0.85,
            circleStrokeWidth: 2.0,
            circleStrokeColor: 0xFFFFFFFF,
          ),
        );
      } catch (e) {
        debugPrint('Bad coordinates for ${store.owner_name}: $e');
      }
    }
  }

  Future<void> _onMapLongTap(mp.MapContentGestureContext ctx) async {
    await _pinLocation(ctx.point);
  }

  Future<void> _pinLocation(mp.Point point, {String? address}) async {
    // Remove old pin
    if (_pinnedAnnotation != null) {
      await _pinManager?.delete(_pinnedAnnotation!);
      _pinnedAnnotation = null;
    }

    final annotation = await _pinManager?.create(
      mp.CircleAnnotationOptions(
        geometry: point,
        circleRadius: 14.0,
        circleColor: 0xFFFF3B30,
        circleOpacity: 1.0,
        circleStrokeWidth: 3.0,
        circleStrokeColor: 0xFFFFFFFF,
      ),
    );

    setState(() {
      _pinnedAnnotation = annotation;
      _pinnedPoint = point;
      _pinnedAddress = address ?? '';
      _isReverseGeocoding = address == null;
    });

    if (address == null) {
      await _reverseGeocode(point);
    }
  }

  Future<void> _reverseGeocode(mp.Point point) async {
    final lng = point.coordinates.lng;
    final lat = point.coordinates.lat;
    final fallback =
        '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
    try {
      final uri =
          Uri.parse('https://nominatim.openstreetmap.org/reverse').replace(
        queryParameters: {
          'lat': lat.toString(),
          'lon': lng.toString(),
          'format': 'json',
        },
      );
      final response = await http.get(
        uri,
        headers: {'User-Agent': 'Authentic8App/1.0'},
      );
      if (!mounted) { return; }
      final resolved = response.statusCode == 200
          ? ((jsonDecode(response.body)
                  as Map<String, dynamic>)['display_name'] as String? ??
              fallback)
          : fallback;
      setState(() {
        _pinnedAddress = resolved;
        _isReverseGeocoding = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _pinnedAddress = fallback;
          _isReverseGeocoding = false;
        });
      }
    }
  }

  void _confirmPinnedLocation() {
    if (_pinnedAddress.isEmpty) return;
    ref.read(complaintFormProvider).setLocation(_pinnedAddress);
    Navigator.of(context).pop();
  }

  Future<void> _moveCameraToCurrentLocation() async {
    try {
      bool serviceEnabled = await gl.Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      gl.LocationPermission perm = await gl.Geolocator.checkPermission();
      if (perm == gl.LocationPermission.denied) {
        perm = await gl.Geolocator.requestPermission();
      }
      if (perm == gl.LocationPermission.denied ||
          perm == gl.LocationPermission.deniedForever) { return; }

      final position = await gl.Geolocator.getCurrentPosition(
        locationSettings: const gl.LocationSettings(
            accuracy: gl.LocationAccuracy.high),
      );

      await _mapController?.setCamera(
        mp.CameraOptions(
          center: mp.Point(
            coordinates:
                mp.Position(position.longitude, position.latitude),
          ),
          zoom: 14.0,
        ),
      );
    } catch (e) {
      debugPrint('Could not get location: $e');
    }
  }

  Future<void> _flyTo(double lng, double lat) async {
    await _mapController?.flyTo(
      mp.CameraOptions(
        center: mp.Point(coordinates: mp.Position(lng, lat)),
        zoom: 15.0,
      ),
      mp.MapAnimationOptions(duration: 800),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Full-screen map with long-press to pin
          mp.MapWidget(
            onMapCreated: _onMapCreated,
            styleUri: mp.MapboxStyles.DARK,
            onLongTapListener: _onMapLongTap,
          ),

          // Top bar: back + search
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StyledPlaceSearchField(
                      accessToken: _mapboxToken,
                      hintText: 'Search for a place or store',
                      verifyLocation: (lat, lng) async {
                        final stores =
                            ref.read(mapNotifierProvider.notifier).stores;
                        return stores.any((s) {
                          final parts = s.coordinates.split(',');
                          if (parts.length != 2) return false;
                          final sLng =
                              double.tryParse(parts[0].trim()) ?? 0;
                          final sLat =
                              double.tryParse(parts[1].trim()) ?? 0;
                          return (sLat - lat).abs() < 0.002 &&
                              (sLng - lng).abs() < 0.002;
                        });
                      },
                      onPlaceSelected: (Place place) {
                        final lng = place.longitude;
                        final lat = place.latitude;
                        if (lng != null && lat != null) {
                          _flyTo(lng, lat);
                          _pinLocation(
                            mp.Point(
                                coordinates: mp.Position(lng, lat)),
                            address: place.placeName,
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom bar Ã¢â‚¬â€ hint or confirm
          Positioned(
            bottom: 32,
            left: 16,
            right: 16,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _pinnedPoint == null
                  ? _HintBar(key: const ValueKey('hint'))
                  : _ConfirmBar(
                      key: const ValueKey('confirm'),
                      address: _pinnedAddress,
                      isLoading: _isReverseGeocoding,
                      onConfirm: _confirmPinnedLocation,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// Ã¢â€â‚¬Ã¢â€â‚¬ Hint bar Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬
class _HintBar extends StatelessWidget {
  const _HintBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: const Row(
        children: [
          Icon(Icons.touch_app_outlined, size: 18, color: Colors.grey),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Hold anywhere on the map to pin a location',
              style: TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

// Ã¢â€â‚¬Ã¢â€â‚¬ Confirm bar Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬Ã¢â€â‚¬
class _ConfirmBar extends StatelessWidget {
  final String address;
  final bool isLoading;
  final VoidCallback onConfirm;

  const _ConfirmBar({
    super.key,
    required this.address,
    required this.isLoading,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, size: 18, color: Color(0xFFFF3B30)),
              const SizedBox(width: 8),
              Expanded(
                child: isLoading
                    ? const Text('Getting addressÃ¢â‚¬Â¦',
                        style: TextStyle(fontSize: 13, color: Colors.grey))
                    : Text(
                        address,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black87),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: isLoading ? null : onConfirm,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                disabledBackgroundColor: Colors.grey[300],
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Confirm location',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
