import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/journey_progress.dart';
import '../providers/providers.dart';
import '../services/location_service.dart';

class RealMapScreen extends ConsumerStatefulWidget {
  const RealMapScreen({super.key});

  @override
  ConsumerState<RealMapScreen> createState() => _RealMapScreenState();
}

class _RealMapScreenState extends ConsumerState<RealMapScreen> {
  final _mapController = MapController();
  final List<LatLng> _trail = [];
  LatLng? _currentPosition;
  bool _centeredOnUser = false;

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(progressProvider);
    final permAsync = ref.watch(locationPermissionProvider);

    // Subscribe to GPS stream and feed positions into progress engine
    ref.listen<AsyncValue<Position>>(positionStreamProvider, (_, next) {
      next.whenData((position) {
        final ll = LatLng(position.latitude, position.longitude);
        setState(() {
          _currentPosition = ll;
          _trail.add(ll);
        });
        if (!_centeredOnUser) {
          _mapController.move(ll, 16);
          _centeredOnUser = true;
        }
        if (progress.isTracking) {
          ref.read(progressProvider.notifier).updatePosition(position);
        }
      });
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        title: const Text(
          'Real Map',
          style: TextStyle(
              color: Color(0xFFC9A84C),
              fontWeight: FontWeight.bold,
              fontSize: 16),
        ),
        actions: [
          if (_trail.length > 1)
            IconButton(
              icon: const Icon(Icons.my_location, color: Color(0xFFC9A84C)),
              onPressed: _centerOnUser,
              tooltip: 'Center on me',
            ),
        ],
      ),
      body: permAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: Color(0xFFC9A84C)),
        ),
        error: (e, _) => _PermissionDeniedView(
          onRetry: () =>
              ref.invalidate(locationPermissionProvider),
        ),
        data: (permission) {
          if (!LocationService.hasPermission(permission)) {
            return _PermissionDeniedView(
              onRetry: () =>
                  ref.invalidate(locationPermissionProvider),
            );
          }
          return _buildMap(progress);
        },
      ),
    );
  }

  Widget _buildMap(JourneyProgress progress) {
    final defaultCenter = const LatLng(51.505, -0.09);

    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _currentPosition ?? defaultCenter,
            initialZoom: 16,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.wander_quest',
            ),
            if (_trail.length > 1)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _trail,
                    color: const Color(0xFFC9A84C),
                    strokeWidth: 4,
                  ),
                ],
              ),
            if (_currentPosition != null)
              MarkerLayer(
                markers: [
                  Marker(
                    point: _currentPosition!,
                    width: 44,
                    height: 44,
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFC9A84C).withOpacity(0.2),
                        border: Border.all(
                            color: const Color(0xFFC9A84C), width: 2),
                      ),
                      child: const Icon(
                        Icons.navigation,
                        color: Color(0xFFC9A84C),
                        size: 22,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),

        // Stats overlay (top-left)
        Positioned(
          top: 12,
          left: 12,
          child: _StatsOverlay(progress: progress),
        ),

        // Track button (bottom-right)
        Positioned(
          bottom: 20,
          right: 16,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (progress.isTracking && _currentPosition != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: FloatingActionButton.small(
                    heroTag: 'center',
                    backgroundColor: const Color(0xFF16213E),
                    onPressed: _centerOnUser,
                    child: const Icon(Icons.my_location,
                        color: Color(0xFFC9A84C)),
                  ),
                ),
              FloatingActionButton.extended(
                heroTag: 'track',
                backgroundColor: progress.isTracking
                    ? Colors.red.shade700
                    : const Color(0xFFC9A84C),
                foregroundColor: progress.isTracking
                    ? Colors.white
                    : Colors.black,
                onPressed: () =>
                    ref.read(progressProvider.notifier).toggleTracking(),
                icon: Icon(
                    progress.isTracking ? Icons.stop : Icons.play_arrow),
                label: Text(
                  progress.isTracking ? 'Stop' : 'Start',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _centerOnUser() {
    if (_currentPosition != null) {
      _mapController.move(_currentPosition!, _mapController.camera.zoom);
    }
  }
}

// ──────────────────────────────────────────────────────────────────────────────

class _StatsOverlay extends StatelessWidget {
  final JourneyProgress progress;
  const _StatsOverlay({required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xCC0D0D1A),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFC9A84C).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                progress.isTracking ? Icons.fiber_manual_record : Icons.circle_outlined,
                size: 10,
                color: progress.isTracking ? Colors.greenAccent : Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(
                progress.isTracking ? 'TRACKING' : 'IDLE',
                style: TextStyle(
                  color: progress.isTracking ? Colors.greenAccent : Colors.grey,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${(progress.totalDistanceKm * 1000).round()} m walked',
            style: const TextStyle(
              color: Color(0xFFC9A84C),
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _PermissionDeniedView extends StatelessWidget {
  final VoidCallback onRetry;
  const _PermissionDeniedView({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off, color: Color(0xFFC9A84C), size: 64),
            const SizedBox(height: 20),
            const Text(
              'Location Permission Required',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFFE8DCC8),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'WanderQuest needs location access to track your journey and show your position on the map.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF9E9E9E), height: 1.5),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC9A84C),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
              ),
              icon: const Icon(Icons.location_on),
              label: const Text('Grant Permission',
                  style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
