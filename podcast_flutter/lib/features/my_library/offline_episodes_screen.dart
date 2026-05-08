import 'package:flutter/material.dart';
import 'dart:io';
import '../../navigation/routes.dart';
import '../../services/database/app_database.dart';
import '../../widgets/podcast_network_image.dart';

class OfflineEpisodesScreen extends StatefulWidget {
  final DownloadedPodcast podcast;

  const OfflineEpisodesScreen({super.key, required this.podcast});

  @override
  State<OfflineEpisodesScreen> createState() => _OfflineEpisodesScreenState();
}

class _OfflineEpisodesScreenState extends State<OfflineEpisodesScreen> {
  List<DownloadedEpisode> _episodes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEpisodes();
  }

  Future<void> _loadEpisodes() async {
    setState(() => _isLoading = true);
    final episodes = await AppDatabase.instance
        .getDownloadedEpisodesByPodcastId(widget.podcast.id);
    setState(() {
      _episodes = episodes;
      _isLoading = false;
    });
  }

  Future<void> _deleteEpisode(DownloadedEpisode episode) async {
    final file = File(episode.filePath);
    if (await file.exists()) {
      await file.delete();
    }
    await AppDatabase.instance.deleteDownloadedEpisode(episode.id);
    
    // If no more episodes, go back
    final remaining = await AppDatabase.instance
        .getDownloadedEpisodesByPodcastId(widget.podcast.id);
    if (remaining.isEmpty) {
      await AppDatabase.instance.deleteDownloadedPodcast(widget.podcast.id);
      if (mounted) Navigator.pop(context);
    } else {
      _loadEpisodes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.podcast.title,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _episodes.isEmpty
              ? const Center(
                  child: Text(
                    'No offline episodes',
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(24),
                  itemCount: _episodes.length,
                  itemBuilder: (context, index) {
                    final ep = _episodes[index];
                    return _OfflineEpisodeTile(
                      episode: ep,
                      imageUrl: widget.podcast.imageUrl,
                      onDelete: () => _deleteEpisode(ep),
                    );
                  },
                ),
    );
  }
}

class _OfflineEpisodeTile extends StatelessWidget {
  final DownloadedEpisode episode;
  final String imageUrl;
  final VoidCallback onDelete;

  const _OfflineEpisodeTile({
    required this.episode,
    required this.imageUrl,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: PodcastNetworkImage(
                  imageUrl: imageUrl,
                  width: 64,
                  height: 64,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      episode.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      episode.duration,
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.play_circle_fill, color: Color(0xFF3B82F6), size: 32),
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.mediaPlayer,
                    arguments: {
                      'audioUrl': episode.filePath,
                      'title': episode.title,
                      'author': '', // We could pass podcast author here if needed
                      'imageUrl': imageUrl,
                      'isLocal': true,
                    },
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                label: const Text(
                  'Remove Download',
                  style: TextStyle(color: Colors.redAccent, fontSize: 12),
                ),
              ),
            ],
          ),
          const Divider(color: Color(0xFF1E293B)),
        ],
      ),
    );
  }
}
