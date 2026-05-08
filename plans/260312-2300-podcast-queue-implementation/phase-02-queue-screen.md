# Phase 02: Queue Screen UI

## Overview
Tạo QueueScreen với full UI: Now Playing card, draggable queue list, swipe to delete, empty state.

## Files to Create

### 1. `lib/features/queue/queue_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../navigation/routes.dart';
import '../../../services/queue_service.dart';
import '../../../widgets/podcast_network_image.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: QueueService.instance,
      child: const _QueueScreenContent(),
    );
  }
}

class _QueueScreenContent extends StatelessWidget {
  const _QueueScreenContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: _buildAppBar(context),
      body: Consumer<QueueService>(
        builder: (context, service, child) {
          if (service.isEmpty) {
            return const _EmptyQueueState();
          }
          return _QueueList(
            queue: service.queue,
            onReorder: service.reorder,
            onRemove: service.removeAt,
            onEpisodeTap: (episode) => _playEpisode(context, episode),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: const Color(0xFF0F172A),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Color(0xFFCBD5E1)),
        onPressed: () => Navigator.pop(context),
      ),
      title: Consumer<QueueService>(
        builder: (context, service, child) {
          return Text(
            'QUEUE (${service.queueLength})',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
              color: Color(0xFFF1F5F9),
            ),
          );
        },
      ),
      centerTitle: true,
      actions: [
        Consumer<QueueService>(
          builder: (context, service, child) {
            if (service.isEmpty) return const SizedBox.shrink();
            return PopupMenuButton(
              icon: const Icon(Icons.more_vert, color: Color(0xFFCBD5E1)),
              color: const Color(0xFF1E293B),
              itemBuilder: (context) => [
                PopupMenuItem(
                  onTap: () => _showClearConfirmation(context),
                  child: const Row(
                    children: [
                      Icon(Icons.clear_all, color: Color(0xFF94A3B8)),
                      SizedBox(width: 12),
                      Text(
                        'Clear Queue',
                        style: TextStyle(color: Color(0xFFF1F5F9)),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  void _showClearConfirmation(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          title: const Text(
            'Clear Queue?',
            style: TextStyle(color: Color(0xFFF1F5F9)),
          ),
          content: const Text(
            'All episodes will be removed from your queue.',
            style: TextStyle(color: Color(0xFF94A3B8)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL'),
            ),
            TextButton(
              onPressed: () {
                QueueService.instance.clearQueue();
                Navigator.pop(context);
              },
              child: const Text(
                'CLEAR',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );
    });
  }

  void _playEpisode(BuildContext context, QueueEpisode episode) {
    Navigator.pushNamed(
      context,
      AppRoutes.mediaPlayer,
      arguments: {'episodeId': episode.id},
    );
  }
}
```

### 2. `lib/features/queue/widgets/queue_list.dart`

```dart
import 'package:flutter/material.dart';
import '../../../services/queue_service.dart';
import 'now_playing_card.dart';
import 'queue_list_item.dart';

class _QueueList extends StatelessWidget {
  final List<QueueEpisode> queue;
  final Function(int, int) onReorder;
  final Function(int) onRemove;
  final Function(QueueEpisode) onEpisodeTap;

  const _QueueList({
    required this.queue,
    required this.onReorder,
    required this.onRemove,
    required this.onEpisodeTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Now Playing Section (nếu có)
        // TODO: Show now playing card

        // Section Header
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Row(
            children: [
              Text(
                'NEXT UP',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  color: const Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ),

        // Queue List
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            itemCount: queue.length,
            onReorder: onReorder,
            itemBuilder: (context, index) {
              final episode = queue[index];
              return Dismissible(
                key: ValueKey('queue_${episode.id}_$index'),
                direction: DismissDirection.endToStart,
                background: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.red),
                ),
                onDismissed: (_) => onRemove(index),
                child: QueueListItem(
                  episode: episode,
                  onTap: () => onEpisodeTap(episode),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
```

### 3. `lib/features/queue/widgets/queue_list_item.dart`

```dart
import 'package:flutter/material.dart';
import '../../../services/queue_service.dart';
import '../../../widgets/podcast_network_image.dart';

class QueueListItem extends StatelessWidget {
  final QueueEpisode episode;
  final VoidCallback onTap;

  const QueueListItem({
    super.key,
    required this.episode,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0x20334155),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Drag Handle
              const Icon(
                Icons.drag_handle,
                color: Color(0xFF64748B),
                size: 20,
              ),
              const SizedBox(width: 12),

              // Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: PodcastNetworkImage(
                  imageUrl: episode.artworkUrl,
                  width: 56,
                  height: 56,
                  placeholderIcon: Icons.music_note,
                ),
              ),
              const SizedBox(width: 16),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      episode.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFF1F5F9),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${episode.podcastName} • ${_formatDuration(episode.durationSeconds)}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF94A3B8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final hours = minutes ~/ 60;
    if (hours > 0) {
      return '${hours}h ${minutes % 60}m';
    }
    return '${minutes}m';
  }
}
```

### 4. `lib/features/queue/widgets/empty_queue_state.dart`

```dart
import 'package:flutter/material.dart';

class _EmptyQueueState extends StatelessWidget {
  const _EmptyQueueState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.queue_music_outlined,
            size: 80,
            color: const Color(0xFF475569),
          ),
          const SizedBox(height: 24),
          const Text(
            'Your queue is empty',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF1F5F9),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Add episodes from the player',
            style: TextStyle(
              fontSize: 14,
              color: Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }
}
```

## Implementation Steps

1. **Create directory structure**
   ```
   lib/features/queue/
   ├── queue_screen.dart
   └── widgets/
       ├── queue_list_item.dart
       └── empty_queue_state.dart
   ```

2. **Implement QueueScreen**
   - AppBar với queue count
   - Back button
   - Clear queue menu

3. **Implement QueueListItem**
   - Drag handle (≡)
   - Thumbnail
   - Title + podcast name
   - Duration

4. **Implement EmptyQueueState**
   - Center icon
   - Title + subtitle

5. **Add ReorderableListView**
   - Drag to reorder
   - Swipe to dismiss

6. **Test UI**
   - Empty state
   - With items
   - Reorder behavior
   - Swipe to delete

## Design Specs

| Element | Value |
|---------|-------|
| Background | `0xFF0F172A` |
| Card | `0xFF1E293B` |
| Border | `0x20334155` |
| Text Primary | `0xFFF1F5F9` |
| Text Secondary | `0xFF94A3B8` |
| Card Border Radius | 16px |
| Thumbnail Border Radius | 12px |
| Card Padding | 16px |
| List Spacing | 12px |

## Success Criteria

- [ ] Queue screen hiển thị đúng
- [ ] Empty state khi queue trống
- [ ] List items có drag handle
- [ ] Swipe to delete hoạt động
- [ ] Reorder hoạt động
- [ ] UI consistent với app theme

## Related Code

- `lib/features/podcast_player/modals/upnext_modal.dart` - UI reference
- `lib/theme/colors.dart` - Color palette
