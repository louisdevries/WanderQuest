import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../data/journey_data.dart';
import '../data/random_events_data.dart';
import '../models/journey.dart';
import '../models/journey_progress.dart';
import '../models/random_event.dart';
import '../services/location_service.dart';
import '../services/storage_service.dart';

final locationServiceProvider =
    Provider<LocationService>((_) => LocationService());

final storageServiceProvider =
    Provider<StorageService>((_) => StorageService());

final journeyProvider = Provider<Journey>((_) => roadToElyndor);

final locationPermissionProvider =
    FutureProvider<LocationPermission>((ref) async {
  return ref.read(locationServiceProvider).checkAndRequestPermission();
});

// Always-on position stream; ProgressNotifier decides whether to accumulate.
final positionStreamProvider = StreamProvider<Position>((ref) {
  return ref.read(locationServiceProvider).positionStream;
});

// ──────────────────────────────────────────────────────────────────────────────
// Progress state
// ──────────────────────────────────────────────────────────────────────────────

final progressProvider =
    NotifierProvider<ProgressNotifier, JourneyProgress>(ProgressNotifier.new);

class ProgressNotifier extends Notifier<JourneyProgress> {
  Position? _lastPosition;
  final List<int> _pendingMilestones = [];
  final List<RandomEvent> _pendingEvents = [];
  final _rng = Random();

  // Accumulates km since the last random event fired.
  double _distanceSinceLastEvent = 0.0;
  // Next threshold (km) at which to fire an event — randomised each time.
  double _nextEventThresholdKm = 0.0;

  @override
  JourneyProgress build() {
    final journey = ref.read(journeyProvider);
    _loadSaved(journey.id);
    _resetEventThreshold();
    return JourneyProgress.initial(journey.id);
  }

  void _resetEventThreshold() {
    // Fire events roughly every 1.0–2.0 km.
    _nextEventThresholdKm = 1.0 + _rng.nextDouble() * 1.0;
  }

  Future<void> _loadSaved(String journeyId) async {
    final saved = await ref.read(storageServiceProvider).loadProgress();
    if (saved != null && saved.journeyId == journeyId) {
      state = saved;
    }
  }

  void updatePosition(Position position) {
    if (_lastPosition == null) {
      _lastPosition = position;
      return;
    }

    final distanceM = LocationService.distanceBetweenMeters(
      _lastPosition!.latitude,
      _lastPosition!.longitude,
      position.latitude,
      position.longitude,
    );

    if (distanceM < 3) return; // ignore GPS jitter

    _lastPosition = position;
    _applyDistance(distanceM / 1000.0);
  }

  Future<void> addTestDistance(double km) async => _applyDistance(km);

  void _applyDistance(double km) {
    final journey = ref.read(journeyProvider);
    final newTotal = state.totalDistanceKm + km;
    var newMilestoneIdx = state.currentMilestoneIndex;
    final newUnlocked = List<int>.from(state.unlockedMilestoneIndices);

    for (var i = state.currentMilestoneIndex + 1;
        i < journey.milestones.length;
        i++) {
      if (newTotal >= journey.milestones[i].distanceKm) {
        newMilestoneIdx = i;
        if (!newUnlocked.contains(i)) {
          newUnlocked.add(i);
          _pendingMilestones.add(i);
        }
      } else {
        break;
      }
    }

    state = state.copyWith(
      totalDistanceKm: newTotal,
      currentMilestoneIndex: newMilestoneIdx,
      unlockedMilestoneIndices: newUnlocked,
    );

    ref.read(storageServiceProvider).saveProgress(state);

    _checkRandomEvent(km);
  }

  void _checkRandomEvent(double km) {
    _distanceSinceLastEvent += km;
    if (_distanceSinceLastEvent >= _nextEventThresholdKm) {
      _distanceSinceLastEvent = 0.0;
      _resetEventThreshold();
      final event = randomEvents[_rng.nextInt(randomEvents.length)];
      _pendingEvents.add(event);
    }
  }

  // Returns the next pending milestone index, or null if none pending.
  int? consumePendingMilestone() {
    if (_pendingMilestones.isEmpty) return null;
    return _pendingMilestones.removeAt(0);
  }

  // Returns the next pending random event, or null if none pending.
  RandomEvent? consumePendingEvent() {
    if (_pendingEvents.isEmpty) return null;
    return _pendingEvents.removeAt(0);
  }

  void toggleTracking() {
    if (!state.isTracking) _lastPosition = null;
    state = state.copyWith(isTracking: !state.isTracking);
  }

  Future<void> resetProgress() async {
    _lastPosition = null;
    _pendingMilestones.clear();
    _pendingEvents.clear();
    _distanceSinceLastEvent = 0.0;
    _resetEventThreshold();
    final journeyId = ref.read(journeyProvider).id;
    state = JourneyProgress.initial(journeyId);
    await ref.read(storageServiceProvider).clearProgress();
  }
}
