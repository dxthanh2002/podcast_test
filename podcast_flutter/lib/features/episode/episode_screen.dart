import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../models/episode.dart';
import '../../widgets/podcast_network_image.dart';
import 'episode_viewmodel.dart';

class EpisodesScreen extends StatefulWidget {
  const EpisodesScreen({super.key, required this.podcastId});

  final int podcastId;

  @override
  State<EpisodesScreen> createState() => _EpisodesScreenState();
}

class _EpisodesScreenState extends State<EpisodesScreen> {
  late EpisodesViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = EpisodesViewModel(podcastId: widget.podcastId);

    // Initialize async operations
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
      child: const _EpisodesScreenContent(),
    );
  }
}

class _EpisodesScreenContent extends StatelessWidget {
  const _EpisodesScreenContent();

  @override
  Widget build(BuildContext context) {
    return Consumer<EpisodesViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF0F172A), // slate-900
          body: CustomScrollView(
            slivers: [
              // Header Section (Creator Profile)
              SliverToBoxAdapter(child: _CreatorHeader(viewModel: viewModel)),

              // Episodes List Section
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverToBoxAdapter(
                  child: _EpisodesHeader(viewModel: viewModel),
                ),
              ),

              // Episodes Grid/List
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: _EpisodesList(viewModel: viewModel),
              ),

              // Loading Indicator
              if (viewModel.isLoadingMore)
                const SliverToBoxAdapter(child: _LoadingIndicator()),
            ],
          ),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          floatingActionButton: _PlayLatestFAB(viewModel: viewModel),
        );
      },
    );
  }
}

// ==================== HEADER WIDGET ====================
class _CreatorHeader extends StatelessWidget {
  final EpisodesViewModel viewModel;

  const _CreatorHeader({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Cover Image
        SizedBox(
          height: 420,
          width: double.infinity,
          child: Hero(
            tag: 'podcast-cover-${viewModel.podcastId}',
            child: PodcastNetworkImage(
              imageUrl: viewModel.podcastImageUrl,
              fit: BoxFit.cover,
            ),
          ),
        ),

        // Gradient Overlay
        Container(
          height: 420,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Color(0xCC0F172A), // slate-900 with 80% opacity
                Color(0xFF0F172A), // slate-900
              ],
              stops: [0.0, 0.6, 1.0],
            ),
          ),
        ),

        // Navigation Buttons
        Positioned(
          top: 48,
          left: 24,
          right: 24,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0x661E293B), // slate-800 with 40% opacity
                  borderRadius: BorderRadius.circular(20),
                ),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, size: 20),
                  color: Colors.white,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0x661E293B), // slate-800 with 40% opacity
                  borderRadius: BorderRadius.circular(20),
                ),
                child: PopupMenuButton<String>(
                  icon: const Icon(
                    Icons.more_horiz,
                    size: 20,
                    color: Colors.white,
                  ),
                  padding: EdgeInsets.zero,
                  color: const Color(0xFF1E293B),
                  onSelected: (value) {
                    if (value == 'download_all') {
                      viewModel.downloadAll();
                    } else if (value == 'select') {
                      viewModel.toggleSelectionMode();
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'download_all',
                      child: Row(
                        children: [
                          Icon(Icons.download_for_offline, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'Download All',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'select',
                      child: Row(
                        children: [
                          Icon(Icons.checklist, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'Select Episodes',
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Creator Info
        Positioned(
          bottom: 0,
          left: 24,
          right: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                viewModel.podcastTitle,
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                viewModel.podcastAuthor,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFF1F5F9), // slate-100
                  height: 1.3,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                viewModel.podcastDescription,
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF94A3B8), // slate-400
                  height: 1.5,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => viewModel.toggleSubscribe(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF0F172A),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text(
                        viewModel.isSubscribed ? 'Following' : 'Follow',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(
                        0x801E293B,
                      ), // slate-800 with 50% opacity
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(
                          0x80334155,
                        ), // slate-700 with 50% opacity
                      ),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.search),
                      color: Colors.white,
                      onPressed: viewModel.openSearch,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(
                        0x801E293B,
                      ), // slate-800 with 50% opacity
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(
                          0x80334155,
                        ), // slate-700 with 50% opacity
                      ),
                    ),
                    child: IconButton(
                      icon: Icon(
                        viewModel.notificationsEnabled
                            ? Icons.notifications
                            : Icons.notifications_none,
                      ),
                      color: Colors.white,
                      onPressed: viewModel.toggleNotifications,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ],
    );
  }
}

// ==================== EPISODES HEADER ====================
class _EpisodesHeader extends StatelessWidget {
  final EpisodesViewModel viewModel;

  const _EpisodesHeader({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Episodes',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFF1F5F9), // slate-100
                ),
              ),
              if (viewModel.isSelectionMode)
                TextButton(
                  onPressed: viewModel.clearSelection,
                  child: Text(
                    'Clear (${viewModel.selectedCount})',
                    style: const TextStyle(
                      color: Color(0xFF60A5FA), // accent-blue
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                GestureDetector(
                  onTap: () => viewModel.showFilterOptions(context),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.filter_list,
                        size: 18,
                        color: Color(0xFF60A5FA), // accent-blue
                      ),
                      const SizedBox(width: 4),
                      Text(
                        viewModel.currentFilter,
                        style: const TextStyle(
                          color: Color(0xFF60A5FA), // accent-blue
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (viewModel.isSearchOpen) ...[
            const SizedBox(height: 16),
            _EpisodeSearchBar(viewModel: viewModel),
          ],
        ],
      ),
    );
  }
}

class _EpisodeSearchBar extends StatelessWidget {
  final EpisodesViewModel viewModel;

  const _EpisodeSearchBar({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0x80334155)),
      ),
      child: TextField(
        controller: viewModel.searchController,
        autofocus: true,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: 'Search loaded episodes',
          hintStyle: const TextStyle(color: Color(0xFF64748B)),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF64748B)),
          suffixIcon: IconButton(
            onPressed: viewModel.closeSearch,
            icon: const Icon(Icons.close, color: Color(0xFF94A3B8)),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }
}

// ==================== EPISODES LIST ====================
class _EpisodesList extends StatelessWidget {
  final EpisodesViewModel viewModel;

  const _EpisodesList({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    if (viewModel.isLoading && viewModel.episodes.isEmpty) {
      return const SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
          ),
        ),
      );
    }

    if (viewModel.episodes.isEmpty) {
      final message = viewModel.searchQuery.trim().isNotEmpty
          ? 'No matching episodes in loaded results'
          : 'No episodes found';
      return SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Text(
              message,
              style: const TextStyle(color: Color(0xFF94A3B8)),
            ),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final episode = viewModel.episodes[index];

        // Trigger load more when reaching near the end
        if (index == viewModel.episodes.length - 1 &&
            !viewModel.isLoadingMore &&
            viewModel.hasMore) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            viewModel.loadMoreEpisodes();
          });
        }

        return _EpisodeTile(
              episode: episode,
              viewModel: viewModel,
              isSelected: viewModel.isSelected(episode.id),
            )
            .animate()
            .fadeIn(duration: 400.ms, delay: (50 * (index % 10)).ms)
            .slideY(begin: 0.1, curve: Curves.easeOutQuart);
      }, childCount: viewModel.episodes.length),
    );
  }
}

// ==================== EPISODE TILE ====================
class _EpisodeTile extends StatelessWidget {
  final Episode episode;
  final EpisodesViewModel viewModel;
  final bool isSelected;

  const _EpisodeTile({
    required this.episode,
    required this.viewModel,
    required this.isSelected,
  });

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => viewModel.toggleEpisodeSelection(context, episode.id),
      onLongPress: () => viewModel.enterSelectionMode(episode.id),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: const BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: Color(0x991E293B), // slate-800/60
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Thumbnail - Kept as requested
                PodcastNetworkImage(
                  imageUrl: viewModel.podcastImageUrl,
                  width: 56,
                  height: 56,
                  borderRadius: BorderRadius.circular(12),
                ),
                const SizedBox(width: 16),

                // Episode Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        episode.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.2,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        viewModel.podcastAuthor,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF94A3B8), // slate-400
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Publish Date and duration
            Text(
              '${episode.publishDate != null ? _formatDate(episode.publishDate!) : '--'} • ${episode.duration.isNotEmpty ? episode.duration : '--'}',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF94A3B8), // slate-400
              ),
            ),

            const SizedBox(height: 16),

            // Action Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.add_circle_outline,
                        color: Color(0xFF94A3B8),
                        size: 22,
                      ),
                      onPressed: () {},
                    ),
                    const SizedBox(width: 24),
                    _DownloadButton(episode: episode, viewModel: viewModel),
                    const SizedBox(width: 24),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.share_outlined,
                        color: Color(0xFF94A3B8),
                        size: 22,
                      ),
                      onPressed: () {},
                    ),
                    const SizedBox(width: 24),
                    IconButton(
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.more_horiz,
                        color: Color(0xFF94A3B8),
                        size: 22,
                      ),
                      onPressed: () => viewModel.showEpisodeOptions(episode),
                    ),
                  ],
                ),
                // Play button
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withValues(alpha: 0.05),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => viewModel.playEpisode(context, episode.id),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Color(0xFF0F172A), // slate-900
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== DOWNLOAD BUTTON ====================
class _DownloadButton extends StatelessWidget {
  final Episode episode;
  final EpisodesViewModel viewModel;

  const _DownloadButton({required this.episode, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final downloadService = viewModel.downloadService;
    final isDownloading = downloadService.isDownloading(episode.id);
    final progress = downloadService.getProgress(episode.id);
    final isDownloaded = viewModel.isDownloadedSync(episode.id);

    if (isDownloading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          value: progress,
          strokeWidth: 2,
          backgroundColor: const Color(0x3394A3B8),
          color: const Color(0xFF3B82F6),
        ),
      );
    }

    return IconButton(
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(),
      icon: Icon(
        isDownloaded ? Icons.download_done : Icons.download_outlined,
        color: isDownloaded ? const Color(0xFF3B82F6) : const Color(0xFF94A3B8),
        size: 22,
      ),
      onPressed: isDownloaded ? null : () => viewModel.downloadEpisode(episode),
    );
  }
}

// ==================== PLAY LATEST FAB ====================
class _PlayLatestFAB extends StatelessWidget {
  final EpisodesViewModel viewModel;

  const _PlayLatestFAB({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    if (viewModel.episodes.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 108),
      child: FloatingActionButton.extended(
        onPressed: () => viewModel.playLatestEpisode(context),
        backgroundColor: const Color(0xFF3B82F6), // primary-blue
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        icon: const Icon(Icons.play_arrow, color: Colors.white),
        label: const Text(
          'Play Latest',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

// ==================== LOADING INDICATOR ====================
class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: CircularProgressIndicator(
          color: Color(0xFF3B82F6), // primary-blue
          strokeWidth: 2,
        ),
      ),
    );
  }
}
