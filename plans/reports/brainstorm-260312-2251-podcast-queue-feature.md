# Brainstorm Report: Podcast Queue Feature

## Problem Statement

Cần thêm tính năng queue cho podcast app với các yêu cầu:
- Bubble tap → mở Queue Screen (thay vì Player)
- Mini player list icon → add episode hiện tại vào queue (cuối)
- Tap episode trong queue → phát ngay

## Current State Analysis

### Files Reviewed
- `floating_bubble.dart` - Bubble widget, hiện tại navigate to mediaPlayer
- `mini_player_bar.dart` - Mini player với queue icon (TODO comment)
- `upnext_modal.dart` - Modal hiển thị queue hiện tại (UI reference tốt)
- `player_screen.dart` - Player screen với footer pills
- `player_viewmodel.dart` - VM hiện tại, `upNextCount` return 0
- `audio_player_service.dart` - Singleton audio player
- `routes.dart` - App routes

### Gaps Identified
- Không có queue service/state management
- Mini player queue icon chưa implemented
- Up Next modal chỉ là UI demo, chưa có logic

## Final Design Decision

### UI Design
- **Screen**: Full-screen Queue Screen (push navigation)
- **Layout**: List view với Now Playing card ở top
- **Cards**: Slate-800 background, 20px border radius
- **Now Playing**: Blue accent border, "NOW PLAYING" badge
- **Queue items**: Drag handle (≡) để reorder, swipe để remove
- **Empty state**: Center icon + "Your queue is empty"

### Color System
| Element | Color |
|---------|-------|
| Background | `0xFF0F172A` (slate-900) |
| Card | `0xFF1E293B` (slate-800) |
| Now Playing Border | `0x663B82F6` (blue 40%) |
| Text Primary | `0xFFF1F5F9` (slate-100) |
| Text Secondary | `0xFF94A3B8` (slate-400) |
| Accent | `0xFF3B82F6` (blue-500) |

### Interactions
1. **Reorder**: Long-press + drag handle
2. **Remove**: Swipe left → delete action
3. **Play**: Tap episode → navigate to Player, play episode
4. **Clear all**: Button bottom → confirmation dialog

## Implementation Requirements

### Data Model
```dart
class QueueEpisode {
  final String id;
  final String title;
  final String podcastName;
  final String artworkUrl;
  final int durationSeconds;
  final String audioUrl;
}
```

### Services cần tạo
1. **QueueService** - Singleton quản lý queue state
   - List<QueueEpisode> queue
   - addToQueue(episode)
   - removeFromQueue(index)
   - reorderQueue(oldIndex, newIndex)
   - clearQueue()
   - playNext() - auto-play khi episode kết thúc

### UI Components cần tạo
1. **QueueScreen** - Full screen queue
2. **NowPlayingCard** - Card đặc biệt cho episode đang phát
3. **QueueListItem** - Draggable list item
4. **EmptyQueueState** - Empty state widget

### Modifications
1. **FloatingBubble** - Change _onTap() → navigate to queue
2. **MiniPlayerBar** - Implement queue icon onPressed
3. **PlayerViewModel** - Listen to queue, auto-play next
4. **AudioPlayerService** - Hook vào completion để auto-play

## Success Criteria
- [ ] Bubble tap mở Queue Screen
- [ ] Mini player list icon add episode vào queue
- [ ] Queue hiển thị đúng thứ tự
- [ ] Reorder hoạt động
- [ ] Swipe to delete hoạt động
- [ ] Tap episode phát ngay
- [ ] Auto-play next khi episode kết thúc
- [ ] Clear queue có confirmation

## Next Steps
1. Research Flutter reorderable list patterns
2. Research queue persistence strategy
3. Create detailed implementation plan

## Unresolved Questions
- Queue có cần persist qua app restart? (local storage)
- Có cần sync queue với backend?
