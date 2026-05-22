import 'package:flutter/material.dart';
import '../../domain/models/media_item.dart';

/// A card widget that displays a single media item with thumbnail, delete button,
/// and video overlay indicator.
///
/// This widget implements:
/// - Thumbnail display (200x200 pixels) with memory optimization
/// - Loading indicator while thumbnail loads
/// - Error placeholder when thumbnail fails to load
/// - Delete button overlay in top-right corner
/// - Video icon overlay for video items in bottom-right corner
/// - Deletion in-progress indicator
/// - RepaintBoundary for performance optimization
/// - Accessibility semantics
///
/// **Validates: Requirements 3.1, 3.2, 3.3, 3.5, 5.4, 10.1**
class MediaItemCard extends StatefulWidget {
  /// The media item to display
  final MediaItem mediaItem;

  /// Callback when delete button is tapped
  final VoidCallback onDeleteTap;

  /// Whether this item is currently being deleted
  final bool isDeleting;

  const MediaItemCard({
    super.key,
    required this.mediaItem,
    required this.onDeleteTap,
    this.isDeleting = false,
  });

  @override
  State<MediaItemCard> createState() => _MediaItemCardState();
}

class _MediaItemCardState extends State<MediaItemCard> {
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _loadThumbnail();
  }

  @override
  void didUpdateWidget(MediaItemCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reload thumbnail if media item changed
    if (oldWidget.mediaItem.id != widget.mediaItem.id) {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });
      _loadThumbnail();
    }
  }

  /// Simulates thumbnail loading state
  /// In real implementation, this would coordinate with thumbnail loading from repository
  void _loadThumbnail() {
    // Check if thumbnail data is already available
    if (widget.mediaItem.thumbnailData != null) {
      setState(() {
        _isLoading = false;
        _hasError = false;
      });
    } else {
      // Simulate loading delay for thumbnails that need to be fetched
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          setState(() {
            _isLoading = false;
            // If still no thumbnail data after loading, show error
            _hasError = widget.mediaItem.thumbnailData == null;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isVideo = widget.mediaItem.type == MediaType.video;
    final semanticLabel = isVideo
        ? 'Video from ${_formatDate(widget.mediaItem.createdAt)}'
        : 'Photo from ${_formatDate(widget.mediaItem.createdAt)}';

    return RepaintBoundary(
      child: Semantics(
        label: semanticLabel,
        button: true,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Thumbnail image or placeholder
            _buildThumbnail(),

            // Video overlay icon (bottom-right)
            if (isVideo && !widget.isDeleting) _buildVideoOverlay(),

            // Delete button (top-right)
            if (!widget.isDeleting) _buildDeleteButton(),

            // Deletion in-progress overlay
            if (widget.isDeleting) _buildDeletionOverlay(),
          ],
        ),
      ),
    );
  }

  /// Builds the thumbnail image with loading and error states
  Widget _buildThumbnail() {
    if (_isLoading) {
      return Container(
        color: Colors.grey[300],
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_hasError || widget.mediaItem.thumbnailData == null) {
      return Container(
        color: Colors.grey[300],
        child: const Center(
          child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
        ),
      );
    }

    return Image.memory(
      widget.mediaItem.thumbnailData!,
      fit: BoxFit.cover,
      cacheWidth: 200,
      cacheHeight: 200,
      errorBuilder: (context, error, stackTrace) {
        // Handle image decoding errors
        return Container(
          color: Colors.grey[300],
          child: const Center(
            child: Icon(Icons.broken_image, size: 48, color: Colors.grey),
          ),
        );
      },
    );
  }

  /// Builds the video overlay icon in bottom-right corner
  Widget _buildVideoOverlay() {
    return Positioned(
      bottom: 8,
      right: 8,
      child: Semantics(
        label: 'Video indicator',
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Icon(
            Icons.play_circle_outline,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }

  /// Builds the delete button in top-right corner
  Widget _buildDeleteButton() {
    return Positioned(
      top: 4,
      right: 4,
      child: Semantics(
        label:
            'Delete ${widget.mediaItem.type == MediaType.video ? 'video' : 'photo'}',
        button: true,
        child: Material(
          color: Colors.transparent,
          child: IconButton(
            icon: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.delete, color: Colors.white, size: 20),
            ),
            onPressed: widget.onDeleteTap,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ),
      ),
    );
  }

  /// Builds the deletion in-progress overlay
  Widget _buildDeletionOverlay() {
    return Container(
      color: Colors.black.withValues(alpha: 0.5),
      child: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      ),
    );
  }

  /// Formats date for accessibility label
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
