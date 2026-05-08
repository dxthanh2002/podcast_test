# Implementation Plan: Podcast Queue Feature

## Overview

Implement tính năng queue cho podcast app, cho phép user quản lý danh sách phát và tự động phát tiếp các episode.

**Status**: ✅ Completed
**Priority**: High
**Estimated Effort**: 2-3 days

---

## Phases

| Phase | Description | Status | File |
|-------|-------------|--------|------|
| 01 | Queue Service Implementation | ✅ Completed | [phase-01-queue-service.md](./phase-01-queue-service.md) |
| 02 | Queue Screen UI | ✅ Completed | [phase-02-queue-screen.md](./phase-02-queue-screen.md) |
| 03 | Bubble & Mini Player Integration | ✅ Completed | [phase-03-integration.md](./phase-03-integration.md) |
| 04 | Auto-play Next Logic | ✅ Completed | [phase-04-autoplay.md](./phase-04-autoplay.md) |

---

## Key Requirements

1. **Bubble tap** → Mở Queue Screen (thay vì Player)
2. **Mini player list icon** → Add episode hiện tại vào queue (cuối)
3. **Tap episode trong queue** → Phát ngay episode đó
4. **Auto-play** → Tự động phát tiếp khi episode kết thúc
5. **Không giới hạn** số lượng queue items

---

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        QueueService                          │
│  (Singleton - ChangeNotifier)                               │
│  ├─ List<QueueEpisode> queue                                │
│  ├─ addToQueue(episode)                                     │
│  ├─ removeAt(index)                                         │
│  ├─ reorder(oldIndex, newIndex)                             │
│  ├─ clearQueue()                                            │
│  └─ playNext() → QueueEpisode?                              │
└─────────────────────────────────────────────────────────────┘
                              │
        ┌─────────────────────┼─────────────────────┐
        │                     │                     │
        ▼                     ▼                     ▼
┌───────────────┐    ┌───────────────┐    ┌───────────────┐
│ FloatingBubble│    │  QueueScreen  │    │ PlayerViewModel│
│  (onTap)      │    │  (UI display) │    │  (auto-play)  │
└───────────────┘    └───────────────┘    └───────────────┘
        │                     │                     │
        └─────────────────────┴─────────────────────┘
                              │
                              ▼
                  ┌───────────────────┐
                  │ AudioPlayerService│
                  │ (completion hook) │
                  └───────────────────┘
```

---

## Files to Create

- `lib/services/queue_service.dart` - Queue state management
- `lib/features/queue/queue_screen.dart` - Queue screen UI
- `lib/features/queue/widgets/now_playing_card.dart` - Now playing card
- `lib/features/queue/widgets/queue_list_item.dart` - Draggable queue item
- `lib/features/queue/widgets/empty_queue_state.dart` - Empty state

## Files to Modify

- `lib/widgets/floating_bubble.dart` - Change onTap to open queue
- `lib/features/podcast_player/mini_player_bar.dart` - Implement list icon
- `lib/navigation/routes.dart` - Add queue route
- `lib/navigation/router.dart` - Add queue route handler
- `lib/features/podcast_player/player_viewmodel.dart` - Hook auto-play

---

## Data Model

```dart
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

  factory QueueEpisode.fromEpisode(Episode episode) { ... }
}
```

---

## Design Reference

- Background: `Color(0xFF0F172A)` (slate-900)
- Card: `Color(0xFF1E293B)` (slate-800)
- Now Playing Border: `Color(0x663B82F6)` (blue 40%)
- Text Primary: `Color(0xFFF1F5F9)` (slate-100)
- Text Secondary: `Color(0xFF94A3B8)` (slate-400)
- Border radius: 20px (cards), 12px (thumbnails)

---

## Success Criteria

- [ ] Bubble tap mở Queue Screen
- [ ] Mini player list icon add episode vào queue
- [ ] Queue hiển thị đúng thứ tự
- [ ] Reorder hoạt động (drag handle)
- [ ] Swipe to delete hoạt động
- [ ] Tap episode phát ngay
- [ ] Auto-play next khi episode kết thúc
- [ ] Clear queue có confirmation dialog

---

## Dependencies

No new dependencies required. Using:
- `flutter/material.dart` - Built-in widgets
- `provider` - Already in project
- `flutter_animate` - Already in project

---

## Notes

- Tham khảo `upnext_modal.dart` cho UI patterns
- Queue chỉ lưu trong memory (không persist qua restart)
- Không sync với backend
