import 'package:flutter/material.dart';
import '../../domain/models/media_item.dart';
import 'media_item_card.dart';

/// A widget that displays media items in a 3-column grid layout
///
/// **Validates: Requirements 3.4, 9.2, 9.3, 10.2**
class MediaGridView extends StatelessWidget {
  /// List of media items to display in the grid
  final List<MediaItem> mediaItems;

  /// Callback function triggered when delete button is tapped on a media item
  final void Function(MediaItem) onDeleteTap;

  /// Whether the grid is currently loading
  final bool isLoading;

  const MediaGridView({
    super.key,
    required this.mediaItems,
    required this.onDeleteTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    // Handle empty list gracefully
    if (mediaItems.isEmpty && !isLoading) {
      return const Center(
        child: Text(
          'No media items to display',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    // Display grid of media items
    return GridView.builder(
      // Set cacheExtent to 500 for pre-loading items ahead (Requirement 9.3)
      cacheExtent: 500,
      // Use fixed cross axis count delegate for 3-column layout
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        // 3-column layout (Requirement 3.4)
        crossAxisCount: 3,
        // 4 pixels spacing between columns (Requirement 10.2)
        crossAxisSpacing: 4,
        // 4 pixels spacing between rows (Requirement 10.2)
        mainAxisSpacing: 4,
        // 1.0 aspect ratio for square items
        childAspectRatio: 1.0,
      ),
      // Number of items in the grid
      itemCount: mediaItems.length,
      // Builder function for each grid item
      itemBuilder: (context, index) {
        final mediaItem = mediaItems[index];

        // Render MediaItemCard for each media item
        return MediaItemCard(
          mediaItem: mediaItem,
          // Pass onDeleteTap callback to each card
          onDeleteTap: () => onDeleteTap(mediaItem),
        );
      },
    );
  }
}
