# Implementation Plan: Clean Gallery App

## Overview

This implementation plan creates a standalone Flutter mobile application for browsing and deleting photos/videos from device gallery. The app follows clean architecture principles with Riverpod state management, using the photo_manager package (v3.0.0+) while respecting platform-specific permissions and security models.

## Tasks

- [x] 1. Create new Flutter project and set up dependencies
  - Create new Flutter project named "clean_gallery" using `flutter create clean_gallery`
  - Add photo_manager ^3.0.0 to pubspec.yaml
  - Add flutter_riverpod to pubspec.yaml for state management
  - Configure Android permissions in AndroidManifest.xml (READ_MEDIA_IMAGES, READ_MEDIA_VIDEO, READ_EXTERNAL_STORAGE, WRITE_EXTERNAL_STORAGE)
  - Configure iOS permissions in Info.plist (NSPhotoLibraryUsageDescription)
  - Set up project directory structure: lib/ with features/clean_gallery containing presentation, domain, and data subdirectories
  - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5, 6.6_

- [x] 2. Implement domain layer models and interfaces
  - [x] 2.1 Create MediaItem model with MediaType enum
    - Implement MediaItem class with id, type, createdAt, title, width, height, duration, thumbnailData properties
    - Implement copyWith method, equality operator, and hashCode
    - _Requirements: 2.2, 3.1_
  - [x] 2.2 Create GalleryState model
    - Implement GalleryState class with mediaItems, isLoading, errorMessage, totalCount, deletingItemIds properties
    - Implement copyWith method and helper getters (hasError, isEmpty, isItemDeleting)
    - _Requirements: 2.1, 2.3, 5.4_
  - [x] 2.3 Create PermissionState model with PermissionStatus enum
    - Implement PermissionStatus enum (notRequested, granted, denied, permanentlyDenied, limited)
    - Implement PermissionState class with status and message properties
    - Implement copyWith method and helper getters (isGranted, isDenied, canRequestAgain)
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5_
  - [x] 2.4 Create DeletionResult model with DeletionResultType enum
    - Implement DeletionResultType enum (success, cancelled, error)
    - Implement DeletionResult class with type, errorMessage, mediaId properties
    - Implement factory constructors (success, cancelled, error) and helper getters
    - _Requirements: 4.2, 4.3, 4.4, 4.5_
  - [x] 2.5 Create GalleryRepository interface
    - Define abstract methods: loadRecentMedia, loadThumbnail, deleteMediaItem, checkPermission, requestPermission
    - Add comprehensive documentation for each method
    - _Requirements: 2.1, 3.1, 4.2, 1.1_

- [ ]\* 2.6 Write unit tests for domain models
  - Test MediaItem equality, copyWith, and hashCode
  - Test GalleryState helper methods (isEmpty, hasError, isItemDeleting)
  - Test PermissionState helper methods (isGranted, isDenied, canRequestAgain)
  - Test DeletionResult factory constructors and helper getters
  - _Requirements: 2.1, 2.2, 2.3, 4.2, 4.3, 4.4_

- [x] 3. Implement data layer services
  - [x] 3.1 Create PermissionService
    - Implement requestGalleryPermission method with platform-specific logic (Android 13+, Android <13, iOS)
    - Implement checkGalleryPermission method
    - Implement openAppSettings method
    - Implement getPermissionRationale method
    - Handle iOS limited photo library access (PermissionStatus.limited)
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 8.1_
  - [x] 3.2 Create GalleryService
    - Implement initialize method for photo_manager setup
    - Implement fetchRecentAssets method to load 50 most recent items sorted by creation date descending
    - Implement loadAssetThumbnail method with 200x200 pixel dimensions
    - Implement assetToMediaItem conversion method
    - Handle both photo and video asset types
    - _Requirements: 2.1, 2.2, 2.3, 2.5, 3.1_
  - [x] 3.3 Create DeletionService
    - Implement deleteMediaItem method using photo_manager editor with system dialog
    - Implement error handling for deletion failures
    - Return appropriate DeletionResult based on operation outcome
    - Handle user cancellation gracefully
    - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5, 9.4_
  - [x] 3.4 Create GalleryRepositoryImpl
    - Create file at lib/features/clean_gallery/data/repositories/gallery_repository_impl.dart
    - Implement GalleryRepository interface with all five methods
    - Inject GalleryService, PermissionService, and DeletionService as dependencies
    - Coordinate loadRecentMedia by calling GalleryService.fetchRecentAssets and converting to MediaItem list
    - Coordinate loadThumbnail with basic caching (store thumbnailData in MediaItem)
    - Coordinate deleteMediaItem by calling DeletionService and returning success/failure boolean
    - Delegate checkPermission and requestPermission to PermissionService
    - Implement error mapping from platform exceptions to user-friendly messages
    - _Requirements: 2.1, 2.2, 2.3, 3.1, 4.2, 9.5_

- [ ]\* 3.5 Write unit tests for data layer services
  - Test PermissionService platform-specific permission logic
  - Test GalleryService asset fetching and conversion
  - Test DeletionService deletion result handling
  - Test GalleryRepositoryImpl coordination between services
  - Use mocks for photo_manager dependencies
  - _Requirements: 1.1, 1.2, 1.3, 2.1, 2.2, 4.2, 4.3_

- [~] 4. Checkpoint - Verify domain and data layers
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 5. Implement state management with Riverpod providers
  - [x] 5.1 Create PermissionStateProvider
    - Create file at lib/features/clean_gallery/presentation/providers/permission_state_provider.dart
    - Implement PermissionStateNotifier extending StateNotifier<PermissionState>
    - Inject PermissionService as dependency
    - Implement requestPermission method that calls service and updates state
    - Implement checkPermissionStatus method for initial permission check
    - Implement openAppSettings method that calls service
    - Create StateNotifierProvider for PermissionStateNotifier
    - Handle all permission states (notRequested, granted, denied, permanentlyDenied, limited)
    - _Requirements: 1.1, 1.2, 1.3, 1.4, 1.5, 8.1_
  - [x] 5.2 Create GalleryStateProvider
    - Create file at lib/features/clean_gallery/presentation/providers/gallery_state_provider.dart
    - Implement GalleryStateNotifier extending StateNotifier<GalleryState>
    - Inject GalleryRepository as dependency
    - Implement loadMediaItems method with loading state management (set isLoading=true, call repository, update mediaItems and totalCount)
    - Implement refreshMediaItems method for pull-to-refresh (similar to loadMediaItems but clears existing items first)
    - Implement deleteMediaItem method with deletion state tracking (add to deletingItemIds, call repository, remove from mediaItems on success, update totalCount)
    - Implement clearError method to reset errorMessage
    - Handle errors by setting errorMessage in state
    - Create StateNotifierProvider for GalleryStateNotifier
    - _Requirements: 2.1, 2.2, 2.3, 4.2, 4.3, 5.1, 5.2, 5.3, 5.5_

- [ ]\* 5.3 Write unit tests for state management
  - Test PermissionStateNotifier state transitions
  - Test GalleryStateNotifier load, refresh, and delete operations
  - Test error handling and state updates
  - Use mock GalleryRepository
  - _Requirements: 1.1, 2.1, 4.2, 5.1, 5.2, 5.3_

- [ ] 6. Implement presentation layer widgets
  - [~] 6.1 Create MediaItemCard widget
    - Create file at lib/features/clean_gallery/presentation/widgets/media_item_card.dart
    - Implement StatefulWidget that displays a single media item
    - Display thumbnail image (200x200 pixels) using Image.memory with cacheWidth/cacheHeight optimization
    - Show CircularProgressIndicator while thumbnail is loading
    - Display placeholder icon (Icons.broken_image) when thumbnail loading fails
    - Show delete button overlay (IconButton with Icons.delete) in top-right corner
    - Display video icon overlay (Icons.play_circle_outline) for video items in bottom-right corner
    - Show deletion in-progress indicator (CircularProgressIndicator overlay) when isDeleting is true
    - Use RepaintBoundary to isolate repaints
    - Add Semantics labels for accessibility
    - _Requirements: 3.1, 3.2, 3.3, 3.5, 5.4, 10.1_
  - [~] 6.2 Create MediaGridView widget
    - Create file at lib/features/clean_gallery/presentation/widgets/media_grid_view.dart
    - Implement StatelessWidget that displays media items in a grid
    - Use GridView.builder with SliverGridDelegateWithFixedCrossAxisCount
    - Set crossAxisCount to 3 for 3-column layout
    - Set crossAxisSpacing and mainAxisSpacing to 4 pixels
    - Set childAspectRatio to 1.0 for square items
    - Set cacheExtent to 500 for pre-loading items ahead
    - Render MediaItemCard for each media item
    - Pass onDeleteTap callback to each card
    - Handle empty list gracefully
    - _Requirements: 3.4, 9.2, 9.3, 10.2_
  - [~] 6.3 Create PermissionRequestWidget
    - Create file at lib/features/clean_gallery/presentation/widgets/permission_request_widget.dart
    - Implement StatelessWidget for permission request UI
    - Display permission rationale message from PermissionService
    - Show "Request Permission" ElevatedButton for denied state (calls onRequestPermission callback)
    - Show "Open Settings" ElevatedButton for permanentlyDenied state (calls onOpenSettings callback)
    - Display appropriate icon (Icons.photo_library) at top
    - Use Column layout with centered content
    - Handle different permission states with different messages
    - Style with Material Design 3 components
    - _Requirements: 1.5, 8.1_
  - [~] 6.4 Create EmptyGalleryWidget
    - Create file at lib/features/clean_gallery/presentation/widgets/empty_gallery_widget.dart
    - Implement StatelessWidget for empty state
    - Display "No photos or videos found" message
    - Show appropriate icon (Icons.photo_library_outlined)
    - Use Column layout with centered content
    - Style with muted colors to indicate empty state
    - _Requirements: 8.2_
  - [ ] 6.5 Create GalleryScreen widget
    - Create file at lib/features/clean_gallery/presentation/screens/gallery_screen.dart
    - Implement ConsumerWidget (Riverpod) with WidgetRef
    - Use Scaffold with AppBar showing "Clean Gallery" title
    - Watch PermissionStateProvider and GalleryStateProvider
    - Check permission state on build: if not granted, show PermissionRequestWidget
    - Display CircularProgressIndicator in center while isLoading is true
    - Render MediaGridView with media items when loaded
    - Implement RefreshIndicator wrapping MediaGridView for pull-to-refresh (calls refreshMediaItems)
    - Display total count of loaded media items in AppBar subtitle (e.g., "50 items")
    - Show error messages using ScaffoldMessenger.showSnackBar when errorMessage is not null
    - Show success message "Photo deleted successfully" after successful deletion
    - Show cancellation message "Deletion cancelled" when user cancels
    - Show error message "Failed to delete photo. Please try again." on deletion error
    - Handle empty gallery state by showing EmptyGalleryWidget when mediaItems is empty and not loading
    - Call loadMediaItems on initState if permission is granted
    - _Requirements: 2.1, 2.3, 4.1, 4.2, 4.3, 4.4, 5.1, 5.2, 5.3, 5.5, 8.2, 10.3, 10.4, 10.5_

- [ ]\* 6.6 Write widget tests for presentation layer
  - Test MediaItemCard displays thumbnail, delete button, and video overlay correctly
  - Test MediaItemCard shows loading and error states
  - Test MediaGridView uses 3-column layout with correct spacing
  - Test PermissionRequestWidget displays correct messages and buttons
  - Test EmptyGalleryWidget displays empty state message
  - Test GalleryScreen renders different states (loading, loaded, error, empty, permission denied)
  - Test delete button tap triggers callback
  - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5, 10.1, 10.2_

- [~] 7. Checkpoint - Verify presentation layer
  - Ensure all tests pass, ask the user if questions arise.

- [ ] 8. Create standalone app structure and main entry point
  - [ ] 8.1 Create main.dart with MaterialApp setup
    - Create/update file at lib/main.dart
    - Implement main() function with runApp call
    - Wrap MaterialApp with ProviderScope for Riverpod
    - Configure MaterialApp with title "Clean Gallery"
    - Set up theme with Material Design 3 (useMaterial3: true)
    - Configure primary color and color scheme
    - Set home to GalleryScreen
    - Set debugShowCheckedModeBanner to false
    - _Requirements: All requirements (app initialization)_
  - [ ] 8.2 Configure app metadata and branding
    - Update android:label in android/app/src/main/AndroidManifest.xml to "Clean Gallery"
    - Verify CFBundleName in ios/Runner/Info.plist is "clean_gallery"
    - Verify CFBundleDisplayName in ios/Runner/Info.plist is "Clean Gallery"
    - Verify app package name is appropriate (com.example.clean_gallery or custom)
    - _Requirements: All requirements (app branding)_

- [ ]\* 8.3 Write integration tests for complete app flow
  - Test app launches successfully with ProviderScope
  - Test permission request → gallery load → display flow
  - Test media item deletion flow with system dialog
  - Test error handling and recovery flows
  - Test pull-to-refresh functionality
  - Use mocked platform channels for photo_manager
  - _Requirements: 1.1, 2.1, 2.2, 4.1, 4.2, 4.3, 5.5, 8.1, 8.2, 8.3, 8.4_

- [~] 9. Final checkpoint - Complete standalone app verification
  - Ensure all tests pass, ask the user if questions arise.

## Notes

- Tasks marked with `*` are optional and can be skipped for faster MVP
- Each task references specific requirements for traceability
- Checkpoints ensure incremental validation
- This is a STANDALONE Flutter application in the clean_gallery directory
- The app uses Dart/Flutter with Riverpod state management
- All code follows clean architecture principles with clear separation of concerns
- Platform-specific logic is encapsulated in service layer
- Testing focuses on unit tests, widget tests, and integration tests (property-based testing is not applicable for this UI-heavy, platform-integration feature)
- Project structure: lib/features/clean_gallery/ with presentation/, domain/, and data/ subdirectories
- Current progress: Domain models and data services (3.1-3.3) are complete; GalleryRepositoryImpl (3.4) needs to be implemented next

## Task Dependency Graph

```json
{
  "waves": [
    { "id": 0, "tasks": ["1"] },
    { "id": 1, "tasks": ["2.1", "2.2", "2.3", "2.4", "2.5"] },
    { "id": 2, "tasks": ["2.6", "3.1", "3.2", "3.3"] },
    { "id": 3, "tasks": ["3.4", "3.5"] },
    { "id": 4, "tasks": ["5.1", "5.2"] },
    { "id": 5, "tasks": ["5.3", "6.1", "6.2", "6.3", "6.4"] },
    { "id": 6, "tasks": ["6.5", "6.6"] },
    { "id": 7, "tasks": ["8.1", "8.2"] },
    { "id": 8, "tasks": ["8.3"] }
  ]
}
```
