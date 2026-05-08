# Phase 04: Splash Screen Logic

**Priority**: High
**Depends On**: Phase 02, Phase 03

## Objective
Ensure the app checks for an existing session upon startup. If no token exists, execute the anonymous login flow before navigating to the main user interface.

## Files to Modify
- `lib/features/splash/splash_screen.dart` (or similar initial screen)
- `lib/features/splash/splash_viewmodel.dart` (following the pattern.md structure)

## Implementation Steps
1. Update context initialization in the Splash Screen's ViewModel or State.
2. During initialization:
   - Check if an `access_token` exists in secure storage.
   - If it exists, navigate to the `HomeScreen` immediately.
   - If it does not exist, await `AuthService().anonymousLogin()`.
3. Handle the login result:
   - On success: Navigate to `HomeScreen`.
   - On failure: Change UI state to show an error message and a "Retry" button.
4. Ensure the UI shows a loading indicator (`CircularProgressIndicator`) during this asynchronous process.

## Success Criteria
- [ ] First-time users see a loading screen for a moment while the app registers them, then enter the Home screen.
- [ ] Returning users bypass the login logic and go straight to Home (or after a quick token validation).

## Risk Assessment
- **Slow Startup**: If the API call takes too long, users stare at a Splash Screen. *Mitigation: Ensure backend `/auth/login` is highly optimized. Show a nice animation instead of just a spinner to improve perceived performance.*
