# Phase 01: Queue Service Implementation

## Overview
Tạo QueueService singleton để quản lý state của queue. Service này sẽ dùng ChangeNotifier để UI có thể listen và rebuild khi queue thay đổi.

## Files to Create

### 1. `lib/services/queue_service.dart`

```dart
import 'package:flutter/material.dart';
import '../models/episode.dart';

/// Episode model for queue items
class QueueEpisode {
  final String id;
  final String title;
  final String podcastName;
  final String artworkUrl;
  final int durationSeconds;
  final String audioUrl;
  final int? podcastId;

  QueueEpisode({
    required this.id,
    required this.title,
    required this.podcastName,
    required this.artworkUrl,
    required this.durationSeconds,
    required this.audioUrl,
    this.podcastId,
  });

  factory QueueEpisode.fromEpisode(Episode episode) {
    return QueueEpisode(
      id: episode.id.toString(),
      title: episode.title,
      podcastName: episode.podcastTitle ?? 'Unknown Podcast',
      artworkUrl: episode.imageUrl ?? '',
      durationSeconds: episode.audioLengthSeconds ?? 0,
      audioUrl: episode.audioUrl,
      podcastId: episode.podcastId,
    );
  }
}

/// Singleton service quản lý queue
class QueueService extends ChangeNotifier {
  QueueService._();
  static final QueueService _instance = QueueService._();
  static QueueService get instance => _instance;

  final List<QueueEpisode> _queue = [];
  String? _currentPlayingId;

  // Getters
  List<QueueEpisode> get queue => List.unmodifiable(_queue);
  int get queueLength => _queue.length;
  bool get isEmpty => _queue.isEmpty;
  bool get isNotEmpty => _queue.isNotEmpty;
  String? get currentPlayingId => _currentPlayingId;

  /// Add episode to end of queue
  void addToQueue(QueueEpisode episode) {
    _queue.add(episode);
    notifyListeners();
  }

  /// Remove episode at index
  void removeAt(int index) {
    if (index >= 0 && index < _queue.length) {
      _queue.removeAt(index);
      notifyListeners();
    }
  }

  /// Reorder episodes
  void reorder(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= _queue.length) return;
    if (newIndex < 0 || newIndex > _queue.length) return;

    final item = _queue.removeAt(oldIndex);
    _queue.insert(newIndex, item);
    notifyListeners();
  }

  /// Clear all queue
  void clearQueue() {
    _queue.clear();
    notifyListeners();
  }

  /// Get next episode to play
  QueueEpisode? playNext() {
    if (_queue.isEmpty) return null;

    final next = _queue.removeAt(0);
    _currentPlayingId = next.id;
    notifyListeners();
    return next;
  }

  /// Set currently playing episode id
  void setCurrentPlaying(String? episodeId) {
    _currentPlayingId = episodeId;
    notifyListeners();
  }

  /// Check if episode is already in queue
  bool contains(String episodeId) {
    return _queue.any((e) => e.id == episodeId);
  }
}
```

## Implementation Steps

1. **Create file structure**
   ```
   lib/services/queue_service.dart
   ```

2. **Implement QueueEpisode model**
   - Copy từ code trên
   - Đảm bảo có factory constructor từ Episode model

3. **Implement QueueService singleton**
   - ChangeNotifier base class
   - Private constructor `_()`
   - Static instance getter

4. **Add methods**
   - `addToQueue()` - Thêm vào cuối
   - `removeAt()` - Xóa theo index
   - `reorder()` - Thay đổi thứ tự
   - `clearQueue()` - Xóa tất cả
   - `playNext()` - Lấy bài tiếp theo và xóa khỏi queue
   - `contains()` - Check trùng

5. **Test service**
   - Thêm unit test cơ bản (optional)
   - Verify singleton behavior

## Integration Points

- **Provider registration**: Thêm vào `main.dart` hoặc root widget
- **MiniPlayerBar**: Listen to QueueService để hiển thị queue count
- **PlayerViewModel**: Call playNext() khi episode kết thúc

## Success Criteria

- [ ] QueueService singleton hoạt động đúng
- [ ] All methods notify listeners
- [ ] QueueEpisode model compatible với Episode model
- [ ] Không có memory leaks

## Related Code

- `lib/models/episode.dart` - Episode model
- `lib/services/player_state_service.dart` - Similar pattern

## Notes

- Queue chỉ lưu trong memory (không persist)
- Không xử lý duplicate episodes (cho phép trùng)
