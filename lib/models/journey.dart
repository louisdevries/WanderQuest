import 'milestone.dart';

class Journey {
  final String id;
  final String name;
  final String description;
  final List<Milestone> milestones;

  const Journey({
    required this.id,
    required this.name,
    required this.description,
    required this.milestones,
  });

  double get totalDistanceKm =>
      milestones.isEmpty ? 0 : milestones.last.distanceKm;

  Milestone get startMilestone => milestones.first;
  Milestone get endMilestone => milestones.last;
}
