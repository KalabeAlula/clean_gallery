import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/gallery_state.dart';
import '../../domain/models/media_item.dart';
import '../../domain/repositories/gallery_repository.dart';
import '../../data/repositories/gallery_repository_impl.dart';
import '../../data/services/gallery_service.dart';
import '../../data/services/permission_service.dart';
import '../../data/services/deletion_service.dart';

/// State notifier for managing gallery state.
///
/// This notifier handles:
/// - Loading media items from the device gallery
/// - Refreshing the gallery content (pull-to-refresh)
/// - Deleting media items with deletion state tracking
/// - Error handling and state management
///
/// **Validates: Requirements 2.1, 2.2, 2.3, 4.2, 4.3, 5.1, 5.2, 5.3, 5.5**
class GalleryStateNotifier extends StateNotifier<GalleryState> {
  final GalleryRepository _repository;

  /// Creates a [GalleryStateNotifier] with the provided repository.
  ///
  /// The notifier starts with an initial empty state.
  GalleryStateNotifier(this._repository) : super(GalleryState.initial());

  /// Loads media items from the device gallery.
  ///
  /// This method:
  /// 1. Sets isLoading to true
  /// 2. Calls the repository to load recent media
  /// 3. Updates mediaItems and totalCount on success
  /// 4. Sets errorMessage on failure
  /// 5. Sets isLoading to false when complete
  ///
  /// **Validates: Requirements 2.1, 2.2, 2.3**
  ///
  /// Example:
  /// ```dart
  /// await galleryNotifier.loadMediaItems();
  /// ```
  Future<void> loadMediaItems() async {
    // Set loading state
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      // Load media items from repository
      final List<MediaItem> mediaItems = await _repository.loadRecentMedia(
        limit: 50,
      );

      // Update state with loaded items
      state = state.copyWith(
        mediaItems: mediaItems,
        totalCount: mediaItems.length,
        isLoading: false,
        errorMessage: null,
      );
    } catch (e) {
      // Handle errors by setting error message
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  /// Refreshes media items for pull-to-refresh functionality.
  ///
  /// This method is similar to [loadMediaItems] but clears existing items first
  /// to provide a fresh load experience. This is typically called when the user
  /// performs a pull-to-refresh gesture.
  ///
  /// **Validates: Requirements 2.1, 5.5**
  ///
  /// Example:
  /// ```dart
  /// await galleryNotifier.refreshMediaItems();
  /// ```
  Future<void> refreshMediaItems() async {
    // Clear existing items and set loading state
    state = state.copyWith(
      mediaItems: [],
      totalCount: 0,
      isLoading: true,
      errorMessage: null,
    );

    try {
      // Load fresh media items from repository
      final List<MediaItem> mediaItems = await _repository.loadRecentMedia(
        limit: 50,
      );

      // Update state with refreshed items
      state = state.copyWith(
        mediaItems: mediaItems,
        totalCount: mediaItems.length,
        isLoading: false,
        errorMessage: null,
      );
    } catch (e) {
      // Handle errors by setting error message
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  /// Deletes a media item from the device gallery.
  ///
  /// This method:
  /// 1. Adds the item ID to deletingItemIds to show deletion in progress
  /// 2. Calls the repository to delete the item
  /// 3. On success: removes the item from mediaItems and updates totalCount
  /// 4. On failure: sets errorMessage and keeps the item in the list
  /// 5. Removes the item ID from deletingItemIds when complete
  ///
  /// **Validates: Requirements 4.2, 4.3, 5.1, 5.2, 5.3**
  ///
  /// Parameters:
  /// - [item]: The media item to delete
  ///
  /// Returns:
  /// - `true` if deletion succeeded
  /// - `false` if deletion was cancelled or failed
  ///
  /// Example:
  /// ```dart
  /// final success = await galleryNotifier.deleteMediaItem(mediaItem);
  /// if (success) {
  ///   print('Item deleted successfully');
  /// }
  /// ```
  Future<bool> deleteMediaItem(MediaItem item) async {
    // Add item to deleting set to show deletion in progress
    final Set<String> updatedDeletingIds = Set<String>.from(
      state.deletingItemIds,
    )..add(item.id);

    state = state.copyWith(
      deletingItemIds: updatedDeletingIds,
      errorMessage: null,
    );

    try {
      // Call repository to delete the item
      final bool success = await _repository.deleteMediaItem(item.id);

      if (success) {
        // Remove item from media items list
        final List<MediaItem> updatedMediaItems = state.mediaItems
            .where((mediaItem) => mediaItem.id != item.id)
            .toList();

        // Update state with item removed
        final Set<String> finalDeletingIds = Set<String>.from(
          state.deletingItemIds,
        )..remove(item.id);

        state = state.copyWith(
          mediaItems: updatedMediaItems,
          totalCount: updatedMediaItems.length,
          deletingItemIds: finalDeletingIds,
          errorMessage: null,
        );

        return true;
      } else {
        // Deletion was cancelled or failed - remove from deleting set
        final Set<String> finalDeletingIds = Set<String>.from(
          state.deletingItemIds,
        )..remove(item.id);

        state = state.copyWith(deletingItemIds: finalDeletingIds);

        return false;
      }
    } catch (e) {
      // Handle errors - remove from deleting set and set error message
      final Set<String> finalDeletingIds = Set<String>.from(
        state.deletingItemIds,
      )..remove(item.id);

      state = state.copyWith(
        deletingItemIds: finalDeletingIds,
        errorMessage: e.toString(),
      );

      return false;
    }
  }

  /// Clears the error message from the state.
  ///
  /// This method resets the errorMessage to null, typically called after
  /// the user has acknowledged an error message.
  ///
  /// **Validates: Requirement 5.3**
  ///
  /// Example:
  /// ```dart
  /// galleryNotifier.clearError();
  /// ```
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

/// Provider for the gallery repository.
///
/// This provider creates and provides a [GalleryRepositoryImpl] instance
/// with all required service dependencies.
final galleryRepositoryProvider = Provider<GalleryRepository>((ref) {
  return GalleryRepositoryImpl(
    galleryService: GalleryService(),
    permissionService: PermissionService(),
    deletionService: DeletionService(),
  );
});

/// StateNotifierProvider for gallery state management.
///
/// This provider creates and provides a [GalleryStateNotifier] instance
/// that manages the gallery state throughout the application.
///
/// Usage:
/// ```dart
/// // In a ConsumerWidget
/// final galleryState = ref.watch(galleryStateProvider);
///
/// // To call methods
/// ref.read(galleryStateProvider.notifier).loadMediaItems();
/// ```
///
/// **Validates: Requirements 2.1, 2.2, 2.3, 4.2, 4.3, 5.1, 5.2, 5.3, 5.5**
final galleryStateProvider =
    StateNotifierProvider<GalleryStateNotifier, GalleryState>((ref) {
      final repository = ref.watch(galleryRepositoryProvider);
      return GalleryStateNotifier(repository);
    });
