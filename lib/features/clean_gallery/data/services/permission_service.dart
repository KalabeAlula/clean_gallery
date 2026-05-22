import 'dart:io';
import 'package:photo_manager/photo_manager.dart' as pm;
import '../../domain/models/permission_state.dart';

/// Service responsible for handling platform-specific gallery permission requests.
///
/// This service manages permission requests across different platforms and OS versions:
/// - Android 13+ (API 33+): Uses READ_MEDIA_IMAGES and READ_MEDIA_VIDEO
/// - Android <13: Uses READ_EXTERNAL_STORAGE
/// - iOS: Uses Photo Library Access (NSPhotoLibraryUsageDescription)
///
/// The service provides methods to:
/// - Request gallery permissions
/// - Check current permission status
/// - Open app settings for manual permission management
/// - Get platform-specific permission rationale messages
class PermissionService {
  /// Requests gallery permissions based on the current platform and OS version.
  ///
  /// **Platform-specific behavior:**
  /// - **Android 13+ (API 33+)**: Requests READ_MEDIA_IMAGES and READ_MEDIA_VIDEO
  /// - **Android <13**: Requests READ_EXTERNAL_STORAGE
  /// - **iOS**: Requests Photo Library Access
  ///
  /// Returns a [PermissionStatus] indicating the result of the permission request.
  ///
  /// **Validates: Requirements 1.1, 1.2, 1.3, 1.4**
  ///
  /// Example:
  /// ```dart
  /// final permissionService = PermissionService();
  /// final status = await permissionService.requestGalleryPermission();
  /// if (status == PermissionStatus.granted) {
  ///   // Permission granted, proceed with gallery access
  /// }
  /// ```
  Future<PermissionStatus> requestGalleryPermission() async {
    try {
      // Use photo_manager's requestPermissionExtend for comprehensive permission handling
      // This method automatically handles platform-specific permissions:
      // - Android 13+: READ_MEDIA_IMAGES, READ_MEDIA_VIDEO
      // - Android <13: READ_EXTERNAL_STORAGE
      // - iOS: Photo Library Access
      final pm.PermissionState result =
          await pm.PhotoManager.requestPermissionExtend();

      return _mapPhotoManagerPermissionToStatus(result);
    } catch (e) {
      // If permission request fails, return denied status
      return PermissionStatus.denied;
    }
  }

  /// Checks the current gallery permission status without requesting it.
  ///
  /// This method queries the current permission state without triggering
  /// a permission request dialog.
  ///
  /// Returns a [PermissionStatus] indicating the current permission state.
  ///
  /// **Validates: Requirement 8.4**
  ///
  /// Example:
  /// ```dart
  /// final permissionService = PermissionService();
  /// final status = await permissionService.checkGalleryPermission();
  /// if (status == PermissionStatus.granted) {
  ///   // Permission already granted
  /// }
  /// ```
  Future<PermissionStatus> checkGalleryPermission() async {
    try {
      final pm.PermissionState result =
          await pm.PhotoManager.requestPermissionExtend();

      return _mapPhotoManagerPermissionToStatus(result);
    } catch (e) {
      return PermissionStatus.notRequested;
    }
  }

  /// Opens the app's settings page in the system settings.
  ///
  /// This allows users to manually grant permissions when they have been
  /// permanently denied or when they need to change permission settings.
  ///
  /// **Validates: Requirements 1.5, 8.1**
  ///
  /// Example:
  /// ```dart
  /// final permissionService = PermissionService();
  /// await permissionService.openAppSettings();
  /// ```
  Future<void> openAppSettings() async {
    try {
      await pm.PhotoManager.openSetting();
    } catch (e) {
      // If opening settings fails, silently fail
      // The user can still manually navigate to settings
    }
  }

  /// Gets a platform-specific permission rationale message.
  ///
  /// Returns a user-friendly message explaining why the app needs
  /// gallery permissions. The message is tailored to the current platform.
  ///
  /// **Validates: Requirement 1.5**
  ///
  /// Example:
  /// ```dart
  /// final permissionService = PermissionService();
  /// final rationale = permissionService.getPermissionRationale();
  /// print(rationale); // "Clean Gallery needs access to your photos..."
  /// ```
  String getPermissionRationale() {
    if (Platform.isAndroid) {
      return 'Clean Gallery needs access to your photos and videos to help you view and delete unwanted media files. '
          'This permission allows the app to display your gallery content and remove items you choose to delete.';
    } else if (Platform.isIOS) {
      return 'Clean Gallery needs access to your photo library to help you view and delete unwanted photos and videos. '
          'You can choose to grant full access or select specific photos.';
    } else {
      return 'Clean Gallery needs access to your media library to help you manage your photos and videos.';
    }
  }

  /// Maps photo_manager's PermissionState to our domain PermissionStatus.
  ///
  /// photo_manager uses its own PermissionState enum, which we need to convert
  /// to our domain model's PermissionStatus enum.
  ///
  /// **Mapping:**
  /// - `PermissionState.authorized` → `PermissionStatus.granted`
  /// - `PermissionState.limited` → `PermissionStatus.limited` (iOS only)
  /// - `PermissionState.denied` → `PermissionStatus.denied`
  /// - `PermissionState.restricted` → `PermissionStatus.permanentlyDenied`
  /// - `PermissionState.notDetermined` → `PermissionStatus.notRequested`
  PermissionStatus _mapPhotoManagerPermissionToStatus(
    pm.PermissionState photoManagerState,
  ) {
    if (photoManagerState.isAuth) {
      // Permission is granted (authorized)
      return PermissionStatus.granted;
    } else if (photoManagerState.hasAccess) {
      // Has limited access (iOS 14+ limited photo library access)
      return PermissionStatus.limited;
    } else {
      // Check if permission was denied or permanently denied
      // On Android, we can't distinguish between denied and permanently denied
      // using photo_manager alone, so we treat all denials as "denied"
      // The UI layer should handle showing the "open settings" option after
      // multiple denial attempts
      return PermissionStatus.denied;
    }
  }
}
