# Phase 02: Implement Auth Service

**Priority**: High
**Depends On**: Phase 01

## Objective
Create a service class that handles generating/retrieving the `device_id`, making the login API call, and securely storing the resulting access token.

## Files to Modify
- `lib/services/auth_service.dart` (or similarly named new file based on existing architecture)

## Implementation Steps
1. Create a new service file `lib/services/auth_service.dart`.
2. Import `flutter_secure_storage` and `uuid`.
3. Create an `AuthService` class (following the project's state management/service locator pattern, e.g., Provider or Singleton).
4. Implement `Future<String> getOrCreateDeviceId()`:
   - Read `device_id` from secure storage.
   - If null, generate a new UUID, store it, and return it.
5. Implement `Future<bool> anonymousLogin()`:
   - Call `getOrCreateDeviceId()`.
   - Make a `POST` request to `{base_url}/auth/login` with `{"device_id": <deviceId>}`.
   - Extract the token from the response.
   - Save the token to secure storage under `access_token`.
   - Return true on success, false on failure.

## Success Criteria
- [ ] `AuthService` correctly maintains the same `device_id` across app restarts.
- [ ] Successfully retrieves and stores the API token in secure storage.

## Risk Assessment
- **API Failure**: Network issues or backend down. *Mitigation: Implement basic error handling and return a failure state to the caller (Splash Screen) to show a retry prompt.*
