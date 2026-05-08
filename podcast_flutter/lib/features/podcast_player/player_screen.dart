import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../widgets/podcast_network_image.dart';
import 'player_viewmodel.dart';

// ==================== PODCAST PLAYER SCREEN ====================
class MediaPlayerScreen extends StatefulWidget {
  const MediaPlayerScreen({super.key, this.episodeId, this.localAudioData});

  final String? episodeId;
  final Map<String, dynamic>? localAudioData;

  @override
  State<MediaPlayerScreen> createState() => _MediaPlayerScreenState();
}

class _MediaPlayerScreenState extends State<MediaPlayerScreen> {
  late PodcastPlayerViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = PodcastPlayerViewModel(
      episodeId: widget.episodeId,
      localAudioData: widget.localAudioData,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.init();
    });
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _viewModel,
      child: const _PodcastPlayerScreenContent(),
    );
  }
}

class _PodcastPlayerScreenContent extends StatelessWidget {
  const _PodcastPlayerScreenContent();

  @override
  Widget build(BuildContext context) {
    return Consumer<PodcastPlayerViewModel>(
      builder: (context, viewModel, child) {
        return GestureDetector(
          // Swipe down to dismiss (Phase 3)
          onVerticalDragEnd: (details) {
            if (details.primaryVelocity != null &&
                details.primaryVelocity! > 300) {
              Navigator.pop(context);
            }
          },
          child: Scaffold(
            backgroundColor: const Color(0xFF0F172A),
            body: Stack(
              children: [
                // Ambient blur background
                _AmbientBackground(color: viewModel.ambientColor),

                // Main content
                SafeArea(
                  child: Column(
                    children: [
                      // ── Top: header
                      _PlayerHeader(viewModel: viewModel),

                      // ── Middle: artwork + title (grows to fill space)
                      Expanded(child: _TopSection(viewModel: viewModel)),

                      // ── Bottom: seekbar + controls + footer pills
                      _BottomSection(viewModel: viewModel),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ==================== AMBIENT BACKGROUND ====================
class _AmbientBackground extends StatelessWidget {
  final Color color;

  const _AmbientBackground({required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(0.0, -0.4),
          radius: 1.6,
          colors: [
            color.withValues(alpha: 0.4),
            color.withValues(alpha: 0.15),
            const Color(0xFF0F172A),
          ],
          stops: const [0.0, 0.45, 1.0],
        ),
      ),
    );
  }
}

// ==================== PLAYER HEADER ====================
class _PlayerHeader extends StatelessWidget {
  final PodcastPlayerViewModel viewModel;

  const _PlayerHeader({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 8, bottom: 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Color(0xFFCBD5E1),
              size: 32,
            ),
            onPressed: () => Navigator.pop(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'NOW PLAYING',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                Flexible(
                  child: Text(
                    '  ·  ${viewModel.currentEpisode?.podcastName ?? ''}',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: viewModel.ambientColor.withValues(alpha: 0.9),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.more_vert_rounded, color: Color(0xFFCBD5E1)),
            onPressed: () => viewModel.showMoreOptions(context),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          ),
        ],
      ),
    );
  }
}

// ==================== TOP SECTION (Artwork + Title) ====================
class _TopSection extends StatelessWidget {
  final PodcastPlayerViewModel viewModel;

  const _TopSection({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Artwork fills remaining space (capped so title stays visible)
          Flexible(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: AspectRatio(
                aspectRatio: 1.0,
                child: _ArtworkSection(viewModel: viewModel),
              ),
            ),
          ),
          const SizedBox(height: 20),
          _TitleSection(viewModel: viewModel),
        ],
      ),
    );
  }
}

// ==================== BOTTOM SECTION (SeekBar + Controls + Footer) ====================
class _BottomSection extends StatelessWidget {
  final PodcastPlayerViewModel viewModel;

  const _BottomSection({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 16),
          _SeekBar(viewModel: viewModel),
          const SizedBox(height: 8),
          _PlaybackControls(viewModel: viewModel),
          _PlayerFooter(viewModel: viewModel),
        ],
      ),
    );
  }
}

// ==================== ARTWORK SECTION (Phase 1: breathing + glow) ===========
class _ArtworkSection extends StatelessWidget {
  final PodcastPlayerViewModel viewModel;

  const _ArtworkSection({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final artwork = AnimatedContainer(
      duration: const Duration(milliseconds: 800),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: viewModel.ambientColor.withValues(alpha: 0.5),
            blurRadius: 60,
            spreadRadius: 5,
            offset: const Offset(0, 24),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Hero(
          tag: 'podcast-cover-${viewModel.currentEpisode?.podcastId ?? 0}',
          child: PodcastNetworkImage(
            imageUrl: viewModel.currentEpisode?.artworkUrl ?? '',
            fit: BoxFit.cover,
            placeholderIcon: Icons.music_note_rounded,
          ),
        ),
      ),
    );

    // Breathing animation only when playing
    if (viewModel.isPlaying) {
      return artwork
          .animate(onPlay: (controller) => controller.repeat(reverse: true))
          .scale(
            begin: const Offset(1.0, 1.0),
            end: const Offset(1.025, 1.025),
            duration: 3.seconds,
            curve: Curves.easeInOut,
          );
    }

    return artwork;
  }
}

// ==================== TITLE SECTION ====================
class _TitleSection extends StatelessWidget {
  final PodcastPlayerViewModel viewModel;

  const _TitleSection({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          viewModel.currentEpisode?.title ?? 'No episode selected',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Color(0xFFF1F5F9),
            height: 1.2,
            letterSpacing: -0.4,
          ),
          textAlign: TextAlign.center,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          viewModel.currentEpisode?.podcastName ?? 'Unknown Podcast',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: viewModel.ambientColor.withValues(alpha: 0.85),
            letterSpacing: 0.2,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

// ==================== SEEK BAR (Phase 2: SliderTheme) ====================
class _SeekBar extends StatelessWidget {
  final PodcastPlayerViewModel viewModel;

  const _SeekBar({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Slider seek bar
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
            activeTrackColor: viewModel.ambientColor,
            inactiveTrackColor: const Color(0xFF1E293B),
            thumbColor: Colors.white,
            overlayColor: viewModel.ambientColor.withValues(alpha: 0.2),
          ),
          child: Slider(
            value: viewModel.progress.clamp(0.0, 1.0),
            onChanged: viewModel.seekTo,
          ),
        ),
        const SizedBox(height: 4),

        // Time labels
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                viewModel.currentTime,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFCBD5E1),
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                viewModel.remainingTime,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF64748B),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ==================== PLAYBACK CONTROLS ====================
class _PlaybackControls extends StatelessWidget {
  final PodcastPlayerViewModel viewModel;

  const _PlaybackControls({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // Replay 10s
        _SkipButton(
          icon: Icons.replay_10_rounded,
          label: '10s',
          onTap: viewModel.replay10Seconds,
        ),

        // Skip previous
        IconButton(
          icon: const Icon(
            Icons.skip_previous_rounded,
            color: Color(0xFFCBD5E1),
            size: 28,
          ),
          onPressed: viewModel.playPrevious,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        ),

        // Main play/pause button with pulse ring
        _PlayButton(
          isPlaying: viewModel.isPlaying,
          ambientColor: viewModel.ambientColor,
          onTap: viewModel.togglePlayPause,
        ),

        // Skip next
        IconButton(
          icon: const Icon(
            Icons.skip_next_rounded,
            color: Color(0xFFCBD5E1),
            size: 28,
          ),
          onPressed: viewModel.playNext,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        ),

        // Forward 30s
        _SkipButton(
          icon: Icons.forward_30_rounded,
          label: '30s',
          onTap: viewModel.forward30Seconds,
        ),
      ],
    );
  }
}

// ==================== PLAY BUTTON WITH PULSE ====================
class _PlayButton extends StatefulWidget {
  final bool isPlaying;
  final Color ambientColor;
  final VoidCallback onTap;

  const _PlayButton({
    required this.isPlaying,
    required this.ambientColor,
    required this.onTap,
  });

  @override
  State<_PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<_PlayButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _pulseAnimation = Tween(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void didUpdateWidget(_PlayButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isPlaying && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 84,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer pulse ring (only when playing)
          if (widget.isPlaying)
            AnimatedBuilder(
              animation: _pulseAnimation,
              builder: (_, _) => Container(
                width: 90 * _pulseAnimation.value,
                height: 90 * _pulseAnimation.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.ambientColor.withValues(alpha: 0.12),
                ),
              ),
            ),

          // Main button
          GestureDetector(
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: widget.ambientColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: widget.ambientColor.withValues(alpha: 0.5),
                    blurRadius: 24,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  widget.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  key: ValueKey(widget.isPlaying),
                  color: Colors.white,
                  size: 38,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== SKIP BUTTON ====================
class _SkipButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SkipButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 56,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFFCBD5E1), size: 30),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: Color(0xFF94A3B8),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== PLAYER FOOTER ====================
class _PlayerFooter extends StatelessWidget {
  final PodcastPlayerViewModel viewModel;

  const _PlayerFooter({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Playback speed pill
          _FooterPill(
            onTap: () => viewModel.showPlaybackSpeedModal(context),
            active: viewModel.playbackSpeed != 1.0,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.speed_rounded,
                  color: Color(0xFFCBD5E1),
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text(
                  '${viewModel.playbackSpeed}x',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFCBD5E1),
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          // Up next queue pill
          _FooterPill(
            onTap: () => viewModel.showUpNextModal(context),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.queue_music_rounded,
                  size: 20,
                  color: Color(0xFFCBD5E1),
                ),
                const SizedBox(width: 8),
                Text(
                  'UP NEXT · ${viewModel.upNextCount}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.2,
                    color: Color(0xFFCBD5E1),
                  ),
                ),
              ],
            ),
          ),

          // Sleep timer pill
          _FooterPill(
            onTap: () => viewModel.showSleepTimerModal(context),
            active: viewModel.sleepTimerActive,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.bedtime_rounded,
                  color: viewModel.sleepTimerActive
                      ? viewModel.ambientColor
                      : const Color(0xFFCBD5E1),
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text(
                  viewModel.sleepTimerLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    color: viewModel.sleepTimerActive
                        ? viewModel.ambientColor
                        : const Color(0xFFCBD5E1),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==================== FOOTER PILL ====================
class _FooterPill extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final bool active;

  const _FooterPill({
    required this.child,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: active ? const Color(0x1A3B82F6) : const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: active ? const Color(0x663B82F6) : const Color(0xFF334155),
          ),
        ),
        child: child,
      ),
    );
  }
}
