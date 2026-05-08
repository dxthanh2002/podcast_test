// ================ SCREEN ================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../widgets/podcast_network_image.dart';
import '../../models/podcast.dart';
import 'explore_viewmodel.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late ExploreViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = ExploreViewModel();

    // Initialize data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.loadInitialData();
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
      child: const _ExploreScreenContent(),
    );
  }
}

// ================ SCREEN CONTENT ================
class _ExploreScreenContent extends StatelessWidget {
  const _ExploreScreenContent();

  @override
  Widget build(BuildContext context) {
    return Consumer<ExploreViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF0f172a), // slate-900
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // 1. Header section
                const _Header(),

                // 2. Search section (Removed)

                // 3. Main content with infinite scroll
                Expanded(
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (scrollInfo) {
                      if (!viewModel.isLoading &&
                          scrollInfo.metrics.pixels >=
                              scrollInfo.metrics.maxScrollExtent - 200) {
                        viewModel.loadMore();
                      }
                      return true;
                    },
                    child: const _ContentGrid(),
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

// ================ HEADER WIDGET ================
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withValues(alpha: 0.8),
        border: Border(
          bottom: BorderSide(
            color: const Color(0xFF334155).withValues(alpha: 0.3), // slate-700
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Explore',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
              color: Color(0xFFF1F5F9),
            ),
          ),
        ],
      ),
    );
  }
}

// ================ CONTENT GRID WIDGET ================
class _ContentGrid extends StatelessWidget {
  const _ContentGrid();

  @override
  Widget build(BuildContext context) {
    return Consumer<ExploreViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.isLoading && viewModel.creators.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF3B82F6), // primary
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            // Featured Section
            const _FeaturedSection()
                .animate()
                .fadeIn(duration: 500.ms)
                .slideY(begin: 0.1, curve: Curves.easeOutQuart),

            const SizedBox(height: 24),

            // Categories Section
            const _CategoriesSection()
                .animate()
                .fadeIn(duration: 500.ms, delay: 100.ms)
                .slideY(begin: 0.1, curve: Curves.easeOutQuart),

            const SizedBox(height: 32),

            // Handpicked Section Header
            const _SectionHeader(title: 'HANDPICKED', showViewAll: true)
                .animate()
                .fadeIn(duration: 500.ms, delay: 200.ms)
                .slideY(begin: 0.1, curve: Curves.easeOutQuart),

            const SizedBox(height: 16),

            // Creators Grid (Handpicked section)
            GridView.builder(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 0.65,
              ),
              itemCount: viewModel.creators.length,
              itemBuilder: (context, index) {
                final creator = viewModel.creators[index];
                return _CreatorGridCard(
                  creator: creator,
                  onTap: () => viewModel.onShowEpisodes(context, creator.id),
                ).animate().fadeIn(duration: 400.ms, delay: (100 * (index % 6)).ms).slideY(begin: 0.2, curve: Curves.easeOutQuart);
              },
            ),

            // Loading indicator for pagination
            if (viewModel.isLoading && viewModel.creators.isNotEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
                ),
              ),

            SizedBox(height: MediaQuery.of(context).padding.bottom + 120),
          ],
        );
      },
    );
  }
}

// ================ FEATURED SECTION ================
class _FeaturedSection extends StatelessWidget {
  const _FeaturedSection();

  @override
  Widget build(BuildContext context) {
    return Consumer<ExploreViewModel>(
      builder: (context, viewModel, child) {
        final featured = viewModel.featuredContent;

        return Container(
          margin: const EdgeInsets.only(top: 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                // Background Image
                PodcastNetworkImage(
                  imageUrl: featured['imageUrl'] ?? '',
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
                // Gradient Overlay
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        const Color(0xFF0f172a).withValues(alpha: 0.9),
                      ],
                    ),
                  ),
                ),
                // Content
                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Color(0xFF3B82F6),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'FOR YOU TODAY',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                              color: Color(0xFF3B82F6),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      RichText(
                        text: TextSpan(
                          text: 'The Daily ',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                          ),
                          children: [
                            TextSpan(
                              text: 'Focus',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontStyle: FontStyle.italic,
                                color: Color(0xFF3B82F6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        featured['subtitle'],
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF94a3b8),
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF3B82F6),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.play_arrow,
                                color: Colors.white,
                                size: 18,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'LISTEN NOW',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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

// ================ CATEGORIES SECTION ================
class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection();

  @override
  Widget build(BuildContext context) {
    return Consumer<ExploreViewModel>(
      builder: (context, viewModel, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeader(title: 'CATEGORIES', showArrow: true),
            const SizedBox(height: 16),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: viewModel.categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final category = viewModel.categories[index];
                  return GestureDetector(
                    onTap: () => viewModel.filterByCategory(category['name']!),
                    child: Container(
                      width: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1e293b).withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF334155).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _getIconForCategory(category['icon']!),
                            color: const Color(0xFF3B82F6),
                            size: 28,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            category['name']!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFFcbd5e1), // slate-300
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  IconData _getIconForCategory(String iconName) {
    switch (iconName) {
      case 'filter_vintage':
        return Icons.spa;
      case 'bolt':
        return Icons.bolt;
      case 'auto_stories':
        return Icons.auto_stories;
      case 'music_note':
        return Icons.music_note;
      case 'nature':
        return Icons.nature;
      case 'self_improvement':
        return Icons.self_improvement;
      default:
        return Icons.category;
    }
  }
}

// ================ SECTION HEADER ================
class _SectionHeader extends StatelessWidget {
  final String title;
  final bool showViewAll;
  final bool showArrow;

  const _SectionHeader({
    required this.title,
    this.showViewAll = false,
    this.showArrow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: Color(0xFF64748b), // slate-500
          ),
        ),
        if (showViewAll)
          const Text(
            'VIEW ALL',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3B82F6),
            ),
          ),
        if (showArrow)
          const Icon(
            Icons.arrow_forward_ios,
            color: Color(0xFF64748b),
            size: 16,
          ),
      ],
    );
  }
}

// ================ CREATOR GRID CARD ================
class _CreatorGridCard extends StatelessWidget {
  final Podcast creator;
  final VoidCallback onTap;

  const _CreatorGridCard({required this.creator, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Square Artwork
          AspectRatio(
            aspectRatio: 1,
            child: Hero(
              tag: 'podcast-cover-${creator.id}',
              child: PodcastNetworkImage(
                imageUrl: creator.imageUrl,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Title
          Expanded(
            child: Text(
              creator.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
