class Milestone {
  final String id;
  final String name;
  final String description;
  final double distanceKm;
  final String storySnippet;
  final String emoji;

  const Milestone({
    required this.id,
    required this.name,
    required this.description,
    required this.distanceKm,
    required this.storySnippet,
    required this.emoji,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'distanceKm': distanceKm,
        'storySnippet': storySnippet,
        'emoji': emoji,
      };

  factory Milestone.fromJson(Map<String, dynamic> json) => Milestone(
        id: json['id'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        distanceKm: (json['distanceKm'] as num).toDouble(),
        storySnippet: json['storySnippet'] as String,
        emoji: json['emoji'] as String,
      );
}
