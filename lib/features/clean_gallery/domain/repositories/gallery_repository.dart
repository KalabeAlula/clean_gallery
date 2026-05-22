import 'dart:typed_data';

import '../models/media_item.dart';
import '../models/permission_state.dart';

/// Abstract repository interface for gallery operations.
///
/// This interface defines the contract for accessing and managing device gallery
/// content, including loading media items, managing thumbnails, deleting items,
/// and handling permissions. It provides platform abstraction and enables
/// testability through dependency injection.
///
/// **Validates: Requirements 2.1, 3.1, 4.2, 1.1**
///
/// Implementations of this interface should:
/// - Handle platform-specific differences (Android/iOS)
/// - Respect scoped storage requirements (Android 11+)
/// - Use system-provided deletion dialogs
/// - Implement proper error handling and recovery
abstract class GalleryRepository {
  /// Loads recent media items from the device gallery.
  ///
  /// Returns a list of [MediaItem] objects sorted by creation date in descending
  /// order (most recent first). The number of items returned is limited by the
  /// [limit] parameter.
  ///
  /// **Validates: Requirement 2.1** - Gallery Content Loading
  ///
  /// Parameters:
  /// - [limit]: Maximum number of media items to load. Defaults to 50.
  ///
  /// Returns:
  /// - A [Future] that completes with a [List] of [MediaItem] objects.
  ///
  /// Throws:
  /// - [PlatformException] if the platform fails to access the gallery.
  /// - [PermissionException] if gallery permissions are not granted.
  /// - [Exception] for other unexpected errors during loading.
  ///
  /// Example:
  /// ```dart
  /// final repository = GalleryRepositoryImpl(...);
  /// try {
  ///   final items = await repository.loadRecentMedia(limit: 50);
  ///   print('Loaded ${items.length} media items');
  /// } catch (e) {
  ///   print('Failed to load media: $e');
  /// }
  /// ```
  ///
  /// Performance:
  /// - Should complete within 3 seconds for collections under 10,000 items
  /// - Loads both photos and videos
  /// - Sorts by creation date descending
  Future<List<MediaItem>> loadRecentMedia({int limit = 50});

  /// Loads a thumbnail image for a specific media item.
  ///
  /// Returns the thumbnail data as a [Uint8List] that can be used to display
  /// the thumbnail in the UI. The thumbnail dimensions are specified by the
  /// [width] and [height] parameters.
  ///
  /// **Validates: Requirement 3.1** - Thumbnail Display
  ///
  /// Parameters:
  /// - [mediaId]: The unique identifier of the media item.
  /// - [width]: The desired width of the thumbnail in pixels. Defaults to 200.
  /// - [height]: The desired height of the thumbnail in pixels. Defaults to 200.
  ///
  /// Returns:
  /// - A [Future] that completes with a [Uint8List] containing the thumbnail
  ///   image data, or `null` if the thumbnail cannot be loaded.
  ///
  /// Throws:
  /// - [PlatformException] if the platform fails to load the thumbnail.
  /// - [ArgumentError] if the [mediaId] is invalid or empty.
  ///
  /// Example:
  /// ```dart
  /// final repository = GalleryRepositoryImpl(...);
  /// final thumbnailData = await repository.loadThumbnail(
  ///   'media-123',
  ///   width: 200,
  ///   height: 200,
  /// );
  /// if (thumbnailData != null) {
  ///   // Display thumbnail using Image.memory(thumbnailData)
  /// }
  /// ```
  ///
  /// Performance:
  /// - Should render within 100 milliseconds of becoming visible
  /// - Loads asynchronously to prevent UI blocking
  /// - Implementations should cache thumbnail data for performance
  Future<Uint8List?> loadThumbnail(
    String mediaId, {
    int width = 200,
    int height = 200,
  });

  /// Deletes a media item from device storage.
  ///
  /// Triggers the system-provided deletion dialog for user confirmation and
  /// removes the media item if the user confirms. This method respects platform
  /// security models and scoped storage requirements.
  ///
  /// **Validates: Requirement 4.2** - Media Item Deletion
  ///
  /// Parameters:
  /// - [mediaId]: The unique identifier of the media item to delete.
  ///
  /// Returns:
  /// - A [Future] that completes with `true` if the deletion succeeded,
  ///   or `false` if the deletion was cancelled or failed.
  ///
  /// Behavior:
  /// - Displays system deletion dialog for user confirmation
  /// - Returns `false` if user cancels the dialog
  /// - Returns `false` if deletion fails due to system restrictions
  /// - Returns `true` only when deletion is confirmed and successful
  ///
  /// Throws:
  /// - [PlatformException] if the platform deletion API fails unexpectedly.
  /// - [ArgumentError] if the [mediaId] is invalid or empty.
  ///
  /// Example:
  /// ```dart
  /// final repository = GalleryRepositoryImpl(...);
  /// final success = await repository.deleteMediaItem('media-123');
  /// if (success) {
  ///   print('Media item deleted successfully');
  /// } else {
  ///   print('Deletion cancelled or failed');
  /// }
  /// ```
  ///
  /// Platform Notes:
  /// - Android 11+: Uses scoped storage deletion with system dialog
  /// - iOS: Uses photo library deletion with system confirmation
  /// - Should complete within 2 seconds after user confirmation
  Future<bool> deleteMediaItem(String mediaId);

  /// Checks if gallery access permission is currently granted.
  ///
  /// Returns the current permission status without requesting permission from
  /// the user. This method should be called before attempting to access the
  /// gallery to determine if permission needs to be requested.
  ///
  /// **Validates: Requirement 1.1** - Gallery Permission Management
  ///
  /// Returns:
  /// - A [Future] that completes with the current [PermissionStatus].
  ///
  /// Possible return values:
  /// - [PermissionStatus.granted]: Permission is granted
  /// - [PermissionStatus.denied]: Permission was denied but can be requested again
  /// - [PermissionStatus.permanentlyDenied]: Permission permanently denied, user must enable in settings
  /// - [PermissionStatus.notRequested]: Permission has not been requested yet
  /// - [PermissionStatus.limited]: Limited access granted (iOS only)
  ///
  /// Example:
  /// ```dart
  /// final repository = GalleryRepositoryImpl(...);
  /// final status = await repository.checkPermission();
  /// if (status == PermissionStatus.granted) {
  ///   // Proceed to load gallery
  /// } else {
  ///   // Request permission or show rationale
  /// }
  /// ```
  ///
  /// Platform-specific behavior:
  /// - Android 13+: Checks READ_MEDIA_IMAGES and READ_MEDIA_VIDEO
  /// - Android <13: Checks READ_EXTERNAL_STORAGE
  /// - iOS: Checks photo library access permission
  Future<PermissionStatus> checkPermission();

  /// Requests gallery access permission from the user.
  ///
  /// Displays the system permission dialog to request access to the device
  /// gallery. The specific permissions requested depend on the platform and
  /// OS version.
  ///
  /// **Validates: Requirement 1.1** - Gallery Permission Management
  ///
  /// Returns:
  /// - A [Future] that completes with the resulting [PermissionStatus] after
  ///   the user responds to the permission request.
  ///
  /// Possible return values:
  /// - [PermissionStatus.granted]: User granted permission
  /// - [PermissionStatus.denied]: User denied permission (can request again)
  /// - [PermissionStatus.permanentlyDenied]: User permanently denied permission
  /// - [PermissionStatus.limited]: User granted limited access (iOS only)
  ///
  /// Example:
  /// ```dart
  /// final repository = GalleryRepositoryImpl(...);
  /// final status = await repository.requestPermission();
  /// switch (status) {
  ///   case PermissionStatus.granted:
  ///     // Load gallery content
  ///     break;
  ///   case PermissionStatus.denied:
  ///     // Show rationale and allow retry
  ///     break;
  ///   case PermissionStatus.permanentlyDenied:
  ///     // Direct user to system settings
  ///     break;
  ///   case PermissionStatus.limited:
  ///     // Load limited gallery content (iOS)
  ///     break;
  ///   default:
  ///     break;
  /// }
  /// ```
  ///
  /// Platform-specific permissions requested:
  /// - Android 13+: READ_MEDIA_IMAGES, READ_MEDIA_VIDEO
  /// - Android <13: READ_EXTERNAL_STORAGE
  /// - iOS: Photo Library Access (NSPhotoLibraryUsageDescription)
  ///
  /// Notes:
  /// - Should only be called when permission is not already granted
  /// - May return immediately if permission was previously granted
  /// - User may see system permission dialog or settings prompt
  Future<PermissionStatus> requestPermission();
}
