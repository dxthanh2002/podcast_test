import 'package:flutter/material.dart';

import '../../services/player_state_service.dart';
import '../../services/queue_service.dart';
import '../../widgets/podcast_network_image.dart';
import '../../widgets/success_check_popup.dart';
import 'player_screen.dart';

/// A compact mini-player bar that appears above the bottom navigation
/// when there is an active episode.
class MiniPlayerBar extends StatelessWidget {
  const MiniPlayerBar({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: PlayerStateService.instance,
      builder: (context, _) {
        final state = PlayerStateService.instance;
        if (!state.isActive || state.episodeId == null) {
          return const SizedBox.shrink();
        }
        return _MiniPlayerContent(state: state);
      },
    );
  }
}

class _MiniPlayerContent extends StatelessWidget {
  final PlayerStateService state;

  const _MiniPlayerContent({required this.state});

  void _openFullPlayer(BuildContext context) {
    final localAudioData = state.isLocalSource
        ? {
            'audioUrl': state.audioUrl,
            'title': state.episodeTitle,
            'author': state.podcastName,
            'imageUrl': state.artworkUrl,
            'isLocal': true,
          }
        : null;

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, _, _) => MediaPlayerScreen(
          episodeId: state.isLocalSource ? null : state.episodeId!,
          localAudioData: localAudioData,
        ),
        transitionsBuilder: (_, animation, _, child) {
          return SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 350),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('mini-player-${state.episodeId}'),
      direction: DismissDirection.horizontal,
      onDismissed: (_) => state.clear(),
      background: const SizedBox.shrink(),
      secondaryBackground: const SizedBox.shrink(),
      child: GestureDetector(
        onTap: () => _openFullPlayer(context),
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: state.ambientColor.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: state.ambientColor.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Main content row ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 4),
                  child: Row(
                    children: [
                      // Artwork thumbnail
                      _Artwork(
                        imageUrl: state.artworkUrl ?? '',
                        podcastId: state.podcastId,
                      ),
                      const SizedBox(width: 10),

                      // Title & podcast name
                      Expanded(
                        child: _TrackInfo(
                          title: state.episodeTitle ?? '',
                          subtitle: state.podcastName ?? '',
                        ),
                      ),

                      // Action icons
                      _ActionButtons(
                        isPlaying: state.isPlaying,
                        onPlayPause: state.togglePlayPause,
                        state: state,
                      ),
                    ],
                  ),
                ),

                // ── Progress bar (inside ClipRRect) ──
                _ProgressBar(progress: state.progress, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Artwork thumbnail ──
class _Artwork extends StatelessWidget {
  final String imageUrl;
  final String? podcastId;

  const _Artwork({required this.imageUrl, this.podcastId});

  @override
  Widget build(BuildContext context) {
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: PodcastNetworkImage(
        imageUrl: imageUrl,
        width: 52,
        height: 52,
        placeholderIcon: Icons.music_note_rounded,
      ),
    );

    if (podcastId != null) {
      return Hero(tag: 'podcast-cover-$podcastId', child: image);
    }
    return image;
  }
}

// ── Track title and subtitle ──
class _TrackInfo extends StatelessWidget {
  final String title;
  final String subtitle;

  const _TrackInfo({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            letterSpacing: -0.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Colors.white.withValues(alpha: 0.75),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ── Action buttons row: Queue · Cast · Add · Play/Pause ──
class _ActionButtons extends StatelessWidget {
  final bool isPlaying;
  final VoidCallback onPlayPause;
  final PlayerStateService state;

  const _ActionButtons({
    required this.isPlaying,
    required this.onPlayPause,
    required this.state,
  });

  void _addToQueue(BuildContext context) {
    final episodeId = state.episodeId;
    if (episodeId == null) return;

    // Create QueueEpisode from state
    final queueEpisode = QueueEpisode(
      id: episodeId,
      title: state.episodeTitle ?? '',
      podcastName: state.podcastName ?? '',
      artworkUrl: state.artworkUrl ?? '',
      durationSeconds: 0,
      audioUrl: state.audioUrl ?? '',
    );

    QueueService.instance.addToQueue(queueEpisode);

    // Show success check popup animation
    SuccessCheckPopup.show(
      context,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Queue / Up Next
        _MiniIconButton(
          icon: Icons.playlist_play_rounded,
          onPressed: () => _addToQueue(context),
        ),

        // Add / Bookmark
        _MiniIconButton(
          icon: Icons.add_circle_outline_rounded,
          onPressed: () {
            // TODO: add to library
          },
        ),

        // Play / Pause
        _MiniIconButton(
          icon: isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
          onPressed: onPlayPause,
          size: 28,
        ),
      ],
    );
  }
}

// ── Reusable compact icon button ──
class _MiniIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final double size;

  const _MiniIconButton({
    required this.icon,
    required this.onPressed,
    this.size = 24,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: Icon(
          icon,
          color: Colors.white.withValues(alpha: 0.9),
          size: size,
        ),
      ),
    );
  }
}

// ── Thin progress bar at the bottom ──
class _ProgressBar extends StatelessWidget {
  final double progress;
  final Color color;

  const _ProgressBar({required this.progress, required this.color});

  @override
  Widget build(BuildContext context) {
    return LinearProgressIndicator(
      value: progress.clamp(0.0, 1.0),
      minHeight: 3,
      backgroundColor: Colors.white.withValues(alpha: 0.15),
      valueColor: AlwaysStoppedAnimation<Color>(color.withValues(alpha: 0.9)),
    );
  }
}
