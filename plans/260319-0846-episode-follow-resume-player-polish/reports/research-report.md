# Research Report: just_audio resume + local persistence notes

Conducted: 2026-03-19

## Executive Summary

Official `just_audio` docs are enough for this scope. The package already exposes what this task needs: `positionStream`, `durationStream`, `seek`, playlist/current-index primitives, and completion state handling. No extra audio package is justified.

For this iteration, local persistence is the right cut. The backend has no progress/follow schema, while the Flutter app already uses local secure storage. Resume can be implemented by saving throttled checkpoints and calling `seek` after the source is ready. Queue wiring should stay on the existing client-side queue service.

## Sources

- just_audio API docs: https://pub.dev/documentation/just_audio/latest/just_audio/AudioPlayer-class.html
- just_audio playlist docs: https://pub.dev/documentation/just_audio/latest/just_audio/ConcatenatingAudioSource-class.html

## Key Findings

### 1. Resume playback is straightforward

- `AudioPlayer` exposes `positionStream` and `durationStream`, enough to compute and persist progress.
- `seek(Duration)` is the right restore primitive after `setUrl` or `setFilePath` completes.
- Completion can be handled from player state / processing state to clear stale checkpoints.

### 2. Queue support should stay client-side

- `just_audio` supports playlist/current-index concepts, but this app already has `QueueService`.
- Lowest-risk path is to keep `QueueService` as source of truth for Up Next, not replace architecture mid-task.

### 3. Sleep countdown should be based on absolute expiry

- UI countdown is more reliable when derived from a stored expiry timestamp or remaining seconds source, not from loosely toggled booleans.
- Existing minute-based `Timer` is fine, but footer display should derive from tracked remaining time.

### 4. Local persistence is enough for now

- No official package change is needed.
- Existing local storage service can hold compact JSON checkpoints keyed by audio identity.
- This avoids backend/API/schema churn and matches YAGNI.

## Implementation Recommendations

1. Add checkpoint helpers to local storage service.
2. Save progress on throttled intervals and meaningful movement.
3. Restore via `seek` only after source setup returns.
4. Clear checkpoints when progress reaches completion threshold.
5. Keep queue wiring on `QueueService.instance`.
6. Show sleep countdown in footer text.

## Pitfalls

- Do not restore before duration/source is ready.
- Do not key progress by plain episode ID only.
- Do not keep separate queue models in modal and service.

## Unresolved Questions

- None for planning. Chosen rule: local persistence, `>=95%` means completed.
