import 'dart:typed_data';
import 'package:photo_manager/photo_manager.dart';
import '../../domain/models/media_item.dart';

/// Service for accessing and managing device gallery content using photo_manager
///
/// **Validates: Requirements 2.1, 2.2, 2.3, 2.5, 3.1**
class GalleryService {
  /// Initialize the photo_manager plugin
  ///
  /// This must be called before any other gallery operations.
  /// Sets up the photo_manager plugin for accessing device gallery.
  ///
  /// **Validates: Requirement 2.1**
  Future<void> initialize() async {
    // Initialize photo_manager - this prepares the plugin for use
    // No explicit initialization method needed in photo_manager 3.0.0+
    // The plugin auto-initializes on first use
  }

  /// Fetch the 50 most recent media assets from device gallery
  ///
  /// Returns a list of [AssetEntity] objects sorted by creation date
  /// in descending order (newest first).
  ///
  /// [limit] specifies the maximum number of assets to fetch (default: 50)
  ///
  /// **Validates: Requirements 2.1, 2.2, 2.3**
  Future<List<AssetEntity>> fetchRecentAssets({int limit = 50}) async {
    // Get all asset paths (albums) from the device
    // RequestType.common includes both images and videos
    final List<AssetPathEntity> paths = await PhotoManager.getAssetPathList(
      type: RequestType.common,
      hasAll: true,
    );

    // If no paths found, return empty list
    if (paths.isEmpty) {
      return [];
    }

    // Get the "Recent" or "All" album (first path is typically the main gallery)
    final AssetPathEntity recentPath = paths.first;

    // Fetch assets from the path
    // - getAssetListRange fetches a range of assets
    // - start: 0 (beginning)
    // - end: limit (fetch up to limit items)
    // Assets are automatically sorted by creation date descending
    final List<AssetEntity> assets = await recentPath.getAssetListRange(
      start: 0,
      end: limit,
    );

    return assets;
  }

  /// Load thumbnail for a media asset
  ///
  /// Returns thumbnail data as [Uint8List] with specified dimensions.
  /// Returns null if thumbnail loading fails.
  ///
  /// [asset] is the asset entity to load thumbnail for
  /// [width] is the thumbnail width in pixels (default: 200)
  /// [height] is the thumbnail height in pixels (default: 200)
  ///
  /// **Validates: Requirement 3.1**
  Future<Uint8List?> loadAssetThumbnail(
    AssetEntity asset, {
    int width = 200,
    int height = 200,
  }) async {
    try {
      // Request thumbnail data from the asset
      // ThumbnailSize specifies the desired dimensions
      final Uint8List? thumbnailData = await asset.thumbnailDataWithSize(
        ThumbnailSize(width, height),
      );

      return thumbnailData;
    } catch (e) {
      // Return null if thumbnail loading fails
      // This allows the UI to display a placeholder
      return null;
    }
  }

  /// Convert AssetEntity to MediaItem domain model
  ///
  /// Transforms photo_manager's [AssetEntity] into the app's domain model.
  /// Handles both photo and video types.
  ///
  /// [asset] is the asset entity to convert
  ///
  /// **Validates: Requirements 2.2, 2.5**
  MediaItem assetToMediaItem(AssetEntity asset) {
    // Determine media type based on asset type
    final MediaType mediaType = asset.type == AssetType.video
        ? MediaType.video
        : MediaType.photo;

    // Create MediaItem with asset properties
    return MediaItem(
      id: asset.id,
      type: mediaType,
      createdAt: asset.createDateTime,
      title: asset.title,
      width: asset.width,
      height: asset.height,
      duration: asset.type == AssetType.video ? asset.duration : null,
      thumbnailData: null, // Thumbnail loaded separately for performance
    );
  }
}
