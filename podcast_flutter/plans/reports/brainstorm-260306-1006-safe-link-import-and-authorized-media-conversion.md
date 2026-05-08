# Brainstorm Summary

Date: 2026-03-06
Scope: Shared link import, media conversion, local save
Mode: product + policy + architecture

## Problem
- Want UX where user shares/pastes a link into app.
- App processes link, maybe converts media to MP3, saves local.
- Need path that can ship on stores without building on obvious policy debt.

## Hard Truth
- "Any link -> MP3" is not a stable product.
- Real blocker is not only code. It is rights, source policy, DRM, anti-bot, review risk.
- Renaming feature from "YouTube downloader" to "import link" does not reduce risk if runtime behavior still rips forbidden sources.

## Policy Boundary
- Apple: high risk if app saves/converts media from third-party sources without explicit authorization.
- Google Play: still risky if app lets users save local copies of copyrighted content without authorization.
- YouTube: separate risk layer. Terms/policies do not become safe just because app UI hides source name.

## Product Decision
- Do not build core feature around converting YouTube/social/video-platform links.
- Build a universal import inbox with source gating.
- Convert only for authorized/supported sources.

## Recommended Scope
1. Accept shared or pasted links.
2. Classify source.
3. If source is supported and permitted:
   - fetch media
   - extract audio if needed
   - save local
4. If source is unsupported or high risk:
   - save bookmark only, or
   - show unsupported message

## Supported Source Matrix
- Direct audio URL (`.mp3`, `.m4a`, `.aac`, `.wav`): support.
- Direct video URL from owned/permitted source (`.mp4`, maybe non-DRM HLS): support if rights clear.
- RSS feed / podcast enclosure URL: support.
- Local file picked from device: support.
- Creator-owned domains with written permission or your own backend-signed media: support.
- Generic HTML page with unknown embed: maybe, only with per-domain adapter and rights review.
- YouTube links: block conversion. Allow bookmark/share-in only.
- TikTok/Instagram/Facebook/X links: block conversion unless explicit licensing + compliant ingestion path exists.
- DRM streams, signed expiring URLs, login-only media: block.

## Why This Scope Wins
- Can ship on store with much lower policy risk.
- Stable engineering surface.
- Matches current app direction better: podcast/RSS/import.
- Easy to explain to users and reviewers.

## UX Proposal
### Android
- App appears in share sheet for `text/plain`.
- Receive URL.
- Open `ImportLinkScreen`.
- Show detected source, title/domain, status.
- Show one of:
  - `Import audio`
  - `Save link`
  - `Unsupported source`

### iOS
- Same UX target, but via Share Extension + app handoff.
- Keep v1 Android-first if speed matters.

### User Messaging
- Never imply "download from any site".
- Suggested copy:
  - "Import supported audio links"
  - "Save links for later"
  - "Some sources support bookmark only"

## Technical Architecture
### Core modules
- `shared_link_ingestion_service`
  - normalize URL
  - detect domain/type
- `source_policy_service`
  - allowed / bookmark-only / blocked
- `source_adapter_registry`
  - one adapter per supported source family
- `media_import_service`
  - download, temp file, retry, checksum, naming
- `audio_transcode_service`
  - extract audio to MP3/AAC when input allowed
- `local_media_library_service`
  - persist file record, metadata, artwork, path

### Pipeline
1. Receive link
2. Normalize + classify
3. Evaluate source policy
4. If bookmark-only, store link metadata only
5. If importable, resolve real media URL
6. Download to temp
7. Transcode if needed
8. Move to app media storage
9. Register item in local library

## Platform Notes
### Android
- Add share target intent filter in `android/app/src/main/AndroidManifest.xml`.
- Handle `ACTION_SEND` with `text/plain`.
- Long-running work should use foreground-safe job path.

### iOS
- Need Share Extension.
- Need handoff from extension to main app, likely App Group/shared container.
- More review risk than Android for ambiguous media import behavior.

## Flutter Fit With Current Repo
- Current repo already aligns with import/podcast flows better than downloader flows.
- Reuse services layer pattern in `lib/services/`.
- Reuse local storage direction, but secure storage is not file index storage. Need separate media catalog storage later.
- `just_audio` already exists for playback, not for conversion.

## What Not To Build In V1
- "Any website" extractor
- Browser automation inside app
- DRM bypass
- Login/session scraping
- Hidden source-specific behavior
- iOS Share Extension if Android proof first is enough

## Suggested V1
- Android only
- Support:
  - direct audio links
  - RSS enclosure/audio links
  - local file import
  - bookmark-only for all other URLs
- No YouTube conversion
- No generic webpage scraping

## Suggested V2
- Add selected creator-owned domains with explicit permission.
- Add stronger metadata extraction.
- Add background download queue + duplicate detection.

## Validation Criteria
- Shared link opens app reliably.
- Supported links import to playable local file.
- Unsupported links never enter conversion path.
- Reviewer can understand app purpose from UI and metadata without hidden behavior.

## Risks
- Scope creep into downloader territory.
- Adapter maintenance cost per domain.
- User confusion if many links become bookmark-only.
- iOS review may still inspect behavior closely if wording is vague.

## Mitigations
- Hardcode policy matrix.
- Add explicit source handling states in UI.
- Keep marketing and runtime behavior aligned.
- Maintain denylist/blocklist for high-risk domains.

## Recommendation
- Ship "shared link inbox + authorized media import".
- Treat YouTube/social links as bookmark-only unless legal/business situation changes.
- Start Android first. Add iOS only after product language and policy posture are clean.

## Next Steps
1. Decide if product accepts bookmark-only behavior for blocked sources.
2. Decide Android-first or cross-platform from day 1.
3. If yes, create implementation plan for:
   - share target plumbing
   - link classifier
   - policy matrix
   - direct-audio import pipeline
   - local library persistence

## Unresolved Questions
- Is bookmark-only fallback acceptable for YouTube/social links?
- Is Android-first acceptable?
- Which allowed sources are in V1 besides RSS/direct audio?
