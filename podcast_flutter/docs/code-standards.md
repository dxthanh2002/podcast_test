# Code Standards & Conventions

Last updated: 2026-03-12
Owner: docs-manager

These standards apply to D:/Flutter/podcast_flutter. Keep files readable, testable, and consistent. Follow YAGNI, KISS, DRY.

## Project Structure
- **Feature-first organization**: Each directory under `lib/features/` represents a self-contained module.
- **Service layer**: Infrastructure and cross-cutting concerns reside in `lib/services/`.
- **Shared widgets**: Common UI components in `lib/widgets/`.

## MVVM Architecture (Provider + ChangeNotifier)
- **ViewModel**: Extends `ChangeNotifier`. Owns state and business logic for a specific feature.
- **View (Screen)**: Consumes ViewModel state via `Provider`. Maintains UI-specific state only.
- **Initialization**: Screens create and dispose their own ViewModels using `ChangeNotifierProvider`.

### ViewModel Example:
```dart
class EpisodeViewModel extends ChangeNotifier {
  final ApiService _apiService;
  bool _isLoading = false;
  
  EpisodeViewModel(this._apiService);
  
  bool get isLoading => _isLoading;
  // ... methods and state
  
  @override
  void dispose() {
    // Cancel subscriptions, timers, controllers
    super.dispose();
  }
}
```

## Service Layer
- **Singleton Pattern**: Services are typically singletons provided at the root level via `MultiProvider`.
- **Abstraction**: Features should interact with services, not directly with low-level libraries (e.g., use `ApiService` instead of raw `Dio`).
- **Initialization**: `AppService` manages the app's boot and onboarding sequence.

## UI & Theming
- **Material 3**: All UI components must adhere to Material 3 design principles.
- **Theming**: Exclusively use `AppColors`, `AppTypography`, and `AppTheme.darkTheme`. No hardcoded colors or text styles in feature code.
- **Slivers**: Prefer sliver-based scrolling for high-performance, complex layouts.
- **Ambient UI**: Utilize `palette_generator` to adapt UI elements to current content when appropriate.

## Performance & Best Practices
- **Immutable State**: Expose state from ViewModels as immutable getters.
- **Debouncing**: Always debounce search inputs and other high-frequency UI events.
- **Asset Optimization**: Use `PodcastNetworkImage` for efficient image loading and caching.
- **Memory Management**: Rigorously dispose all `StreamSubscription`s, `Timer`s, and `Controller`s in `dispose()`.

## Error Handling
- **Graceful Degradation**: Always provide user-facing error states in the UI.
- **Logging**: Use `debugPrint` for development logs; avoid verbose logging in release builds.
- **Interceptors**: Use `ApiService` interceptors for global error handling (e.g., auth failures).

## Testing Strategy
- **ViewModel Tests**: Exhaustive unit testing for business logic and state transitions.
- **Service Mocks**: Use mock services to isolate features during testing.
- **Widget Tests**: Focus on critical UI components and navigation paths.

## Documentation
- Maintain accurate and concise documentation in the `docs/` directory.
- Keep file sizes manageable (target < 800 LOC).
- Use inline documentation (///) for complex logic and service APIs.
