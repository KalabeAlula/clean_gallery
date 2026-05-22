import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/services/permission_service.dart';
import '../../domain/models/permission_state.dart';

/// Provider for the PermissionService instance.
///
/// This provider creates and manages a singleton instance of [PermissionService]
/// that can be injected into other providers and widgets.
final permissionServiceProvider = Provider<PermissionService>((ref) {
  return PermissionService();
});

/// StateNotifier that manages the permission state for gallery access.
///
/// This notifier handles:
/// - Requesting gallery permissions
/// - Checking current permission status
/// - Opening app settings for manual permission management
/// - Updating the permission state based on user actions
///
/// The notifier uses [PermissionService] as a dependency to interact with
/// platform-specific permission APIs.
///
/// **Validates: Requirements 1.1, 1.2, 1.3, 1.4, 1.5, 8.1**
class PermissionStateNotifier extends StateNotifier<PermissionState> {
  /// The permission service used to interact with platform permission APIs.
  final PermissionService _permissionService;

  /// Creates a [PermissionStateNotifier] with the given [PermissionService].
  ///
  /// The initial state is set to [PermissionStatus.notRequested] with no message.
  PermissionStateNotifier(this._permissionService)
    : super(const PermissionState(status: PermissionStatus.notRequested));

  /// Requests gallery permissions from the user.
  ///
  /// This method triggers the platform-specific permission request dialog and
  /// updates the state based on the user's response.
  ///
  /// **Platform-specific behavior:**
  /// - **Android 13+ (API 33+)**: Requests READ_MEDIA_IMAGES and READ_MEDIA_VIDEO
  /// - **Android <13**: Requests READ_EXTERNAL_STORAGE
  /// - **iOS**: Requests Photo Library Access
  ///
  /// **State updates:**
  /// - If granted: Updates state to [PermissionStatus.granted]
  /// - If denied: Updates state to [PermissionStatus.denied] with rationale message
  /// - If permanently denied: Updates state to [PermissionStatus.permanentlyDenied]
  ///   with instructions to open settings
  /// - If limited (iOS): Updates state to [PermissionStatus.limited]
  ///
  /// **Validates: Requirements 1.1, 1.2, 1.3, 1.4, 1.5**
  ///
  /// Example:
  /// ```dart
  /// final notifier = ref.read(permissionStateProvider.notifier);
  /// await notifier.requestPermission();
  /// ```
  Future<void> requestPermission() async {
    try {
      final status = await _permissionService.requestGalleryPermission();

      // Update state based on the permission result
      switch (status) {
        case PermissionStatus.granted:
          state = const PermissionState(
            status: PermissionStatus.granted,
            message: null,
          );
          break;

        case PermissionStatus.limited:
          state = const PermissionState(
            status: PermissionStatus.limited,
            message:
                'Limited access granted. You can select specific photos to share with the app.',
          );
          break;

        case PermissionStatus.denied:
          state = PermissionState(
            status: PermissionStatus.denied,
            message: _permissionService.getPermissionRationale(),
          );
          break;

        case PermissionStatus.permanentlyDenied:
          state = const PermissionState(
            status: PermissionStatus.permanentlyDenied,
            message:
                'Gallery access was permanently denied. Please enable it in Settings > Apps > Clean Gallery > Permissions.',
          );
          break;

        case PermissionStatus.notRequested:
          // This shouldn't happen after a request, but handle it gracefully
          state = const PermissionState(
            status: PermissionStatus.notRequested,
            message: null,
          );
          break;
      }
    } catch (e) {
      // If an error occurs during permission request, treat it as denied
      state = PermissionState(
        status: PermissionStatus.denied,
        message:
            'Failed to request permission: ${e.toString()}. Please try again.',
      );
    }
  }

  /// Checks the current permission status without requesting it.
  ///
  /// This method queries the current permission state without triggering
  /// a permission request dialog. It's useful for checking permission status
  /// when the app launches or resumes.
  ///
  /// **State updates:**
  /// - Updates the state to reflect the current permission status
  /// - Sets appropriate messages based on the status
  ///
  /// **Validates: Requirement 8.4**
  ///
  /// Example:
  /// ```dart
  /// final notifier = ref.read(permissionStateProvider.notifier);
  /// await notifier.checkPermissionStatus();
  /// ```
  Future<void> checkPermissionStatus() async {
    try {
      final status = await _permissionService.checkGalleryPermission();

      // Update state based on the current permission status
      switch (status) {
        case PermissionStatus.granted:
          state = const PermissionState(
            status: PermissionStatus.granted,
            message: null,
          );
          break;

        case PermissionStatus.limited:
          state = const PermissionState(
            status: PermissionStatus.limited,
            message:
                'Limited access granted. You can select specific photos to share with the app.',
          );
          break;

        case PermissionStatus.denied:
          state = PermissionState(
            status: PermissionStatus.denied,
            message: _permissionService.getPermissionRationale(),
          );
          break;

        case PermissionStatus.permanentlyDenied:
          state = const PermissionState(
            status: PermissionStatus.permanentlyDenied,
            message:
                'Gallery access was permanently denied. Please enable it in Settings > Apps > Clean Gallery > Permissions.',
          );
          break;

        case PermissionStatus.notRequested:
          state = const PermissionState(
            status: PermissionStatus.notRequested,
            message: null,
          );
          break;
      }
    } catch (e) {
      // If an error occurs during status check, treat it as not requested
      state = const PermissionState(
        status: PermissionStatus.notRequested,
        message: null,
      );
    }
  }

  /// Opens the app's settings page in the system settings.
  ///
  /// This method allows users to manually grant permissions when they have been
  /// permanently denied or when they need to change permission settings.
  ///
  /// After opening settings, the app should check the permission status again
  /// when the user returns to the app.
  ///
  /// **Validates: Requirements 1.5, 8.1**
  ///
  /// Example:
  /// ```dart
  /// final notifier = ref.read(permissionStateProvider.notifier);
  /// await notifier.openAppSettings();
  /// // When user returns, check permission status again
  /// await notifier.checkPermissionStatus();
  /// ```
  Future<void> openAppSettings() async {
    try {
      await _permissionService.openAppSettings();
      // Note: After opening settings, the app should check permission status
      // again when the user returns. This is typically handled by the UI layer
      // using AppLifecycleState listeners.
    } catch (e) {
      // If opening settings fails, update state with error message
      state = state.copyWith(
        message:
            'Failed to open settings. Please manually navigate to Settings > Apps > Clean Gallery > Permissions.',
      );
    }
  }
}

/// StateNotifierProvider for managing permission state.
///
/// This provider creates and manages a [PermissionStateNotifier] instance
/// that handles permission requests and state updates.
///
/// **Usage:**
///
/// To read the current permission state:
/// ```dart
/// final permissionState = ref.watch(permissionStateProvider);
/// if (permissionState.isGranted) {
///   // Permission is granted, show gallery
/// }
/// ```
///
/// To request permission:
/// ```dart
/// final notifier = ref.read(permissionStateProvider.notifier);
/// await notifier.requestPermission();
/// ```
///
/// To check permission status:
/// ```dart
/// final notifier = ref.read(permissionStateProvider.notifier);
/// await notifier.checkPermissionStatus();
/// ```
///
/// To open app settings:
/// ```dart
/// final notifier = ref.read(permissionStateProvider.notifier);
/// await notifier.openAppSettings();
/// ```
///
/// **Validates: Requirements 1.1, 1.2, 1.3, 1.4, 1.5, 8.1**
final permissionStateProvider =
    StateNotifierProvider<PermissionStateNotifier, PermissionState>((ref) {
      final permissionService = ref.watch(permissionServiceProvider);
      return PermissionStateNotifier(permissionService);
    });
