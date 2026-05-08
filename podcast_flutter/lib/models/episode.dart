class Episode {
  final int id;
  final String title;
  final String description;
  final String audioUrl;
  final String duration;
  final DateTime? publishDate;

  // Optional fields only available in some endpoints (e.g. /episodes/:id)
  final int? podcastId;
  final String? podcastTitle;
  final String? podcastAuthor;
  final int? audioLengthSeconds;

  Episode({
    required this.id,
    required this.title,
    required this.description,
    required this.audioUrl,
    required this.duration,
    required this.publishDate,
    this.podcastId,
    this.podcastTitle,
    this.podcastAuthor,
    this.audioLengthSeconds,
  });

  factory Episode.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'];
    final id = rawId is int ? rawId : int.tryParse(rawId?.toString() ?? '') ?? 0;

    final rawPublishDate = json['publish_date'] ?? json['publishDate'];
    final publishDate = rawPublishDate is String
        ? DateTime.tryParse(rawPublishDate)
        : rawPublishDate is DateTime
        ? rawPublishDate
        : null;

    final rawAudioLength = json['audio_length'] ?? json['audioLength'];
    final audioLengthSeconds = rawAudioLength is int
        ? rawAudioLength
        : int.tryParse(rawAudioLength?.toString() ?? '');

    final rawPodcastId = json['podcast_id'] ?? json['podcastId'];
    final podcastId = rawPodcastId is int
        ? rawPodcastId
        : int.tryParse(rawPodcastId?.toString() ?? '');

    return Episode(
      id: id,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      audioUrl: (json['audio_url'] ?? json['audioUrl']) as String? ?? '',
      duration: json['duration']?.toString() ?? '',
      publishDate: publishDate,
      podcastId: podcastId,
      podcastTitle: json['podcast_title'] as String? ?? json['podcastTitle'] as String?,
      podcastAuthor:
          json['podcast_author'] as String? ?? json['podcastAuthor'] as String?,
      audioLengthSeconds: audioLengthSeconds,
    );
  }
}

