# Remove Fake Bottom Navigation and Mini Player

**Created**: 2026-02-26
**Status**: Draft

## Overview
The user wants to remove the fake bottom navigation bar and the fake mini player (now playing bar) from the `MyLibraryScreen`. Doing this cleans up the UI and removes mock components that aren't hooked up to actual app routing or audio service logic.

## Phases
| # | Phase | Status | Priority |
|---|-------|--------|----------|
| 1 | Remove UI Components | [ ] Not Started | High |
| 2 | Clean up ViewModel | [ ] Not Started | High |

## Dependencies
- None

## Risks
- Ensure that removing the bottom padding (`SizedBox(height: 90)`) doesn't cause the last item in the library to be cut off by system navigation bars. (Action: remove the 90 height but ensure standard safe area padding remains).
