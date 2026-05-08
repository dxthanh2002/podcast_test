# Project Roadmap

Last updated: 2026-03-12
Owner: docs-manager

## Phase 0 — Documentation & Standards (Complete)
- [x] Create initial docs (overview, standards, architecture, roadmap).
- [x] Generate repomix summary and codebase-summary.md.

## Phase 1 — UI Stabilization & Modularization (Complete)
- [x] Split large screen files into smaller widgets per semantic section.
- [x] Ensure all widgets use AppColors/AppTypography consistently.
- [x] Add empty/error states and Material 3 optimizations.
- [x] Implement Liquid Tab Bar and advanced navigation.

## Phase 2 — Playback Foundation (Complete)
- [x] Select and integrate playback stack (`just_audio`).
- [x] Create `AudioPlayerService` and `PlayerStateService`.
- [x] Implement Ambient UI with dynamic palette generation.
- [x] Integrate global Floating Bubble Overlay for playback status.

## Phase 3 — Networking & Core Infrastructure (Complete)
- [x] Implement `ApiService` (Dio singleton + Auth interceptors).
- [x] Implement `AuthService` with secure storage.
- [x] Implement `RssService` and `YoutubeDownloadService`.
- [x] Implement `QueueService` for playback management.
- [x] Integrate multi-source search (RSS/URL/Local).
- [x] Implement authorized source gating and interceptors.

## Phase 4 — Persistence & Advanced Features (In Progress)
- [x] Integrate `LocalStorageService` for basic data persistence.
- [ ] Implement robust local DB (Isar/Hive) for complex entities.
- [x] Implement initial download manager logic.
- [ ] **Auto-play Next Logic**: Developing sequential playback and queue auto-advance.
- [ ] **Data Syncing**: Implementing cloud syncing for user subscriptions and progress.

## Phase 5 — Refinement & Testing (Upcoming)
- [ ] Final removal of all mock UI components and data sources.
- [ ] Comprehensive unit test suite for ViewModels and Services.
- [ ] Golden tests for critical UI components (Player, Explore, Episode).
- [ ] Performance audit and optimization.

## Phase 6 — Launch Prep
- [ ] Finalize app icons, splash screens, and store metadata.
- [ ] Implement analytics and crash reporting (privacy-friendly).
- [ ] CI/CD setup for automated builds and testing.

## Milestones
- **M1**: UI modularization complete (Q1 2026)
- **M2**: Playback and Ambient UI integrated (Q1 2026)
- **M3**: Core Infrastructure & Networking complete (Q1 2026)
- **M4**: Persistence and Auto-play integrated (Q2 2026)
- **M5**: 1.0.0 Release with full test coverage (Q2 2026)

## Tracking
- Roadmap updated bi-weekly.
- High-priority tasks tracked in `docs/project-changelog.md`.
