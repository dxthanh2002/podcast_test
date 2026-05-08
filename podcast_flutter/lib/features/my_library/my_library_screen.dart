import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../navigation/routes.dart';
import '../../widgets/podcast_network_image.dart';
import '../../services/youtube_download_service.dart';
import '../../services/database/app_database.dart';
import 'my_library_viewmodel.dart';

class MyLibraryScreen extends StatefulWidget {
  const MyLibraryScreen({super.key});

  @override
  State<MyLibraryScreen> createState() => _MyLibraryScreenState();
}

class _MyLibraryScreenState extends State<MyLibraryScreen> {
  late MyLibraryViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = MyLibraryViewModel();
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
      child: Scaffold(
        backgroundColor: const Color(0xFF0F172A), // slate-900
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          title: const Text(
            'My Library',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.add_circle_outline, color: Colors.white),
              onPressed: () => _viewModel.addNewPodcast(),
            ),
            IconButton(
              icon: const Icon(Icons.search, color: Colors.white),
              onPressed: () {},
            ),
          ],
        ),
        body: Column(
          children: [
            // Custom Tab Bar
            const _LibraryTabBar(),

            // Tab Content
            Expanded(
              child: Consumer<MyLibraryViewModel>(
                builder: (context, viewModel, child) {
                  if (viewModel.currentTab == LibraryTab.subscriptions) {
                    if (viewModel.isLoading &&
                        viewModel.subscriptions.isEmpty) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF3B82F6),
                        ),
                      );
                    }
                    return const _SubscriptionsContent();
                  } else if (viewModel.currentTab == LibraryTab.downloads) {
                    return const _DownloadsContent();
                  } else if (viewModel.currentTab == LibraryTab.local) {
                    return const _LocalContent();
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================ TAB BAR ================
class _LibraryTabBar extends StatelessWidget {
  const _LibraryTabBar();

  @override
  Widget build(BuildContext context) {
    return Consumer<MyLibraryViewModel>(
      builder: (context, viewModel, child) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            children: [
              _TabItem(
                title: 'Following',
                isSelected: viewModel.currentTab == LibraryTab.subscriptions,
                onTap: () => viewModel.switchTab(LibraryTab.subscriptions),
              ),
              const SizedBox(width: 24),
              _TabItem(
                title: 'Downloads',
                isSelected: viewModel.currentTab == LibraryTab.downloads,
                onTap: () => viewModel.switchTab(LibraryTab.downloads),
              ),
              const SizedBox(width: 24),
              _TabItem(
                title: 'Files',
                isSelected: viewModel.currentTab == LibraryTab.local,
                onTap: () => viewModel.switchTab(LibraryTab.local),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TabItem extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabItem({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.white : const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 4),
          if (isSelected)
            Container(
              width: 20,
              height: 3,
              decoration: BoxDecoration(
                color: const Color(0xFF3B82F6),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
        ],
      ),
    );
  }
}

// ================ SUBSCRIPTIONS CONTENT ================
class _SubscriptionsContent extends StatelessWidget {
  const _SubscriptionsContent();

  @override
  Widget build(BuildContext context) {
    return Consumer<MyLibraryViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.subscriptions.isEmpty) {
          return const _EmptyState(
            icon: Icons.rss_feed_rounded,
            title: 'Nothing Followed Yet',
            message:
                'Find your favorite podcasts and\nfollow them from Search.',
          );
        }

        return RefreshIndicator(
          onRefresh: () => viewModel.loadInitialData(),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Recent Episodes
              if (viewModel.recentEpisodes.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Recent Episodes',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    TextButton(
                      onPressed: () => viewModel.seeAllRecent(),
                      child: const Text(
                        'See All',
                        style: TextStyle(color: Color(0xFF3B82F6)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 220,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: viewModel.recentEpisodes.length,
                    itemBuilder: (context, index) {
                      final ep = viewModel.recentEpisodes[index];
                      return _RecentEpisodeCard(episode: ep);
                    },
                  ),
                ),
                const SizedBox(height: 32),
              ],

              // Podcast Grid
              const Text(
                'Podcasts You Follow',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              _PodcastGrid(podcasts: viewModel.subscriptions),
            ],
          ),
        );
      },
    );
  }
}

// ================ DOWNLOADS CONTENT ================
class _DownloadsContent extends StatelessWidget {
  const _DownloadsContent();

  @override
  Widget build(BuildContext context) {
    return Consumer<MyLibraryViewModel>(
      builder: (context, viewModel, child) {
        final ytDownloads = viewModel.ytDownloads;
        final podcastDownloads = viewModel.downloadedPodcasts;

        if (ytDownloads.isEmpty && podcastDownloads.isEmpty) {
          return const _EmptyState(
            icon: Icons.download_rounded,
            title: 'No Downloads Yet',
            message:
                'Podcast episodes you download for offline\nlistening will appear here.',
          );
        }

        return ListView(
          padding: const EdgeInsets.all(24),
          children: [
            if (podcastDownloads.isNotEmpty) ...[
              const Text(
                'Podcast Downloads',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.75,
                ),
                itemCount: podcastDownloads.length,
                itemBuilder: (context, index) {
                  final p = podcastDownloads[index];
                  return _DownloadedPodcastCard(podcast: p);
                },
              ),
              const SizedBox(height: 32),
            ],
            if (ytDownloads.isNotEmpty) ...[
              Text(
                'YouTube Downloads (${ytDownloads.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              // Download cards
              ...ytDownloads.map(
                (d) => _YtDownloadCard(
                  download: d,
                  onDelete: () =>
                      viewModel.deleteYtDownloadItem(d.id, d.filePath),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ================ DOWNLOADED PODCAST CARD ================
class _DownloadedPodcastCard extends StatelessWidget {
  final DownloadedPodcast podcast;

  const _DownloadedPodcastCard({required this.podcast});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.offlineEpisodes,
          arguments: podcast,
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Hero(
              tag: 'podcast-cover-${podcast.id}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: PodcastNetworkImage(
                  imageUrl: podcast.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            podcast.title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            podcast.author,
            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

// ================ LOCAL CONTENT ================
class _LocalContent extends StatelessWidget {
  const _LocalContent();

  @override
  Widget build(BuildContext context) {
    return Consumer<MyLibraryViewModel>(
      builder: (context, viewModel, child) {
        final localFiles = viewModel.localAudioFiles;

        if (localFiles.isEmpty) {
          return const _EmptyState(
            icon: Icons.audio_file_rounded,
            title: 'No Files Yet',
            message:
                'Import your own audio files from\nthe Plus button in Search tab.',
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(24),
          itemCount: localFiles.length,
          itemBuilder: (context, index) {
            final file = localFiles[index];
            return _LocalFileTile(file: file);
          },
        );
      },
    );
  }
}

// ================ WIDGETS ================

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Color(0xFF1E293B),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 48, color: const Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFF94A3B8), height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _PodcastGrid extends StatelessWidget {
  final List<Podcast> podcasts;

  const _PodcastGrid({required this.podcasts});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 24,
        childAspectRatio: 0.75,
      ),
      itemCount: podcasts.length,
      itemBuilder: (context, index) {
        final p = podcasts[index];
        return _PodcastCard(podcast: p);
      },
    );
  }
}

class _PodcastCard extends StatelessWidget {
  final Podcast podcast;

  const _PodcastCard({required this.podcast});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.episodes,
          arguments: int.parse(podcast.id),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                Hero(
                  tag: 'podcast-cover-${podcast.id}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: PodcastNetworkImage(
                      imageUrl: podcast.imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                    ),
                  ),
                ),
                if (podcast.isNew)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3B82F6),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'NEW',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            podcast.title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            podcast.author,
            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _RecentEpisodeCard extends StatelessWidget {
  final Episode episode;

  const _RecentEpisodeCard({required this.episode});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1,
              child: Stack(
                children: [
                  PodcastNetworkImage(
                    imageUrl: episode.imageUrl,
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: LinearProgressIndicator(
                      value: episode.progress,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF3B82F6),
                      ),
                      minHeight: 4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            episode.title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            '${episode.duration} left',
            style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
          ),
        ],
      ),
    );
  }
}

class _YtDownloadCard extends StatelessWidget {
  final YtDownload download;
  final VoidCallback onDelete;

  const _YtDownloadCard({required this.download, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key('yt_${download.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: Colors.redAccent,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(
            context,
            AppRoutes.mediaPlayer,
            arguments: {
              'audioUrl': download.filePath,
              'title': download.title,
              'author': download.author,
              'imageUrl': download.thumbnailUrl,
              'isLocal': true,
            },
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  width: 80,
                  height: 45,
                  child: download.thumbnailUrl.isNotEmpty
                      ? PodcastNetworkImage(
                          imageUrl: download.thumbnailUrl,
                          fit: BoxFit.cover,
                        )
                      : Container(color: const Color(0xFF1E293B)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      download.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${download.author} • ${YoutubeDownloadService.formatFileSize(download.fileSize)}${download.duration.isNotEmpty ? ' • ${download.duration}' : ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.play_circle_fill,
                  color: Color(0xFF3B82F6),
                  size: 32,
                ),
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.mediaPlayer,
                    arguments: {
                      'audioUrl': download.filePath,
                      'title': download.title,
                      'author': download.author,
                      'imageUrl': download.thumbnailUrl,
                      'isLocal': true,
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LocalFileTile extends StatelessWidget {
  final Map<String, dynamic> file;

  const _LocalFileTile({required this.file});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF334155),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.audio_file, color: Color(0xFF3B82F6)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file['title'] ?? 'Unknown',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  file['author'] ?? 'Imported File',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.play_arrow_rounded, color: Colors.white),
            onPressed: () {
              Navigator.pushNamed(
                context,
                AppRoutes.mediaPlayer,
                arguments: {
                  'audioUrl': file['audioUrl'],
                  'title': file['title'],
                  'author': file['author'],
                  'isLocal': true,
                },
              );
            },
          ),
        ],
      ),
    );
  }
}
