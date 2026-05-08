import 'package:flutter/material.dart';
import '../../navigation/routes.dart';
import '../../services/queue_service.dart';
import '../../theme/colors.dart';
import 'widgets/empty_queue_state.dart';
import 'widgets/queue_list_item.dart';

/// Shows the queue as a modal bottom sheet
void showQueueModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (context) => const QueueModal(),
  );
}

class QueueModal extends StatefulWidget {
  const QueueModal({super.key});

  @override
  State<QueueModal> createState() => _QueueModalState();
}

class _QueueModalState extends State<QueueModal> {
  final QueueService _queueService = QueueService.instance;

  void _showClearQueueDialog(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) => AlertDialog(
        backgroundColor: AppColors.slate800,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Clear Queue',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 22,
          ),
        ),
        content: const Text(
          'Are you sure you want to clear your queue? This action cannot be undone.',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 16,
            height: 1.5,
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.only(left: 8),
            child: ElevatedButton(
              onPressed: () {
                _queueService.clearQueue();
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error.withValues(alpha: 0.1),
                foregroundColor: AppColors.error,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Clear Now',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: anim1.value,
          child: Opacity(
            opacity: anim1.value,
            child: child,
          ),
        );
      },
    );
  }

  void _navigateToPlayer(BuildContext context, QueueEpisode episode) {
    Navigator.of(context).pop();
    Navigator.of(context).pushNamed(
      AppRoutes.mediaPlayer,
      arguments: {
        'title': episode.title,
        'author': episode.podcastName,
        'audioUrl': episode.audioUrl,
      },
    );
  }

  void _playNext(BuildContext context) {
    final nextEpisode = _queueService.playNext();
    if (nextEpisode != null) {
      Navigator.of(context).pop();
      Navigator.of(context).pushNamed(
        AppRoutes.mediaPlayer,
        arguments: {
          'title': nextEpisode.title,
          'author': nextEpisode.podcastName,
          'audioUrl': nextEpisode.audioUrl,
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final maxHeight = screenHeight * 0.85;

    return Container(
      height: maxHeight,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(32),
        ),
      ),
      child: Stack(
        children: [
          // Background Gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.1),
                    AppColors.background,
                  ],
                  stops: const [0.0, 0.3],
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(32),
                ),
              ),
            ),
          ),
          
          Column(
            children: [
              // Handle bar
              Container(
                margin: const EdgeInsets.only(top: 12, bottom: 8),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textTertiary.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 12, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'UP NEXT',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w900,
                              fontSize: 12,
                              letterSpacing: 2.0,
                            ),
                          ),
                          AnimatedBuilder(
                            animation: _queueService,
                            builder: (context, child) {
                              return Text(
                                'Queue (${_queueService.queueLength})',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 22,
                                  letterSpacing: -0.5,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    // Play Next button
                    AnimatedBuilder(
                      animation: _queueService,
                      builder: (context, child) {
                        return IconButton(
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.play_arrow_rounded,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          ),
                          onPressed: _queueService.isEmpty
                              ? null
                              : () => _playNext(context),
                        );
                      },
                    ),

                    // Clear button
                    AnimatedBuilder(
                      animation: _queueService,
                      builder: (context, child) {
                        return IconButton(
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.slate800,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.delete_sweep_rounded,
                              color: AppColors.textPrimary,
                              size: 20,
                            ),
                          ),
                          onPressed: _queueService.isEmpty
                              ? null
                              : () => _showClearQueueDialog(context),
                        );
                      },
                    ),
                    
                    // Close button
                    IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                        size: 24,
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),

              // Content
              Expanded(
                child: AnimatedBuilder(
                  animation: _queueService,
                  builder: (context, child) {
                    if (_queueService.isEmpty) {
                      return const EmptyQueueState();
                    }

                    return ReorderableListView.builder(
                      padding: const EdgeInsets.only(bottom: 40),
                      itemCount: _queueService.queueLength,
                      onReorder: (oldIndex, newIndex) {
                        _queueService.reorder(oldIndex, newIndex);
                      },
                      proxyDecorator: (child, index, animation) {
                        return AnimatedBuilder(
                          animation: animation,
                          builder: (context, child) {
                            return Material(
                              elevation: 12,
                              shadowColor: Colors.black.withValues(alpha: 0.5),
                              color: Colors.transparent,
                              child: child,
                            );
                          },
                          child: child,
                        );
                      },
                      itemBuilder: (context, index) {
                        final episode = _queueService.queue[index];
                        final isPlaying = _queueService.currentPlayingId == episode.id;
                        return Dismissible(
                          key: ValueKey('queue_item_${episode.id}_$index'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 24),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              color: AppColors.error,
                              size: 28,
                            ),
                          ),
                          onDismissed: (_) {
                            _queueService.removeAt(index);
                          },
                          child: QueueListItem(
                            episode: episode,
                            onTap: () => _navigateToPlayer(context, episode),
                            isPlaying: isPlaying,
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

