---
title: Floating Bubble Overlay Implementation
status: completed
created: 2026-03-12
completed: 2026-03-12
author: Claude
---

# Floating Bubble Overlay - Implementation Plan

## Overview

Implement an in-app floating bubble overlay that auto-snaps to screen edges. Uses `flutter_animate` (already in project) for smooth animations.

## Requirements

- In-app floating bubble (lifecycle tied to app)
- Auto-snap to left or right edge when released
- Smooth drag and snap animations
- Follow existing Provider + ChangeNotifier pattern

## Architecture

```
lib/
├── services/
│   └── bubble_service.dart      # State management
├── widgets/
│   └── floating_bubble.dart     # Bubble widget + drag logic
└── features/
    └── bottom_navigator.dart    # Integration point
```

## Implementation Phases

| Phase | Description | Status |
|-------|-------------|--------|
| 01 | Create BubbleWidget with drag + snap | completed |
| 02 | Create BubbleService state management | completed |
| 03 | Integrate into BottomNavigator | completed |

## Key Technical Decisions

### 1. Edge Snapping Logic
- Calculate distance to left/right edge on drag end
- Snap to nearest edge with threshold (50px)
- Use `AnimatedPositioned` for smooth snap animation

### 2. State Management
- `BubbleService` extends ChangeNotifier
- Properties: `isVisible`, `position`, `snapSide`
- Singleton pattern (similar to PlayerStateService)

### 3. Animation Approach
- `flutter_animate` for entry/exit animations
- `AnimatedPositioned` for snap transitions
- `Transform.translate` for drag following

## Files Created/Modified

| File | Type | Description |
|------|------|-------------|
| `lib/services/bubble_service.dart` | New | Bubble state management |
| `lib/widgets/floating_bubble.dart` | New | Floating bubble widget |
| `lib/features/bottom_navigator.dart` | Modified | Added FloatingBubble to Stack |
| `lib/services/player_state_service.dart` | Modified | Show/hide bubble on player state |

## Success Criteria

- [x] Bubble draggable across screen
- [x] Auto-snaps to nearest edge on release
- [x] Smooth animations (no jank)
- [x] Lifecycle tied to app (closes on app exit)
- [x] Follows existing theme/colors
- [x] Tap to open player screen

## Code Review Score: 7.5/10

### Improvements Made
- Added onTap handler to navigate to player
- Extracted magic numbers to named constants
- Fixed deprecated `withOpacity` usage

### Known Limitations
- Service uses singleton pattern instead of Provider
- No position persistence across sessions
- Screen dimensions set in build (acceptable for this use case)

## References

- `podcast_flutter/lib/features/podcast_player/player_screen.dart` - flutter_animate usage
- `podcast_flutter/lib/services/player_state_service.dart` - service pattern
- `podcast_flutter/lib/features/bottom_navigator.dart` - integration point
