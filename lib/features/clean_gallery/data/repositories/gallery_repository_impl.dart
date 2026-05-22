import 'package:flutter/services.dart';
import 'package:photo_manager/photo_manager.dart';
import '../../domain/models/media_item.dart';
import '../../domain/models/permission_state.dart';
import '../../domain/repositories/gallery_repository.dart';
import '../services/deletion_service.dart';
import '../services/gallery_service.dart';
import '../services/permission_service.dart';

/// Concrete implementation of [GalleryRepository] that coordinates between
/// [GalleryService], [PermissionService], and [DeletionService].
///
/// This implementation:
/// - Coordinates media loading through [GalleryService]
/// - Manages thumbnail caching by storing thumbnailData in [MediaItem]
/// - Delegates deletion operations to [DeletionService]
/// - Delegates permission operations to [PermissionService]
/// - Maps platform exceptions to user-friendly error messages
///
/// **Validates: Requirements 2.1, 2.2, 2.3, 3.1, 4.2, 9.5**
class GalleryRepositoryImpl implements GalleryRepository {
  final GalleryService _galleryService;
  final PermissionService _permissionService;
  final DeletionService _deletionService;

  /// Cache for storing loaded assets to enable thumbnail loading
  /// Maps media ID to AssetEntity
  final Map<String, AssetEntity> _assetCache = {};

  /// Creates a [GalleryRepositoryImpl] with required service dependencies.
  ///
  /// All three services must be provided:
  /// - [galleryService]: Handles gallery access and asset fetching
  /// - [permissionService]: Manages permission requests and status
  /// - [deletionService]: Handles media item deletion operations
  GalleryRepositoryImpl({
    required GalleryService galleryService,
    required PermissionService permissionService,
    required DeletionService deletionService,
  }) : _galleryService = galleryService,
       _permissionService = permissionService,
       _deletionService = deletionService;

  @override
  Future<List<MediaItem>> loadRecentMedia({int limit = 50}) async {
    try {
      // Initialize the gallery service
      await _galleryService.initialize();

      // Fetch recent assets from the device gallery
      final List<AssetEntity> assets = await _galleryService.fetchRecentAssets(
        limit: limit,
      );

      // Convert AssetEntity objects to MediaItem domain models
      final List<MediaItem> mediaItems = assets.map((asset) {
        // Cache the asset for later thumbnail loading
        _assetCache[asset.id] = asset;

        // Convert to domain model
        return _galleryService.assetToMediaItem(asset);
      }).toList();

      return mediaItems;
    } on PlatformException catch (e) {
      // Map platform exceptions to user-friendly messages
      throw Exception(_mapPlatformError(e));
    } catch (e) {
      // Handle unexpected errors
      throw Exception('Failed to load gallery content. Please try again.');
    }
  }

  @override
  Future<Uint8List?> loadThumbnail(
    String mediaId, {
    int width = 200,
    int height = 200,
  }) async {
    try {
      // Retrieve the asset from cache
      final AssetEntity? asset = _assetCache[mediaId];

      if (asset == null) {
        // Asset not found in cache - this shouldn't happen in normal flow
        // but we handle it gracefully
        return null;
      }

      // Load thumbnail using the gallery service
      final Uint8List? thumbnailData = await _galleryService.loadAssetThumbnail(
        asset,
        width: width,
        height: height,
      );

      // Return thumbnail data (null if loading failed)
      return thumbnailData;
    } catch (e) {
      // Return null on error to allow UI to display placeholder
      return null;
    }
  }

  @override
  Future<bool> deleteMediaItem(String mediaId) async {
    try {
      // Delegate deletion to the deletion service
      final deletionResult = await _deletionService.deleteMediaItem(mediaId);

      // Remove from cache if deletion was successful
      if (deletionResult.isSuccess) {
        _assetCache.remove(mediaId);
      }

      // Return true only if deletion was successful
      // Return false for cancellation or error
      return deletionResult.isSuccess;
    } on PlatformException catch (e) {
      // Map platform exceptions to user-friendly messages
      throw Exception(_mapPlatformError(e));
    } catch (e) {
      // Handle unexpected errors
      throw Exception('Failed to delete media item. Please try again.');
    }
  }

  @override
  Future<PermissionStatus> checkPermission() async {
    try {
      // Delegate to permission service
      return await _permissionService.checkGalleryPermission();
    } catch (e) {
      // Return notRequested on error
      return PermissionStatus.notRequested;
    }
  }

  @override
  Future<PermissionStatus> requestPermission() async {
    try {
      // Delegate to permission service
      return await _permissionService.requestGalleryPermission();
    } catch (e) {
      // Return denied on error
      return PermissionStatus.denied;
    }
  }

  /// Maps platform exceptions to user-friendly error messages.
  ///
  /// This method converts technical platform error codes and messages
  /// into messages that are understandable by end users.
  ///
  /// **Validates: Requirement 8.3** - User-friendly error messages
  String _mapPlatformError(PlatformException exception) {
    // Check error code for specific platform errors
    switch (exception.code) {
      case 'PERMISSION_DENIED':
        return 'Gallery access permission is required. Please grant permission in settings.';
      case 'ACCESS_DENIED':
        return 'Unable to access gallery. Please check your permissions.';
      case 'NOT_FOUND':
        return 'Media item not found. It may have been deleted.';
      case 'OPERATION_FAILED':
        return 'Operation failed. Please try again.';
      default:
        // Return a generic error message for unknown errors
        return 'An error occurred while accessing the gallery. Please try again.';
    }
  }
}
