# Design Guidelines

Last updated: 2026-03-19

## Current Visual Direction
- Dark-first listening experience
- Bold cover art usage
- Sliver-heavy layouts for immersive scrolling
- Player and episode screens emphasize media-first hierarchy

## UI Rules
- Prefer shared theme values over ad-hoc colors
- Keep action labels aligned with product language
- Important CTA should be obvious and binary: visible, enabled, understandable
- Use truncation carefully on player/episode titles; never hide critical context unnecessarily

## Interaction Rules
- Search and import states must be explicit: idle, validating, valid, invalid, loading
- Queue actions should immediately reflect in UI state
- Resume/progress indicators should be visible where users decide what to play next
- Sleep timer controls should express real countdown state, not just preset selection

## Accessibility
- Keep text contrast high on dark surfaces
- Touch targets should remain comfortable for player controls
- Avoid relying on color alone to express follow/download/progress state

## Consistency Targets
- Use `Follow` / `Following` instead of mixed `Subscribe` / `Subscribed` language where the product intent is following a podcast
- Keep icon meaning stable between episode list, library and player
- If an action depends on validation, hide or disable it consistently across related screens
