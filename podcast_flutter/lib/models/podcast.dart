class Podcast {
  final int id;
  final String title;
  final String author;
  final String description;
  final String imageUrl;
  final int episodeCount;

  Podcast({
    required this.id,
    required this.title,
    required this.author,
    this.description = '',
    required this.imageUrl,
    this.episodeCount = 0,
  });

  factory Podcast.fromJson(Map<String, dynamic> json) {
    return Podcast(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      title: json['title'] as String? ?? 'Unknown Title',
      author: json['author'] as String? ?? 'Unknown Author',
      description: json['description'] as String? ?? '',
      imageUrl: json['imageUrl'] ?? json['image_url'] as String? ?? '',
      episodeCount: json['episodeCount'] ?? json['episode_count'] as int? ?? 0,
    );
  }
}
