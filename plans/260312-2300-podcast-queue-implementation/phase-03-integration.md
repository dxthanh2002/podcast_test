# Phase 03: Bubble & Mini Player Integration

## Overview
Modify FloatingBubble và MiniPlayerBar để tích hợp với queue feature.

## Files to Modify

### 1. `lib/widgets/floating_bubble.dart`

**Change**: `_onTap()` mở QueueScreen thay vì MediaPlayerScreen

```dart
void _onTap() {
  // OLD: Navigator.pushNamed(context, AppRoutes.mediaPlayer);
  // NEW: Navigate to queue screen
  Navigator.pushNamed(context, AppRoutes.queue);
}
```

**Full file changes**:
```dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../navigation/routes.dart';  // Ensure AppRoutes.queue exists
import '../services/bubble_service.dart';

// ... existing code ...

void _onTap() {
  Navigator.pushNamed(context, AppRoutes.queue);
}
```

### 2. `lib/features/podcast_player/mini_player_bar.dart`

**Change**: Implement queue icon onPressed để add current episode vào queue

**In `_ActionButtons` class, thay đổi queue icon**:

```dart
// Queue / Up Next
_MiniIconButton(
  icon: Icons.playlist_play_rounded,
  onPressed: () {
    // Add current episode to queue
    _addCurrentToQueue(context);
  },
),
```

**Add method `_addCurrentToQueue`**:

```dart
void _addCurrentToQueue(BuildContext context) {
  final queueService = QueueService.instance;

  // Check if already in queue
  if (queueService.contains(state.episodeId!)) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Episode already in queue'),
        duration: Duration(seconds: 2),
      ),
    );
    return;
  }

  // Create QueueEpisode from current state
  final queueEpisode = QueueEpisode(
    id: state.episodeId!,
    title: state.episodeTitle ?? 'Unknown',
    podcastName: state.podcastName ?? 'Unknown Podcast',
    artworkUrl: state.artworkUrl ?? '',
    durationSeconds: 0, // Will be updated when played
    audioUrl: '', // Need to get from Episode model
  );

  queueService.addToQueue(queueEpisode);

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('Added to queue: ${state.episodeTitle}'),
      duration: const Duration(seconds: 2),
      action: SnackBarAction(
        label: 'VIEW',
        onPressed: () {
          Navigator.pushNamed(context, AppRoutes.queue);
        },
      ),
    ),
  );
}
```

### 3. `lib/navigation/routes.dart`

**Add queue route constant**:

```dart
class AppRoutes {
  static const String navigator = '/navigator';
  static const String onboard = '/onboard';
  static const String login = '/login';
  static const String explore = '/explore';
  static const String search = '/search';
  static const String myLibrary = '/myLibrary';
  static const String setting = '/setting';
  static const String episodes = '/episodes';
  static const String mediaPlayer = '/mediaPlayer';

  // NEW: Queue route
  static const String queue = '/queue';
}
```

### 4. `lib/navigation/router.dart`

**Add queue route handler**:

```dart
import '../features/queue/queue_screen.dart';  // Add import

// In route generation:
Route<dynamic> generateRoute(RouteSettings settings) {
  switch (settings.name) {
    // ... existing routes ...

    case AppRoutes.queue:
      return MaterialPageRoute(
        builder: (_) => const QueueScreen(),
      );

    default:
      return MaterialPageRoute(
        builder: (_) => const Scaffold(
          body: Center(child: Text('Route not found')),
        ),
      );
  }
}
```

### 5. Update `PlayerStateService` (Optional)

**Add queue count to PlayerStateService** để MiniPlayerBar hiển thị:

```dart
class PlayerStateService extends ChangeNotifier {
  // ... existing code ...

  // Listen to queue service for count
  int get queueCount => QueueService.instance.queueLength;

  // Call this when queue changes
  void updateQueueCount() {
    notifyListeners();
  }
}
```

## Implementation Steps

1. **Add route constant**
   - Edit `lib/navigation/routes.dart`
   - Add `static const String queue = '/queue';`

2. **Add route handler**
   - Edit `lib/navigation/router.dart`
   - Import QueueScreen
   - Add case for AppRoutes.queue

3. **Modify FloatingBubble**
   - Edit `lib/widgets/floating_bubble.dart`
   - Change `_onTap()` to navigate to queue

4. **Modify MiniPlayerBar**
   - Edit `lib/features/podcast_player/mini_player_bar.dart`
   - Implement `_addCurrentToQueue()`
   - Show SnackBar confirmation
   - Handle duplicate check

5. **Test integration**
   - Bubble tap opens queue
   - Mini player list icon adds to queue
   - SnackBar shows confirmation
   - View action navigates to queue

## Notes

- Cần lấy đầy đủ thông tin episode (audioUrl, duration) khi add to queue
- Có thể cần modify MiniPlayerBar để có access đầy đủ episode data
- Xử lý trường hợp episode đã có trong queue

## Success Criteria

- [ ] FloatingBubble tap mở QueueScreen
- [ ] Mini player list icon add episode vào queue
- [ ] SnackBar hiển thị confirmation
- [ ] SnackBar có action "VIEW" để mở queue
- [ ] Duplicate episode được xử lý
