# Phase 01: Remove UI Components & Clean up ViewModel

**Priority**: High
**Depends On**: None

## Objective
Remove all visual traces of the fake bottom navigation and mini player from `MyLibraryScreen`, and remove the corresponding state/mock logic from `MyLibraryViewModel`.

## Files to Modify
- `lib/features/my_library/my_library_screen.dart`
  - [DELETE] `_NowPlayingBar` widget class
  - [DELETE] `_LibraryBottomNav` widget class
  - [DELETE] `_NavItem` widget class (if it exists)
  - [MODIFY] `_MyLibraryScreenContent` build method to remove references to `_NowPlayingBar` and `_LibraryBottomNav`
  - [MODIFY] `_LibraryContent` build method to remove the `SizedBox(height: 90)` used as padding for the mini player

- `lib/features/my_library/my_library_viewmodel.dart`
  - [DELETE] `NowPlaying` class
  - [DELETE] `getNowPlaying()` from `MockLibraryDataService`
  - [DELETE] `_nowPlaying`, getter `nowPlaying`, and instantiation in `MyLibraryViewModel`
  - [DELETE] `playEpisode()`, `togglePlayPause()`, `skipNext()` methods

## Implementation Steps
1. Delete the unused classes from `my_library_viewmodel.dart`.
2. Delete the unused widgets from `my_library_screen.dart`.
3. Fix the `Stack` in the screen's main build method properly (may not even need a `Stack` anymore if it's just a `Scaffold` body).

## Success Criteria
- [ ] App launches without errors.
- [ ] Exploring the "My Library" screen shows no bottom nav or mini player.
- [ ] No layout assertion errors.

## Risk Assessment
- Changing the Scaffold body from a `Stack` to a direct `Column` might affect how elements are positioned or laid out. Need to ensure `SafeArea` is carefully preserved.
