# Phase 03: Integrate into BottomNavigator

## Goal
Integrate FloatingBubble into the app's root navigator.

## Files to Modify

### 1. `features/bottom_navigator.dart`

Add FloatingBubble to the Scaffold's body stack.

```dart
// Add imports
import '../widgets/floating_bubble.dart';
import '../services/bubble_service.dart';

// In build method, wrap body with Stack:
@override
Widget build(BuildContext context) {
  return ChangeNotifierProvider(
    create: (_) => viewModel,
    child: Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // Main content
          IndexedStack(
            index: viewModel.currentIndex,
            children: const [
              ExploreScreen(),
              SearchScreen(),
              MyLibraryScreen(),
              SettingScreen(),
            ],
          ),

          // Floating bubble overlay
          const FloatingBubble(),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayerBar(),
          _LiquidNavBar(
            selectedIndex: viewModel.currentIndex,
            onItemSelected: viewModel.setIndex,
          ),
        ],
      ),
    ),
  );
}
```

### 2. `services/player_state_service.dart`

Update to show/hide bubble when player state changes.

```dart
// Add import
import 'bubble_service.dart';

// In pause/play methods or state setters:
void _onPlayerMinimized() {
  // Show bubble when player is minimized
  BubbleService().show();
}

void _onPlayerOpened() {
  // Hide bubble when player opens
  BubbleService().hide();
}
```

## Optional: Add tap handler to bubble

Update `FloatingBubble` to navigate to player on tap:

```dart
// In _buildBubble, wrap with GestureDetector:
GestureDetector(
  onTap: () {
    Navigator.pushNamed(context, AppRoutes.mediaPlayer);
  },
  onPanStart: _onDragStart,
  // ... rest
)
```

## Implementation Steps

1. **Modify** `lib/features/bottom_navigator.dart`:
   - Wrap IndexedStack with Stack
   - Add FloatingBubble as overlay

2. **Update** `lib/services/player_state_service.dart`:
   - Show bubble on minimize
   - Hide bubble on open

3. **Test** full flow:
   - Play episode → minimize → bubble appears
   - Drag bubble → snaps to edge
   - Tap bubble → opens player → bubble hides

## Visual Layout

```
┌─────────────────────────────┐
│                             │
│   ┌───┐                     │
│   │ 🎧│  <- FloatingBubble  │
│   └───┘                     │
│                             │
│        [Screen Content]     │
│                             │
├─────────────────────────────┤
│  [MiniPlayerBar - optional] │
├─────────────────────────────┤
│  🏠  🔍  📚  ⚙️             │
└─────────────────────────────┘
```

## Edge Cases

1. **Rotation**: Bubble may go off-screen on rotate → clamp position in didChangeDependencies
2. **Keyboard**: Bubble shouldn't be obscured → position above keyboard
3. **Multiple bubbles**: Service singleton prevents duplicates
4. **Memory**: Service is lightweight (just 2 bools)

## Testing Checklist

- [ ] Bubble visible after minimizing player
- [ ] Bubble hidden when opening player
- [ ] Drag works smoothly
- [ ] Snap to left when released on left half
- [ ] Snap to right when released on right half
- [ ] Bubble stays in bounds (top/bottom)
- [ ] Theme/colors match app
