import 'package:flutter/material.dart';

import '../../../services/queue_service.dart' as queue_service;
import '../../../widgets/podcast_network_image.dart';
import '../player_viewmodel.dart';

class UpNextModal extends StatelessWidget {
  final Episode? currentEpisode;
  final double currentProgress;
  final List<queue_service.QueueEpisode> queueEpisodes;
  final Future<void> Function(String episodeId) onEpisodeTap;
  final VoidCallback onClearQueue;
  final Function(int oldIndex, int newIndex) onReorder;

  const UpNextModal({
    super.key,
    required this.currentEpisode,
    required this.currentProgress,
    required this.queueEpisodes,
    required this.onEpisodeTap,
    required this.onClearQueue,
    required this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.8,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(40),
              topRight: Radius.circular(40),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black54,
                blurRadius: 50,
                offset: Offset(0, -20),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 32,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFF334155),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Up Next (${queueEpisodes.length})',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF1F5F9),
                      ),
                    ),
                    TextButton(
                      onPressed: queueEpisodes.isEmpty ? null : onClearQueue,
                      child: const Text('Clear Queue'),
                    ),
                  ],
                ),
              ),
              if (currentEpisode != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                  child: _NowPlayingTile(
                    episode: currentEpisode!,
                    currentProgress: currentProgress,
                  ),
                ),
              Expanded(
                child: queueEpisodes.isEmpty
                    ? const Center(
                        child: Text(
                          'Your queue is empty',
                          style: TextStyle(color: Color(0xFF94A3B8)),
                        ),
                      )
                    : ReorderableListView.builder(
                        scrollController: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        itemCount: queueEpisodes.length,
                        onReorder: onReorder,
                        itemBuilder: (context, index) {
                          final episode = queueEpisodes[index];
                          return _QueueTile(
                            key: ValueKey('queue_${episode.id}_$index'),
                            episode: episode,
                            onTap: () async {
                              Navigator.pop(context);
                              await onEpisodeTap(episode.id);
                            },
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NowPlayingTile extends StatelessWidget {
  final Episode episode;
  final double currentProgress;

  const _NowPlayingTile({required this.episode, required this.currentProgress});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0x66334155)),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: PodcastNetworkImage(
                    imageUrl: episode.artworkUrl,
                    width: 64,
                    height: 64,
                    placeholderIcon: Icons.music_note_rounded,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'NOW PLAYING',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                          color: Color(0xFF60A5FA),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        episode.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFF1F5F9),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        episode.podcastName,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(
              value: currentProgress.clamp(0.0, 1.0),
              minHeight: 4,
              backgroundColor: const Color(0x30334155),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF60A5FA),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QueueTile extends StatelessWidget {
  final queue_service.QueueEpisode episode;
  final VoidCallback onTap;

  const _QueueTile({
    required super.key,
    required this.episode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0x20334155)),
        ),
        child: Row(
          children: [
            PodcastNetworkImage(
              imageUrl: episode.artworkUrl,
              width: 56,
              height: 56,
              borderRadius: BorderRadius.circular(12),
              placeholderIcon: Icons.music_note_rounded,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    episode.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFFF1F5F9),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    episode.podcastName,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.drag_indicator,
              color: Color(0xFF64748B),
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}

extension UpNextModalExtension on BuildContext {
  Future<void> showUpNextModal({
    required Episode? currentEpisode,
    required double currentProgress,
    required List<queue_service.QueueEpisode> queueEpisodes,
    required Future<void> Function(String episodeId) onEpisodeTap,
    required VoidCallback onClearQueue,
    required Function(int oldIndex, int newIndex) onReorder,
  }) {
    return showModalBottomSheet(
      context: this,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return UpNextModal(
          currentEpisode: currentEpisode,
          currentProgress: currentProgress,
          queueEpisodes: queueEpisodes,
          onEpisodeTap: onEpisodeTap,
          onClearQueue: onClearQueue,
          onReorder: onReorder,
        );
      },
    );
  }
}
