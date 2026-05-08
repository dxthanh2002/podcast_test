# Phase 01: Episode Follow And Search

## Context Links

- [Scout report](./reports/scout-report.md)
- `podcast_flutter/lib/features/episode/episode_screen.dart`
- `podcast_flutter/lib/features/episode/episode_viewmodel.dart`

## Overview

- Priority: High
- Status: completed
- Brief: Follow wording and in-screen episode search shipped.

## Key Insights

- `EpisodesViewModel` already owned local search state, so the final implementation reused it.
- Follow state stayed local in this iteration.
- Search stays scoped to loaded episode pages.

## Requirements

- Show `Follow` before action, `Following` after success.
- Replace visible subscription nouns in touched UI with follow/following wording.
- Provide actual episode search UX from the header search icon.

## Architecture

- Search surface opens inline from the header action.
- Filtering still uses the existing `searchController` + local episode list.
- Empty state now responds to active query state.

## Related Code Files

- Modify: `podcast_flutter/lib/features/episode/episode_screen.dart`
- Modify: `podcast_flutter/lib/features/episode/episode_viewmodel.dart`
- Modify: `podcast_flutter/lib/features/my_library/my_library_screen.dart`

## Implementation Steps

1. Rename header CTA copy from subscribe/subscribed to follow/following.
2. Wire header search icon to an inline search field.
3. Reuse existing search controller and clear flow.
4. Make episode empty state query-aware.
5. Align touched library wording with follow language.

## Todo List

- [x] Rename header CTA copy
- [x] Add visible episode search UI
- [x] Wire clear/cancel search behavior
- [x] Update no-results copy

## Success Criteria

- Search icon is no longer dead.
- Typing filters loaded episodes by title/description.
- Follow button wording is consistent and readable.

## Risk Assessment

- Search still only applies to loaded pages, not the full remote catalog.

## Security Considerations

- None beyond current local UI state.

## Next Steps

- Phase 02 handles dedicated search tab + RSS import.
