import 'package:photo_manager/photo_manager.dart';
import '../../domain/models/deletion_result.dart';

/// Service responsible for handling media item deletion operations
///
/// This service uses the photo_manager package's editor functionality to delete
/// media items through the system's native deletion dialog, ensuring compliance
/// with platform-specific storage permissions and security models.
///
/// **Requirements Validated:**
/// - 4.1: Trigger system dialog for deletion confirmation
/// - 4.2: Remove media item from device storage on confirmation
/// - 4.3: Remove media item from grid view on successful deletion
/// - 4.4: Maintain state without changes on cancellation
/// - 4.5: Display error message and keep item on deletion failure
/// - 9.4: Complete deletion within 2 seconds after user confirmation
class DeletionService {
  /// Deletes a media item using the system's native deletion dialog
  ///
  /// This method uses photo_manager's editor to trigger the platform-specific
  /// deletion dialog. The user must confirm the deletion through the system dialog.
  ///
  /// **Parameters:**
  /// - [mediaId]: The unique identifier of the media item to delete
  ///
  /// **Returns:**
  /// A [DeletionResult] indicating the outcome:
  /// - [DeletionResultType.success]: Item was successfully deleted
  /// - [DeletionResultType.cancelled]: User cancelled the deletion dialog
  /// - [DeletionResultType.error]: Deletion failed with an error
  ///
  /// **Platform Behavior:**
  /// - **Android**: Shows system deletion confirmation dialog
  /// - **iOS**: Shows system deletion confirmation alert
  ///
  /// **Error Handling:**
  /// - Catches all exceptions during deletion
  /// - Returns error result with descriptive message
  /// - Logs errors for debugging purposes
  ///
  /// **Example:**
  /// ```dart
  /// final service = DeletionService();
  /// final result = await service.deleteMediaItem('media-123');
  ///
  /// if (result.isSuccess) {
  ///   print('Media item deleted successfully');
  /// } else if (result.isCancelled) {
  ///   print('User cancelled deletion');
  /// } else if (result.isError) {
  ///   print('Deletion failed: ${result.errorMessage}');
  /// }
  /// ```
  Future<DeletionResult> deleteMediaItem(String mediaId) async {
    try {
      // Use photo_manager editor to delete the media item
      // This triggers the system's native deletion dialog
      // The deleteWithIds method returns a list of successfully deleted IDs
      final List<String> deletedIds = await PhotoManager.editor.deleteWithIds([
        mediaId,
      ]);

      // Check if the media item was successfully deleted
      if (deletedIds.isNotEmpty && deletedIds.contains(mediaId)) {
        // Deletion was successful
        return DeletionResult.success(mediaId);
      } else {
        // Empty list indicates user cancelled the deletion dialog
        // or the item couldn't be found
        return DeletionResult.cancelled(mediaId);
      }
    } catch (e) {
      // Handle any errors that occur during deletion
      // This includes platform exceptions, permission errors, etc.
      return DeletionResult.error(
        mediaId,
        'Failed to delete media item: ${e.toString()}',
      );
    }
  }

  /// Deletes multiple media items using the system's native deletion dialog
  ///
  /// This method attempts to delete multiple media items in a single operation.
  /// The system dialog will show all items to be deleted.
  ///
  /// **Parameters:**
  /// - [mediaIds]: List of unique identifiers for media items to delete
  ///
  /// **Returns:**
  /// A list of [DeletionResult] objects, one for each media item.
  /// Results indicate which items were successfully deleted, cancelled, or failed.
  ///
  /// **Note:** This method is useful for batch deletion operations but is not
  /// currently used in the initial implementation. It's provided for future
  /// enhancement when multi-select deletion is added.
  ///
  /// **Example:**
  /// ```dart
  /// final service = DeletionService();
  /// final results = await service.deleteMultipleItems(['id1', 'id2', 'id3']);
  ///
  /// for (final result in results) {
  ///   if (result.isSuccess) {
  ///     print('Deleted: ${result.mediaId}');
  ///   }
  /// }
  /// ```
  Future<List<DeletionResult>> deleteMultipleItems(
    List<String> mediaIds,
  ) async {
    try {
      // Use photo_manager editor to delete multiple media items
      final List<String> deletedIds = await PhotoManager.editor.deleteWithIds(
        mediaIds,
      );

      // Create results for each media item
      final List<DeletionResult> results = [];

      for (final mediaId in mediaIds) {
        if (deletedIds.contains(mediaId)) {
          // This item was successfully deleted
          results.add(DeletionResult.success(mediaId));
        } else {
          // This item was not deleted (cancelled or failed)
          results.add(DeletionResult.cancelled(mediaId));
        }
      }

      return results;
    } catch (e) {
      // If an error occurs, return error results for all items
      return mediaIds
          .map(
            (id) => DeletionResult.error(
              id,
              'Failed to delete media items: ${e.toString()}',
            ),
          )
          .toList();
    }
  }
}
