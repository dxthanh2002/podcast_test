# Phase 04: Auto-play Next Logic

## Overview
Implement auto-play next khi episode hiện tại kết thúc. Hook vào AudioPlayerService để listen completion event.

## Files to Modify

### 1. `lib/features/podcast_player/player_viewmodel.dart`

**Modify `_listenToAudioStreams()` để handle completion**:

```dart
void _listenToAudioStreams() {
  // ... existing streams ...

  // Player state stream → update isPlaying và handle completion
  _subscriptions.add(
    _audioService.playerStateStream.listen((state) {
      if (_disposed) return;
      _isPlaying = state.playing;

      // Handle completion - auto-play next from queue
      if (state.processingState == ProcessingState.completed) {
        _isPlaying = false;
        _currentProgress = 1.0;
        _handleEpisodeCompletion();
      }
      _syncToMiniPlayer();
      notifyListeners();
    }),
  );
}

/// Handle episode completion - auto-play next from queue
Future<void> _handleEpisodeCompletion() async {
  final queueService = QueueService.instance;

  if (queueService.isEmpty) {
    // No more episodes in queue
    debugPrint('Episode completed, queue is empty');
    return;
  }

  // Get next episode from queue
  final nextEpisode = queueService.playNext();
  if (nextEpisode == null) return;

  debugPrint('Auto-playing next episode: ${nextEpisode.title}');

  // Load and play the next episode
  await _loadQueueEpisode(nextEpisode);
}

/// Load episode from queue and start playing
Future<void> _loadQueueEpisode(QueueEpisode episode) async {
  _isLoading = true;
  notifyListeners();

  try {
    // Create Episode model from QueueEpisode
    _currentEpisode = Episode(
      id: episode.id,
      title: episode.title,
      podcastName: episode.podcastName,
      artworkUrl: episode.artworkUrl,
      durationSeconds: episode.durationSeconds,
    );

    _currentSeconds = 0;
    _currentProgress = 0.0;

    // Set audio source and play
    if (episode.audioUrl.isNotEmpty) {
      final audioDuration = await _audioService.setUrl(episode.audioUrl);
      if (audioDuration != null) {
        _totalSeconds = audioDuration.inSeconds;
      }
      await _audioService.play();
    }

    // Extract ambient color
    _extractAmbientColor(episode.artworkUrl);

    // Update queue service with current playing
    QueueService.instance.setCurrentPlaying(episode.id);

  } catch (e) {
    debugPrint('Error loading queue episode: $e');
  } finally {
    _isLoading = false;
    _syncToMiniPlayer();
    notifyListeners();
  }
}
```

### 2. `lib/services/audio_player_service.dart` (Optional Enhancement)

**Add completion callback support**:

```dart
/// Callback when audio completes
VoidCallback? onCompleted;

// In constructor or init, listen to processing state
void _init() {
  _player.processingStateStream.listen((state) {
    if (state == ProcessingState.completed) {
      onCompleted?.call();
    }
  });
}
```

### 3. `lib/features/queue/queue_screen.dart` (Optional)

**Add "Play All" button** (nếu cần):

```dart
// In app bar actions hoặc floating action button
FloatingActionButton(
  onPressed: () {
    final nextEpisode = QueueService.instance.playNext();
    if (nextEpisode != null) {
      Navigator.pushNamed(
        context,
        AppRoutes.mediaPlayer,
        arguments: {'episodeId': nextEpisode.id},
      );
    }
  },
  child: const Icon(Icons.play_arrow),
),
```

## Implementation Steps

1. **Modify PlayerViewModel**
   - Add `_handleEpisodeCompletion()` method
   - Add `_loadQueueEpisode()` method
   - Modify completion handler trong `_listenToAudioStreams()`

2. **Test auto-play**
   - Add episodes to queue
   - Play episode đầu tiên
   - Seek to near end hoặc đợi kết thúc
   - Verify next episode auto-plays

3. **Edge cases**
   - Queue empty → dừng lại
   - Episode load error → skip to next?
   - User manually pauses → không auto-play?

## Behavior Specs

| Scenario | Behavior |
|----------|----------|
| Episode kết thúc, queue có items | Auto-play next from queue |
| Episode kết thúc, queue empty | Dừng lại, không làm gì |
| Next episode load fail | Log error, dừng lại |
| User pause giữa chừng | Không auto-play khi resume? |

## Notes

- Cần đảm bảo audioUrl được lưu đúng khi add to queue
- Xử lý trường hợp next episode không load được
- Cân nhắt việc có nên xóa episode khỏi queue ngay khi bắt đầu play hay khi kết thúc

## Success Criteria

- [ ] Khi episode kết thúc, next episode trong queue tự động phát
- [ ] Nếu queue trống, playback dừng lại
- [ ] UI cập nhật đúng (title, artwork, progress)
- [ ] Mini player cập nhật với episode mới
- [ ] Queue service cập nhật (xóa episode đã phát)

## Related Code

- `lib/services/audio_player_service.dart` - Audio player
- `lib/services/queue_service.dart` - Queue state
- `lib/services/player_state_service.dart` - Mini player sync
