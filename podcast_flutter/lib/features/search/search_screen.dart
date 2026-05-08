import 'package:flutter/material.dart';
import 'package:podcast_flutter/features/search/search_viewmodel.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../widgets/podcast_network_image.dart';

// ==================== SEARCH & IMPORT SCREEN ====================
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late SearchViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = SearchViewModel();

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
      child: const _SearchScreenContent(),
    );
  }
}

class _SearchScreenContent extends StatelessWidget {
  const _SearchScreenContent();

  @override
  Widget build(BuildContext context) {
    return Consumer<SearchViewModel>(
      builder: (context, viewModel, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF0F172A), // background-dark
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                // Header with Search Bar
                _Header(viewModel: viewModel),

                // Main Content (Quick Actions + Results)
                Expanded(child: _MainContent(viewModel: viewModel)),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ==================== HEADER WIDGET ====================
class _Header extends StatelessWidget {
  final SearchViewModel viewModel;

  const _Header({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A).withValues(alpha: 0.8),
            border: Border(
              bottom: BorderSide(
                color: const Color(
                  0xFF334155,
                ).withValues(alpha: 0.3), // slate-700
              ),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Search & Import',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: -0.5,
                  color: Color(0xFFF1F5F9), // slate-100
                ),
              ),
            ],
          ),
        ),

        // Large Search Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(
                0xFF1e293b,
              ).withValues(alpha: 0.6), // slate-800
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(
                  0xFF334155,
                ).withValues(alpha: 0.3), // slate-700
              ),
            ),
            child: TextField(
              controller: viewModel.searchController,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search podcasts, creators, or files...',
                hintStyle: const TextStyle(
                  color: Color(0xFF64748b), // slate-500
                  fontWeight: FontWeight.w300,
                ),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Color(0xFF64748b),
                  size: 20,
                ),
                suffixIcon: viewModel.hasActiveSearch
                    ? IconButton(
                        onPressed: viewModel.clearSearch,
                        icon: const Icon(
                          Icons.close,
                          color: Color(0xFF64748b),
                          size: 18,
                        ),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              onChanged: viewModel.onSearchChanged,
            ),
          ),
        ),
      ],
    );
  }
}

// ==================== MAIN CONTENT ====================
class _MainContent extends StatelessWidget {
  final SearchViewModel viewModel;

  const _MainContent({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).padding.bottom + 120,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick Actions Section
          _QuickActions(viewModel: viewModel)
              .animate()
              .fadeIn(duration: 500.ms)
              .slideY(begin: 0.1, curve: Curves.easeOutQuart),
          const SizedBox(height: 40),

          // Results Header
          Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    viewModel.hasActiveSearch
                        ? 'SEARCH RESULTS'
                        : 'RECENTLY FOLLOWED',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                      color: Color(0xFF64748B), // slate-500
                    ),
                  ),
                ],
              )
              .animate()
              .fadeIn(duration: 500.ms, delay: 100.ms)
              .slideY(begin: 0.1, curve: Curves.easeOutQuart),
          const SizedBox(height: 16),

          // Results List
          if (viewModel.isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(
                  color: Color(0xFF3B82F6), // primary
                ),
              ),
            )
          else if (viewModel.needsLongerQuery)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Enter at least 2 characters to search',
                  style: TextStyle(color: Color(0xFF94A3B8)),
                ),
              ),
            )
          else if (viewModel.filteredDiscoveries.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  viewModel.hasActiveSearch
                      ? 'No podcasts matched your search'
                      : 'Followed podcasts will appear here',
                  style: const TextStyle(color: Color(0xFF94A3B8)),
                ),
              ),
            )
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: viewModel.filteredDiscoveries.length,
              itemBuilder: (context, index) {
                final discovery = viewModel.filteredDiscoveries[index];
                return _DiscoveryTile(
                      discovery: discovery,
                      isFollowing: viewModel.isFollowing(discovery.podcastId),
                      onAdd: () => viewModel.addDiscovery(discovery.podcastId),
                    )
                    .animate()
                    .fadeIn(duration: 400.ms, delay: (50 * (index % 10)).ms)
                    .slideY(begin: 0.1, curve: Curves.easeOutQuart);
              },
            ),
        ],
      ),
    );
  }
}

// ==================== QUICK ACTIONS ====================
class _QuickActions extends StatelessWidget {
  final SearchViewModel viewModel;
  const _QuickActions({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'QUICK ACTIONS',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            letterSpacing: 1,
            color: Color(0xFF64748B), // slate-500
          ),
        ),
        const SizedBox(height: 16),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.rss_feed,
                  iconColor: Colors.orange,
                  label: 'Add RSS Link',
                  onTap: () => viewModel.onShowImportRSS(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.upload_file,
                  iconColor: Colors.blue,
                  label: 'Import Audio',
                  onTap: () => viewModel.importAudioFile(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickActionButton(
                  icon: Icons.link,
                  iconColor: Colors.green,
                  label: 'Paste URL',
                  onTap: () => viewModel.onShowPasteUrl(context),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ==================== QUICK ACTION BUTTON ====================
class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B), // surface-dark
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0x80334155), // slate-700 with 50% opacity
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Color(0xFFCBD5E1), // slate-300
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== DISCOVERY TILE ====================
class _DiscoveryTile extends StatelessWidget {
  final Discovery discovery;
  final bool isFollowing;
  final VoidCallback onAdd;

  const _DiscoveryTile({
    required this.discovery,
    required this.isFollowing,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0x331E293B), // surface-dark with 20% opacity
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0x80334155), // slate-800 with 50% opacity
        ),
      ),
      child: Row(
        children: [
          // Thumbnail
          PodcastNetworkImage(
            imageUrl: discovery.thumbnailUrl,
            width: 56,
            height: 56,
            borderRadius: BorderRadius.circular(8),
          ),
          const SizedBox(width: 16),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  discovery.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFF1F5F9), // slate-100
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  discovery.creator,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF94A3B8), // slate-400
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          // Add button
          Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: isFollowing
                  ? const Color(0x1A3B82F6)
                  : const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: isFollowing
                    ? const Color(0x663B82F6)
                    : const Color(0x80334155),
              ),
            ),
            child: InkWell(
              onTap: isFollowing ? null : onAdd,
              child: Center(
                child: Text(
                  isFollowing ? 'Following' : 'Follow',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: isFollowing
                        ? const Color(0xFF60A5FA)
                        : const Color(0xFFCBD5E1),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
