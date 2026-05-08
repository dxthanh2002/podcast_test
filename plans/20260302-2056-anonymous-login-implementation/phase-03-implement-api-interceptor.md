# Phase 03: Implement API Interceptor

**Priority**: High
**Depends On**: Phase 02

## Objective
Configure a central HTTP client (using Dio) that automatically attaches the stored access token to all outgoing requests and gracefully handles token expiration (HTTP 401).

## Files to Modify
- `lib/services/api_service.dart` or `lib/core/network/dio_client.dart` (based on actual project structure)

## Implementation Steps
1. Locate or create the centralized Dio instance for the app.
2. Add an `InterceptorsWrapper` to `dio.interceptors`.
3. In `onRequest`:
   - Read `access_token` from `flutter_secure_storage`.
   - If present, attach it to `options.headers['Authorization'] = 'Bearer $token'`.
4. In `onError`:
   - Check if `e.response?.statusCode == 401`.
   - If 401, call `AuthService().anonymousLogin()` to get a new token silently.
   - If the new login succeeds, retry the failed request using the new token.
   - If it fails, throw an exception or handle the global logout state (though anonymous login rarely fails due to credentials).

## Success Criteria
- [ ] All API calls requiring auth automatically include the valid `Bearer` token.
- [ ] A 401 Unauthorized response triggers an automatic re-fetch of the token without crashing or disrupting the user journey.

## Risk Assessment
- **Infinite Loop on 401**: If the `/auth/login` endpoint itself returns 401 or the retry keeps failing, it might cause an infinite loop. *Mitigation: Add a boolean flag or retry count logic (e.g., maximum 1 retry) in the interceptor.*
