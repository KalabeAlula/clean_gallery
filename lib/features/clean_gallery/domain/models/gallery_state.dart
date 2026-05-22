import 'media_item.dart';

/// State model for the gallery screen managed by Riverpod.
///
/// This model encapsulates all state information for the gallery display,
/// including loaded media items, loading status, error messages, and
/// deletion tracking.
///
/// **Validates: Requirements 2.1, 2.3, 5.4**
class GalleryState {
  /// List of media items currently loaded in the gallery
  final List<MediaItem> mediaItems;

  /// Indicates whether the gallery is currently loading media items
  final bool isLoading;

  /// Error message if an error occurred, null otherwise
  final String? errorMessage;

  /// Total count of loaded media items
  final int totalCount;

  /// Set of media item IDs that are currently being deleted
  final Set<String> deletingItemIds;

  const GalleryState({
    required this.mediaItems,
    required this.isLoading,
    this.errorMessage,
    required this.totalCount,
    this.deletingItemIds = const {},
  });

  /// Creates an initial empty state
  factory GalleryState.initial() {
    return const GalleryState(
      mediaItems: [],
      isLoading: false,
      errorMessage: null,
      totalCount: 0,
      deletingItemIds: {},
    );
  }

  /// Creates a loading state
  factory GalleryState.loading() {
    return const GalleryState(
      mediaItems: [],
      isLoading: true,
      errorMessage: null,
      totalCount: 0,
      deletingItemIds: {},
    );
  }

  /// Creates a copy of this GalleryState with the given fields replaced with new values
  GalleryState copyWith({
    List<MediaItem>? mediaItems,
    bool? isLoading,
    String? errorMessage,
    int? totalCount,
    Set<String>? deletingItemIds,
  }) {
    return GalleryState(
      mediaItems: mediaItems ?? this.mediaItems,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      totalCount: totalCount ?? this.totalCount,
      deletingItemIds: deletingItemIds ?? this.deletingItemIds,
    );
  }

  /// Returns true if there is an error message
  bool get hasError => errorMessage != null;

  /// Returns true if the gallery is empty (no items and not loading)
  bool get isEmpty => mediaItems.isEmpty && !isLoading;

  /// Checks if a specific media item is currently being deleted
  bool isItemDeleting(String itemId) => deletingItemIds.contains(itemId);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GalleryState &&
          runtimeType == other.runtimeType &&
          mediaItems == other.mediaItems &&
          isLoading == other.isLoading &&
          errorMessage == other.errorMessage &&
          totalCount == other.totalCount &&
          deletingItemIds == other.deletingItemIds;

  @override
  int get hashCode =>
      mediaItems.hashCode ^
      isLoading.hashCode ^
      errorMessage.hashCode ^
      totalCount.hashCode ^
      deletingItemIds.hashCode;

  @override
  String toString() {
    return 'GalleryState(mediaItems: ${mediaItems.length}, isLoading: $isLoading, '
        'errorMessage: $errorMessage, totalCount: $totalCount, '
        'deletingItemIds: ${deletingItemIds.length})';
  }
}
