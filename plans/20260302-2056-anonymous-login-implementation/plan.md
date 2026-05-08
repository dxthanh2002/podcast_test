# Anonymous Login Implementation Plan

**Created**: 2026-03-02
**Status**: Draft

## Overview
Implement an "Anonymous Auto-Login" flow (Option A) for the Flutter Podcast app. This flow ensures a frictionless first-time user experience by generating a unique `device_id`, using it to authenticate silently with the backend `/auth/login` endpoint, and storing the returned authentication token securely for future use.

## Phases
| # | Phase | Status | Priority |
|---|-------|--------|----------|
| 1 | Setup Environment | [ ] Not Started | High |
| 2 | Implement Auth Service | [ ] Not Started | High |
| 3 | Implement API Interceptor | [ ] Not Started | High |
| 4 | Splash Screen Logic | [ ] Not Started | High |

## Dependencies
- `uuid`: For generating random device IDs.
- `flutter_secure_storage`: For securely storing the `device_id` and the `access_token`.
- `dio`: For API requests and interceptors.
- Backend API must be available at `/auth/login` accepting `{"device_id": "uuid..."}` and returning a token.

## Risks
- **Data Loss on Reinstall**: Device IDs are lost if the app is uninstalled or storage is cleared by the OS. *Mitigation: Future implementation of Option B (Account Linking).*
- **Token Expiration**: The stored token might expire. *Mitigation: Implement Dio Interceptor to handle 401 Unauthorized errors and re-authenticate transparently.*
