class JourneyProgress {
  final String journeyId;
  final double totalDistanceKm;
  final int currentMilestoneIndex;
  final bool isTracking;
  final List<int> unlockedMilestoneIndices;

  const JourneyProgress({
    required this.journeyId,
    required this.totalDistanceKm,
    required this.currentMilestoneIndex,
    required this.isTracking,
    required this.unlockedMilestoneIndices,
  });

  factory JourneyProgress.initial(String journeyId) => JourneyProgress(
        journeyId: journeyId,
        totalDistanceKm: 0.0,
        currentMilestoneIndex: 0,
        isTracking: false,
        unlockedMilestoneIndices: const [0],
      );

  JourneyProgress copyWith({
    String? journeyId,
    double? totalDistanceKm,
    int? currentMilestoneIndex,
    bool? isTracking,
    List<int>? unlockedMilestoneIndices,
  }) =>
      JourneyProgress(
        journeyId: journeyId ?? this.journeyId,
        totalDistanceKm: totalDistanceKm ?? this.totalDistanceKm,
        currentMilestoneIndex:
            currentMilestoneIndex ?? this.currentMilestoneIndex,
        isTracking: isTracking ?? this.isTracking,
        unlockedMilestoneIndices:
            unlockedMilestoneIndices ?? this.unlockedMilestoneIndices,
      );

  Map<String, dynamic> toJson() => {
        'journeyId': journeyId,
        'totalDistanceKm': totalDistanceKm,
        'currentMilestoneIndex': currentMilestoneIndex,
        'unlockedMilestoneIndices': unlockedMilestoneIndices,
      };

  factory JourneyProgress.fromJson(Map<String, dynamic> json) =>
      JourneyProgress(
        journeyId: json['journeyId'] as String,
        totalDistanceKm: (json['totalDistanceKm'] as num).toDouble(),
        currentMilestoneIndex: json['currentMilestoneIndex'] as int,
        isTracking: false,
        unlockedMilestoneIndices:
            List<int>.from(json['unlockedMilestoneIndices'] as List),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is JourneyProgress &&
          journeyId == other.journeyId &&
          totalDistanceKm == other.totalDistanceKm &&
          currentMilestoneIndex == other.currentMilestoneIndex &&
          isTracking == other.isTracking;

  @override
  int get hashCode => Object.hash(
        journeyId,
        totalDistanceKm,
        currentMilestoneIndex,
        isTracking,
      );
}
