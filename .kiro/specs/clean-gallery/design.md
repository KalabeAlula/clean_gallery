# Design Document: Clean Gallery Feature

## Overview

The Clean Gallery feature is a Flutter mobile application module that enables users to efficiently browse and delete unwanted photos and videos from their device gallery. The feature integrates with the device's native photo library through the `photo_manager` package (v3.0.0+), respecting platform-specific storage permissions and security models on both Android and iOS.

### Key Design Goals

1. **Platform Compliance**: Adhere to Android Scoped Storage (API 30+) and iOS photo library sandbox requirements
2. **User Privacy**: Use system-provided deletion dialogs and minimal permission requests
3. **Performance**: Deliver smooth scrolling and responsive thumbnail loading
4. **User Experience**: Provide clear feedback for all operations and graceful error handling
5. **Maintainability**: Implement clean architecture with separation of concerns

### Technology Stack

- **Framework**: Flutter 3.7.2+
- **State Management**: Riverpod (already in project dependencies)
- **Gallery Access**: photo_manager ^3.0.0
- **Platform Integration**: Native Android/iOS permission systems
- **UI Components**: Material Design widgets with custom grid layout

## Architecture

### High-Level Architecture

The Clean Gallery feature follows a layered architecture pattern consistent with the existing Flutter project structure:

```
┌─────────────────────────────────────────────────────────┐
│                    Presentation Layer                    │
│  (Widgets, UI Components, User Interaction Handlers)    │
└─────────────────────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────┐
│                   State Management Layer                 │
│         (Riverpod Providers, State Notifiers)           │
└─────────────────────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────┐
│                     Service Layer                        │
│  (Gallery Service, Permission Service, Deletion Service) │
└─────────────────────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────┐
│                   Platform Integration                   │
│         (photo_manager, Native Permissions)             │
└─────────────────────────────────────────────────────────┘
```

### Directory Structure

Following the existing project structure, the Clean Gallery feature will be organized as:

```
lib/
├── features/
│   └── clean_gallery/
│       ├── presentation/
│       │   ├── screens/
│       │   │   └── gallery_screen.dart
│       │   ├── widgets/
│       │   │   ├── media_grid_view.dart
│       │   │   ├── media_item_card.dart
│       │   │   ├── permission_request_widget.dart
│       │   │   └── empty_gallery_widget.dart
│       │   └── providers/
│       │       ├── gallery_state_provider.dart
│       │       └── permission_state_provider.dart
│       ├── domain/
│       │   ├── models/
│       │   │   ├── media_item.dart
│       │   │   └── gallery_state.dart
│       │   └── repositories/
│       │       └── gallery_repository.dart
│       └── data/
│           ├── services/
│           │   ├── gallery_service.dart
│           │   ├── permission_service.dart
│           │   └── deletion_service.dart
│           └── repositories/
│               └── gallery_repository_impl.dart
└── router/
    └── (add clean_gallery route)
```

### Architectural Patterns

1. **Feature-Based Organization**: All Clean Gallery code is contained within `features/clean_gallery/`
2. **Clean Architecture**: Separation into presentation, domain, and data layers
3. **Repository Pattern**: Abstract gallery operations behind repository interface
4. **Provider Pattern**: Use Riverpod for dependency injection and state management
5. **Service Layer**: Encapsulate platform-specific logic in dedicated services

## Components and Interfaces

### 1. Presentation Layer Components

#### GalleryScreen (Widget)

The main screen widget that orchestrates the gallery display and user interactions.

**Responsibilities:**

- Render the overall screen layout
- Handle pull-to-refresh gesture
- Display loading states and error messages
- Coordinate between permission requests and gallery display

**Key Methods:**

```dart
class GalleryScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref);
}
```

#### MediaGridView (Widget)

Displays media items in a 3-column grid layout with thumbnails.

**Responsibilities:**

- Render grid of media items
- Handle scroll performance optimization
- Display loading indicators for thumbnails
- Show video overlay icons

**Properties:**

- `mediaItems: List<MediaItem>` - List of media items to display
- `onDeleteTap: Function(MediaItem)` - Callback for delete button tap
- `isLoading: bool` - Loading state indicator

#### MediaItemCard (Widget)

Individual card widget representing a single media item in the grid.

**Responsibilities:**

- Display thumbnail image (200x200 pixels)
- Show delete button overlay
- Display video icon for video items
- Handle loading and error states for thumbnails

**Properties:**

- `mediaItem: MediaItem` - The media item to display
- `onDeleteTap: VoidCallback` - Delete button callback
- `isDeleting: bool` - Deletion in progress indicator

#### PermissionRequestWidget (Widget)

Displays permission request UI and handles permission denial scenarios.

**Responsibilities:**

- Show permission rationale to user
- Trigger permission request
- Provide button to open system settings
- Display appropriate messages for different permission states

**Properties:**

- `permissionState: PermissionState` - Current permission status
- `onRequestPermission: VoidCallback` - Permission request callback
- `onOpenSettings: VoidCallback` - Open settings callback

#### EmptyGalleryWidget (Widget)

Displays a message when no media items are available.

**Responsibilities:**

- Show user-friendly empty state message
- Provide visual feedback for empty gallery

### 2. State Management Components

#### GalleryStateProvider (Riverpod Provider)

Manages the state of the gallery including media items, loading states, and errors.

**State:**

```dart
class GalleryState {
  final List<MediaItem> mediaItems;
  final bool isLoading;
  final String? errorMessage;
  final int totalCount;

  GalleryState({
    required this.mediaItems,
    required this.isLoading,
    this.errorMessage,
    required this.totalCount,
  });
}
```

**Methods:**

```dart
class GalleryStateNotifier extends StateNotifier<GalleryState> {
  Future<void> loadMediaItems();
  Future<void> refreshMediaItems();
  Future<void> deleteMediaItem(MediaItem item);
  void clearError();
}
```

#### PermissionStateProvider (Riverpod Provider)

Manages permission state and handles permission requests.

**State:**

```dart
enum PermissionStatus {
  notRequested,
  granted,
  denied,
  permanentlyDenied,
  limited, // iOS only
}

class PermissionState {
  final PermissionStatus status;
  final String? message;

  PermissionState({
    required this.status,
    this.message,
  });
}
```

**Methods:**

```dart
class PermissionStateNotifier extends StateNotifier<PermissionState> {
  Future<void> requestPermission();
  Future<void> checkPermissionStatus();
  Future<void> openAppSettings();
}
```

### 3. Domain Layer Components

#### MediaItem (Model)

Represents a photo or video item from the device gallery.

**Properties:**

```dart
class MediaItem {
  final String id;
  final MediaType type; // photo or video
  final DateTime createdAt;
  final String? title;
  final int? width;
  final int? height;
  final int? duration; // for videos, in seconds
  final Uint8List? thumbnailData; // cached thumbnail

  MediaItem({
    required this.id,
    required this.type,
    required this.createdAt,
    this.title,
    this.width,
    this.height,
    this.duration,
    this.thumbnailData,
  });
}

enum MediaType { photo, video }
```

#### GalleryRepository (Interface)

Abstract interface for gallery operations, allowing for testability and platform abstraction.

**Methods:**

```dart
abstract class GalleryRepository {
  /// Load recent media items from device gallery
  /// Returns up to [limit] items sorted by creation date descending
  Future<List<MediaItem>> loadRecentMedia({int limit = 50});

  /// Load thumbnail for a specific media item
  /// Returns thumbnail data as Uint8List
  Future<Uint8List?> loadThumbnail(String mediaId, {int width = 200, int height = 200});

  /// Delete a media item from device storage
  /// Returns true if deletion succeeded, false otherwise
  Future<bool> deleteMediaItem(String mediaId);

  /// Check if gallery access permission is granted
  Future<PermissionStatus> checkPermission();

  /// Request gallery access permission
  Future<PermissionStatus> requestPermission();
}
```

### 4. Data Layer Components

#### GalleryService

Wraps the `photo_manager` package and provides gallery access functionality.

**Responsibilities:**

- Initialize photo_manager
- Fetch media assets from device
- Load thumbnails with caching
- Convert photo_manager types to domain models

**Key Methods:**

```dart
class GalleryService {
  /// Initialize the photo_manager plugin
  Future<void> initialize();

  /// Fetch recent media assets
  Future<List<AssetEntity>> fetchRecentAssets({int limit = 50});

  /// Load thumbnail for an asset
  Future<Uint8List?> loadAssetThumbnail(AssetEntity asset, {int width = 200, int height = 200});

  /// Convert AssetEntity to MediaItem domain model
  MediaItem assetToMediaItem(AssetEntity asset);
}
```

#### PermissionService

Handles platform-specific permission requests and status checks.

**Responsibilities:**

- Request appropriate permissions based on platform and OS version
- Check current permission status
- Open system settings for permission management
- Provide user-friendly permission messages

**Key Methods:**

```dart
class PermissionService {
  /// Request gallery permissions based on platform
  /// Android 13+: READ_MEDIA_IMAGES, READ_MEDIA_VIDEO
  /// Android <13: READ_EXTERNAL_STORAGE
  /// iOS: Photo Library Access
  Future<PermissionStatus> requestGalleryPermission();

  /// Check current permission status
  Future<PermissionStatus> checkGalleryPermission();

  /// Open app settings for manual permission grant
  Future<void> openAppSettings();

  /// Get platform-specific permission rationale message
  String getPermissionRationale();
}
```

#### DeletionService

Manages media item deletion using platform-specific system dialogs.

**Responsibilities:**

- Trigger system deletion dialog
- Handle deletion confirmation/cancellation
- Provide deletion status feedback
- Handle deletion errors

**Key Methods:**

```dart
class DeletionService {
  /// Delete a media item using system dialog
  /// Returns DeletionResult indicating success, cancellation, or error
  Future<DeletionResult> deleteMediaItem(String mediaId);

  /// Delete multiple media items
  Future<List<DeletionResult>> deleteMultipleItems(List<String> mediaIds);
}

enum DeletionResult {
  success,
  cancelled,
  error,
}
```

#### GalleryRepositoryImpl

Concrete implementation of GalleryRepository that coordinates between services.

**Responsibilities:**

- Implement repository interface
- Coordinate between GalleryService, PermissionService, and DeletionService
- Handle error mapping and transformation
- Manage thumbnail caching strategy

**Key Methods:**

```dart
class GalleryRepositoryImpl implements GalleryRepository {
  final GalleryService _galleryService;
  final PermissionService _permissionService;
  final DeletionService _deletionService;

  GalleryRepositoryImpl({
    required GalleryService galleryService,
    required PermissionService permissionService,
    required DeletionService deletionService,
  });

  @override
  Future<List<MediaItem>> loadRecentMedia({int limit = 50}) async {
    // Implementation coordinates with GalleryService
  }

  @override
  Future<Uint8List?> loadThumbnail(String mediaId, {int width = 200, int height = 200}) async {
    // Implementation with caching logic
  }

  @override
  Future<bool> deleteMediaItem(String mediaId) async {
    // Implementation coordinates with DeletionService
  }

  @override
  Future<PermissionStatus> checkPermission() async {
    // Implementation delegates to PermissionService
  }

  @override
  Future<PermissionStatus> requestPermission() async {
    // Implementation delegates to PermissionService
  }
}
```

## Data Models

### MediaItem

The core domain model representing a gallery media item.

```dart
class MediaItem {
  final String id;
  final MediaType type;
  final DateTime createdAt;
  final String? title;
  final int? width;
  final int? height;
  final int? duration;
  final Uint8List? thumbnailData;

  MediaItem({
    required this.id,
    required this.type,
    required this.createdAt,
    this.title,
    this.width,
    this.height,
    this.duration,
    this.thumbnailData,
  });

  MediaItem copyWith({
    String? id,
    MediaType? type,
    DateTime? createdAt,
    String? title,
    int? width,
    int? height,
    int? duration,
    Uint8List? thumbnailData,
  }) {
    return MediaItem(
      id: id ?? this.id,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      title: title ?? this.title,
      width: width ?? this.width,
      height: height ?? this.height,
      duration: duration ?? this.duration,
      thumbnailData: thumbnailData ?? this.thumbnailData,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MediaItem &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;
}

enum MediaType { photo, video }
```

### GalleryState

State model for the gallery screen managed by Riverpod.

```dart
class GalleryState {
  final List<MediaItem> mediaItems;
  final bool isLoading;
  final String? errorMessage;
  final int totalCount;
  final Set<String> deletingItemIds;

  GalleryState({
    required this.mediaItems,
    required this.isLoading,
    this.errorMessage,
    required this.totalCount,
    this.deletingItemIds = const {},
  });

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

  bool get hasError => errorMessage != null;
  bool get isEmpty => mediaItems.isEmpty && !isLoading;
  bool isItemDeleting(String itemId) => deletingItemIds.contains(itemId);
}
```

### PermissionState

State model for permission management.

```dart
enum PermissionStatus {
  notRequested,
  granted,
  denied,
  permanentlyDenied,
  limited,
}

class PermissionState {
  final PermissionStatus status;
  final String? message;

  PermissionState({
    required this.status,
    this.message,
  });

  PermissionState copyWith({
    PermissionStatus? status,
    String? message,
  }) {
    return PermissionState(
      status: status ?? this.status,
      message: message,
    );
  }

  bool get isGranted => status == PermissionStatus.granted || status == PermissionStatus.limited;
  bool get isDenied => status == PermissionStatus.denied || status == PermissionStatus.permanentlyDenied;
  bool get canRequestAgain => status != PermissionStatus.permanentlyDenied;
}
```

### DeletionResult

Result model for deletion operations.

```dart
enum DeletionResultType {
  success,
  cancelled,
  error,
}

class DeletionResult {
  final DeletionResultType type;
  final String? errorMessage;
  final String mediaId;

  DeletionResult({
    required this.type,
    required this.mediaId,
    this.errorMessage,
  });

  bool get isSuccess => type == DeletionResultType.success;
  bool get isCancelled => type == DeletionResultType.cancelled;
  bool get isError => type == DeletionResultType.error;

  factory DeletionResult.success(String mediaId) {
    return DeletionResult(
      type: DeletionResultType.success,
      mediaId: mediaId,
    );
  }

  factory DeletionResult.cancelled(String mediaId) {
    return DeletionResult(
      type: DeletionResultType.cancelled,
      mediaId: mediaId,
    );
  }

  factory DeletionResult.error(String mediaId, String errorMessage) {
    return DeletionResult(
      type: DeletionResultType.error,
      mediaId: mediaId,
      errorMessage: errorMessage,
    );
  }
}
```

## Correctness Properties

**Property-based testing is not applicable to the Clean Gallery feature.**

This feature is primarily focused on:

- **UI rendering and layout** (grid views, thumbnails, overlays) - requires visual verification
- **Platform integration** (photo_manager, native permissions) - external dependencies
- **Side-effect operations** (deletion, permission requests) - no return values for property assertions
- **System dialog dependency** (deletion confirmation) - non-deterministic from app perspective

These characteristics make example-based unit testing, widget testing, and integration testing more appropriate than property-based testing. See the Testing Strategy section for the comprehensive testing approach.

## Error Handling

### Error Categories

The Clean Gallery feature handles four main categories of errors:

1. **Permission Errors**: User denies or revokes gallery access
2. **Platform Errors**: photo_manager or native platform failures
3. **Deletion Errors**: Failures during media item deletion
4. **Loading Errors**: Failures when fetching media or thumbnails

### Error Handling Strategy

#### 1. Permission Errors

**Scenario**: User denies permission or permission is revoked

**Handling:**

- Display `PermissionRequestWidget` with clear rationale
- Provide "Request Permission" button for initial denial
- Provide "Open Settings" button for permanent denial
- Show platform-specific permission messages

**User Feedback:**

```
Initial Denial: "Gallery access is required to view and delete photos. Please grant permission."
Permanent Denial: "Gallery access was denied. Please enable it in Settings > Apps > Clean Gallery > Permissions."
```

#### 2. Platform Errors

**Scenario**: photo_manager initialization fails or platform API errors occur

**Handling:**

- Catch exceptions from photo_manager operations
- Log error details for debugging
- Display user-friendly error message
- Provide retry mechanism

**User Feedback:**

```
"Unable to access gallery. Please try again."
```

**Implementation:**

```dart
try {
  await PhotoManager.requestPermissionExtend();
} on PlatformException catch (e) {
  _logger.error('Platform error: ${e.message}');
  state = state.copyWith(
    errorMessage: 'Unable to access gallery. Please try again.',
    isLoading: false,
  );
}
```

#### 3. Deletion Errors

**Scenario**: Media item deletion fails due to system restrictions or errors

**Handling:**

- Catch deletion failures from photo_manager
- Keep media item in grid view
- Display specific error message
- Log error for debugging

**User Feedback:**

```
Success: "Photo deleted successfully"
Cancelled: "Deletion cancelled"
Error: "Failed to delete photo. Please try again."
```

**Implementation:**

```dart
Future<DeletionResult> deleteMediaItem(String mediaId) async {
  try {
    final result = await PhotoManager.editor.deleteWithIds([mediaId]);
    if (result.isEmpty) {
      return DeletionResult.error(mediaId, 'Deletion failed');
    }
    return DeletionResult.success(mediaId);
  } catch (e) {
    _logger.error('Deletion error: $e');
    return DeletionResult.error(mediaId, e.toString());
  }
}
```

#### 4. Loading Errors

**Scenario**: Failed to load media items or thumbnails

**Handling:**

- Display placeholder icon for failed thumbnails
- Show error message for complete loading failure
- Provide pull-to-refresh to retry
- Continue showing previously loaded items if available

**User Feedback:**

```
Empty Gallery: "No photos or videos found"
Loading Error: "Failed to load gallery. Pull down to refresh."
Thumbnail Error: Display placeholder icon (no message)
```

### Error Recovery Mechanisms

1. **Automatic Retry**: Thumbnail loading failures retry once automatically
2. **Manual Retry**: Pull-to-refresh gesture allows user to retry loading
3. **Graceful Degradation**: Show placeholder icons for failed thumbnails while keeping grid functional
4. **State Preservation**: Maintain loaded items even when errors occur during refresh
5. **Clear Error Messages**: All error messages include actionable guidance

### Logging Strategy

All errors are logged with appropriate severity levels:

```dart
class ErrorLogger {
  void logPermissionError(String message) {
    // Log with INFO level - expected user action
  }

  void logPlatformError(String message, dynamic error, StackTrace? stackTrace) {
    // Log with ERROR level - unexpected platform issue
  }

  void logDeletionError(String mediaId, dynamic error) {
    // Log with WARNING level - operation failure
  }

  void logLoadingError(String message, dynamic error) {
    // Log with WARNING level - recoverable error
  }
}
```

## Testing Strategy

### Overview

The Clean Gallery feature testing strategy focuses on **unit tests**, **widget tests**, and **integration tests**. Property-based testing is **not applicable** for this feature because it primarily involves:

- **UI rendering and layout** (grid views, thumbnails, overlays)
- **Platform integration** (photo_manager, native permissions)
- **Side-effect operations** (deletion, permission requests)
- **External dependencies** (device gallery, system dialogs)

These characteristics make example-based testing and integration testing more appropriate than property-based testing.

### Testing Approach

#### 1. Unit Tests

Unit tests verify individual components in isolation using mocks for dependencies.

**Coverage Areas:**

**Service Layer Tests:**

- `GalleryService`: Test asset fetching, thumbnail loading, and model conversion
- `PermissionService`: Test permission status checks and request logic
- `DeletionService`: Test deletion result handling and error cases
- `GalleryRepositoryImpl`: Test coordination between services

**State Management Tests:**

- `GalleryStateNotifier`: Test state transitions during load, refresh, and delete operations
- `PermissionStateNotifier`: Test permission state changes

**Model Tests:**

- `MediaItem`: Test equality, copyWith, and hashCode
- `GalleryState`: Test state helpers (isEmpty, hasError, isItemDeleting)
- `PermissionState`: Test status helpers (isGranted, isDenied, canRequestAgain)

**Example Unit Tests:**

```dart
// Test: GalleryService converts AssetEntity to MediaItem correctly
test('assetToMediaItem converts photo asset correctly', () {
  final mockAsset = MockAssetEntity(
    id: 'test-123',
    type: AssetType.image,
    createDateTime: DateTime(2024, 1, 1),
  );

  final result = galleryService.assetToMediaItem(mockAsset);

  expect(result.id, 'test-123');
  expect(result.type, MediaType.photo);
  expect(result.createdAt, DateTime(2024, 1, 1));
});

// Test: DeletionService handles cancellation correctly
test('deleteMediaItem returns cancelled when user cancels', () async {
  when(mockPhotoManager.deleteWithIds(any))
      .thenAnswer((_) async => []);

  final result = await deletionService.deleteMediaItem('test-123');

  expect(result.type, DeletionResultType.cancelled);
  expect(result.mediaId, 'test-123');
});

// Test: GalleryStateNotifier updates state on successful load
test('loadMediaItems updates state with media items', () async {
  final mockItems = [
    MediaItem(id: '1', type: MediaType.photo, createdAt: DateTime.now()),
    MediaItem(id: '2', type: MediaType.video, createdAt: DateTime.now()),
  ];

  when(mockRepository.loadRecentMedia(limit: 50))
      .thenAnswer((_) async => mockItems);

  await notifier.loadMediaItems();

  expect(notifier.state.mediaItems, mockItems);
  expect(notifier.state.isLoading, false);
  expect(notifier.state.totalCount, 2);
});
```

#### 2. Widget Tests

Widget tests verify UI components render correctly and handle user interactions.

**Coverage Areas:**

**Widget Rendering:**

- `MediaItemCard`: Verify thumbnail display, delete button, video overlay, loading states
- `MediaGridView`: Verify grid layout, 3-column structure, spacing
- `PermissionRequestWidget`: Verify permission messages and buttons
- `EmptyGalleryWidget`: Verify empty state message
- `GalleryScreen`: Verify overall layout and state-based rendering

**User Interactions:**

- Delete button tap triggers callback
- Pull-to-refresh gesture triggers refresh
- Permission request button triggers permission flow

**Example Widget Tests:**

```dart
// Test: MediaItemCard displays video overlay for video items
testWidgets('MediaItemCard shows video icon for video type', (tester) async {
  final videoItem = MediaItem(
    id: 'video-1',
    type: MediaType.video,
    createdAt: DateTime.now(),
  );

  await tester.pumpWidget(
    MaterialApp(
      home: MediaItemCard(
        mediaItem: videoItem,
        onDeleteTap: () {},
      ),
    ),
  );

  expect(find.byIcon(Icons.play_circle_outline), findsOneWidget);
});

// Test: MediaGridView displays items in 3-column grid
testWidgets('MediaGridView uses 3-column layout', (tester) async {
  final items = List.generate(
    9,
    (i) => MediaItem(id: '$i', type: MediaType.photo, createdAt: DateTime.now()),
  );

  await tester.pumpWidget(
    MaterialApp(
      home: MediaGridView(
        mediaItems: items,
        onDeleteTap: (_) {},
      ),
    ),
  );

  final gridView = tester.widget<GridView>(find.byType(GridView));
  final delegate = gridView.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;

  expect(delegate.crossAxisCount, 3);
  expect(delegate.crossAxisSpacing, 4);
  expect(delegate.mainAxisSpacing, 4);
});
```

#### 3. Integration Tests

Integration tests verify the complete feature flow with real or mocked platform dependencies.

**Coverage Areas:**

**End-to-End Flows:**

- Permission request → Gallery load → Display flow
- Media item deletion flow with system dialog
- Error handling and recovery flows
- Pull-to-refresh functionality

**Platform Integration:**

- photo_manager integration (with mocked platform channels)
- Permission system integration
- System deletion dialog integration

**Example Integration Tests:**

```dart
// Test: Complete deletion flow
testWidgets('User can delete a media item successfully', (tester) async {
  // Setup mock platform channel for photo_manager
  setupMockPhotoManager();

  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(home: GalleryScreen()),
    ),
  );

  // Wait for gallery to load
  await tester.pumpAndSettle();

  // Verify items are displayed
  expect(find.byType(MediaItemCard), findsWidgets);

  // Tap delete button on first item
  await tester.tap(find.byIcon(Icons.delete).first);
  await tester.pumpAndSettle();

  // Verify system dialog appears (mocked)
  // Confirm deletion
  await confirmSystemDialog();
  await tester.pumpAndSettle();

  // Verify success message
  expect(find.text('Photo deleted successfully'), findsOneWidget);

  // Verify item is removed from grid
  final itemCountAfter = tester.widgetList(find.byType(MediaItemCard)).length;
  expect(itemCountAfter, lessThan(initialItemCount));
});
```

#### 4. Mock-Based Testing Strategy

Since the feature heavily depends on platform APIs, comprehensive mocking is essential:

**Mock Components:**

```dart
// Mock photo_manager AssetEntity
class MockAssetEntity extends Mock implements AssetEntity {}

// Mock photo_manager PhotoManager
class MockPhotoManager extends Mock implements PhotoManager {}

// Mock GalleryRepository for state notifier tests
class MockGalleryRepository extends Mock implements GalleryRepository {}

// Mock PermissionService for integration tests
class MockPermissionService extends Mock implements PermissionService {}
```

**Mocking Strategy:**

- Use `mockito` or `mocktail` for generating mocks
- Mock platform channels for photo_manager operations
- Mock system dialogs for deletion confirmation
- Use fake data generators for MediaItem test data

#### 5. Test Coverage Goals

**Minimum Coverage Targets:**

- Unit Tests: 90% coverage for service and state management layers
- Widget Tests: 80% coverage for UI components
- Integration Tests: Cover all critical user flows (permission, load, delete, error handling)

**Critical Paths to Test:**

1. First-time permission request flow
2. Successful media loading and display
3. Successful deletion with confirmation
4. Deletion cancellation
5. Permission denial handling
6. Empty gallery state
7. Error recovery with pull-to-refresh
8. Thumbnail loading failures

### Test Organization

Tests will be organized following Flutter conventions:

```
test/
├── features/
│   └── clean_gallery/
│       ├── data/
│       │   ├── services/
│       │   │   ├── gallery_service_test.dart
│       │   │   ├── permission_service_test.dart
│       │   │   └── deletion_service_test.dart
│       │   └── repositories/
│       │       └── gallery_repository_impl_test.dart
│       ├── domain/
│       │   └── models/
│       │       ├── media_item_test.dart
│       │       ├── gallery_state_test.dart
│       │       └── permission_state_test.dart
│       ├── presentation/
│       │   ├── providers/
│       │   │   ├── gallery_state_provider_test.dart
│       │   │   └── permission_state_provider_test.dart
│       │   └── widgets/
│       │       ├── media_grid_view_test.dart
│       │       ├── media_item_card_test.dart
│       │       ├── permission_request_widget_test.dart
│       │       └── empty_gallery_widget_test.dart
│       └── integration/
│           ├── gallery_flow_test.dart
│           ├── deletion_flow_test.dart
│           └── permission_flow_test.dart
└── helpers/
    ├── mock_photo_manager.dart
    ├── test_data_generators.dart
    └── platform_channel_mocks.dart
```

### Why Property-Based Testing Is Not Applicable

Property-based testing (PBT) is not suitable for the Clean Gallery feature because:

1. **UI Rendering Focus**: The feature is primarily about displaying thumbnails in a grid layout, which requires visual verification rather than property verification
2. **Platform Integration**: Core functionality depends on photo_manager and native platform APIs, which are external dependencies not suitable for PBT
3. **Side-Effect Operations**: Deletion and permission requests are side-effect operations with no return values to assert universal properties on
4. **System Dialog Dependency**: Deletion uses system-provided dialogs, making behavior non-deterministic from the app's perspective
5. **Limited Input Variation**: The feature doesn't have complex input spaces that would benefit from randomized testing

Instead, the testing strategy uses:

- **Example-based unit tests** for service logic and state management
- **Widget tests** for UI component verification
- **Integration tests** for end-to-end flow validation
- **Mock-based tests** for platform API interactions

## Platform-Specific Implementation Details

### Android Configuration

#### AndroidManifest.xml

Add the following permissions to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- For Android 13+ (API 33+) -->
    <uses-permission android:name="android.permission.READ_MEDIA_IMAGES" />
    <uses-permission android:name="android.permission.READ_MEDIA_VIDEO" />

    <!-- For Android 12 and below (API 32 and below) -->
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"
        android:maxSdkVersion="32" />
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"
        android:maxSdkVersion="29" />

    <application>
        <!-- Application configuration -->
    </application>
</manifest>
```

#### Android Version Handling

The `PermissionService` must handle different Android versions:

```dart
Future<PermissionStatus> _requestAndroidPermission() async {
  if (Platform.isAndroid) {
    final androidInfo = await DeviceInfoPlugin().androidInfo;

    if (androidInfo.version.sdkInt >= 33) {
      // Android 13+ (API 33+): Request granular media permissions
      final images = await Permission.photos.request();
      final videos = await Permission.videos.request();

      if (images.isGranted && videos.isGranted) {
        return PermissionStatus.granted;
      } else if (images.isDenied || videos.isDenied) {
        return PermissionStatus.denied;
      } else {
        return PermissionStatus.permanentlyDenied;
      }
    } else {
      // Android 12 and below: Request READ_EXTERNAL_STORAGE
      final status = await Permission.storage.request();
      return _mapPermissionStatus(status);
    }
  }
  throw UnsupportedError('Not Android platform');
}
```

#### Scoped Storage Compliance

For Android 11+ (API 30+), the app must use Scoped Storage APIs:

- **DO NOT** request `MANAGE_EXTERNAL_STORAGE` permission
- **DO** use photo_manager's built-in Scoped Storage support
- **DO** use system deletion dialogs via `PhotoManager.editor.deleteWithIds()`

The photo_manager package (v3.0.0+) automatically handles Scoped Storage, so no additional configuration is needed beyond proper permission declarations.

### iOS Configuration

#### Info.plist

Add the following key to `ios/Runner/Info.plist`:

```xml
<key>NSPhotoLibraryUsageDescription</key>
<string>This app needs access to your photo library to help you manage and delete unwanted photos and videos.</string>
```

#### iOS Permission Handling

iOS has simpler permission handling:

```dart
Future<PermissionStatus> _requestIOSPermission() async {
  if (Platform.isIOS) {
    final status = await PhotoManager.requestPermissionExtend();

    switch (status) {
      case PermissionState.authorized:
        return PermissionStatus.granted;
      case PermissionState.limited:
        return PermissionStatus.limited; // iOS 14+ limited access
      case PermissionState.denied:
        return PermissionStatus.denied;
      case PermissionState.restricted:
        return PermissionStatus.permanentlyDenied;
      default:
        return PermissionStatus.notRequested;
    }
  }
  throw UnsupportedError('Not iOS platform');
}
```

#### iOS Limited Photo Library Access

iOS 14+ introduced "Limited Photo Library Access" where users can select specific photos to share with the app. The app must handle this gracefully:

- Display appropriate message when `PermissionStatus.limited` is returned
- Allow users to manage selected photos through system settings
- Don't repeatedly prompt for full access

## Performance Optimization

### Thumbnail Loading Strategy

#### Lazy Loading

Thumbnails are loaded only when they become visible in the viewport:

```dart
class MediaItemCard extends StatefulWidget {
  @override
  State<MediaItemCard> createState() => _MediaItemCardState();
}

class _MediaItemCardState extends State<MediaItemCard> {
  Uint8List? _thumbnailData;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadThumbnail();
  }

  Future<void> _loadThumbnail() async {
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final data = await widget.repository.loadThumbnail(
        widget.mediaItem.id,
        width: 200,
        height: 200,
      );

      if (mounted) {
        setState(() {
          _thumbnailData = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
```

#### Caching Strategy

Implement two-level caching for thumbnails:

1. **Memory Cache**: Keep recently viewed thumbnails in memory (LRU cache, max 50 items)
2. **Disk Cache**: Store thumbnails on disk for faster subsequent loads

```dart
class ThumbnailCache {
  final _memoryCache = LruCache<String, Uint8List>(maxSize: 50);
  final _diskCache = DiskCache(maxSize: 100 * 1024 * 1024); // 100 MB

  Future<Uint8List?> get(String mediaId) async {
    // Check memory cache first
    final memoryData = _memoryCache.get(mediaId);
    if (memoryData != null) return memoryData;

    // Check disk cache
    final diskData = await _diskCache.get(mediaId);
    if (diskData != null) {
      _memoryCache.put(mediaId, diskData);
      return diskData;
    }

    return null;
  }

  Future<void> put(String mediaId, Uint8List data) async {
    _memoryCache.put(mediaId, data);
    await _diskCache.put(mediaId, data);
  }
}
```

### Grid View Optimization

#### Efficient Scrolling

Use `GridView.builder` with proper itemExtent for optimal performance:

```dart
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 3,
    crossAxisSpacing: 4,
    mainAxisSpacing: 4,
    childAspectRatio: 1.0,
  ),
  itemCount: mediaItems.length,
  itemBuilder: (context, index) {
    return MediaItemCard(
      mediaItem: mediaItems[index],
      onDeleteTap: () => _handleDelete(mediaItems[index]),
    );
  },
  cacheExtent: 500, // Pre-load items 500 pixels ahead
)
```

#### Image Optimization

- Use `Image.memory` with `cacheWidth` and `cacheHeight` to reduce memory usage
- Set `filterQuality: FilterQuality.low` for thumbnails (faster rendering)
- Use `RepaintBoundary` around each grid item to isolate repaints

```dart
RepaintBoundary(
  child: Image.memory(
    thumbnailData,
    width: 200,
    height: 200,
    cacheWidth: 200,
    cacheHeight: 200,
    filterQuality: FilterQuality.low,
    fit: BoxFit.cover,
  ),
)
```

### Async Operation Management

#### Debouncing and Throttling

Implement debouncing for pull-to-refresh to prevent excessive API calls:

```dart
Timer? _refreshDebounceTimer;

Future<void> _handleRefresh() async {
  _refreshDebounceTimer?.cancel();

  _refreshDebounceTimer = Timer(Duration(milliseconds: 300), () async {
    await ref.read(galleryStateProvider.notifier).refreshMediaItems();
  });
}
```

#### Cancellation Support

Support cancellation of in-flight thumbnail loading operations when items scroll out of view:

```dart
CancelableOperation<Uint8List?>? _loadOperation;

@override
void dispose() {
  _loadOperation?.cancel();
  super.dispose();
}
```

## Dependencies

### Required Packages

Add the following to `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter

  # State management (already in project)
  hooks_riverpod: ^2.6.1
  flutter_riverpod: ^2.6.1

  # Gallery access
  photo_manager: ^3.0.0

  # Permissions (if not using photo_manager's built-in permission handling)
  permission_handler: ^11.0.0

  # Device info for Android version detection
  device_info_plus: ^10.0.0

  # Path provider for disk caching
  path_provider: ^2.1.5

dev_dependencies:
  flutter_test:
    sdk: flutter

  # Testing
  mockito: ^5.4.0
  build_runner: ^2.4.0
  test: ^1.24.0
```

### Package Justification

- **photo_manager**: Industry-standard package for gallery access with Scoped Storage support
- **permission_handler**: Robust permission management (optional if using photo_manager's built-in handling)
- **device_info_plus**: Required for Android version detection to handle permission differences
- **path_provider**: Required for disk-based thumbnail caching
- **mockito**: Standard mocking library for unit tests

### Version Constraints

- **photo_manager**: Must be v3.0.0+ for proper Scoped Storage support
- **Flutter SDK**: Minimum 3.7.2 (as specified in project)
- **Dart SDK**: Minimum 3.0.0

## Implementation Sequence

### Phase 1: Foundation (Days 1-2)

1. **Setup Dependencies**
   - Add photo_manager and other required packages to pubspec.yaml
   - Configure Android permissions in AndroidManifest.xml
   - Configure iOS permissions in Info.plist

2. **Create Domain Models**
   - Implement MediaItem model
   - Implement GalleryState model
   - Implement PermissionState model
   - Implement DeletionResult model
   - Write unit tests for models

3. **Create Repository Interface**
   - Define GalleryRepository abstract class
   - Document all methods with clear contracts

### Phase 2: Service Layer (Days 3-4)

4. **Implement PermissionService**
   - Platform-specific permission handling
   - Android version detection
   - iOS permission handling
   - Write unit tests

5. **Implement GalleryService**
   - photo_manager initialization
   - Asset fetching logic
   - Thumbnail loading
   - Model conversion
   - Write unit tests

6. **Implement DeletionService**
   - System dialog integration
   - Deletion result handling
   - Error handling
   - Write unit tests

7. **Implement GalleryRepositoryImpl**
   - Coordinate between services
   - Implement caching strategy
   - Write unit tests

### Phase 3: State Management (Days 5-6)

8. **Implement Riverpod Providers**
   - Create GalleryStateProvider
   - Create PermissionStateProvider
   - Implement state notifiers
   - Write unit tests for state management

9. **Implement State Logic**
   - Load media items flow
   - Refresh flow
   - Delete flow
   - Error handling
   - Write tests for all state transitions

### Phase 4: UI Components (Days 7-9)

10. **Implement Base Widgets**
    - MediaItemCard widget
    - EmptyGalleryWidget
    - PermissionRequestWidget
    - Write widget tests

11. **Implement MediaGridView**
    - Grid layout implementation
    - Scroll performance optimization
    - Loading states
    - Write widget tests

12. **Implement GalleryScreen**
    - Overall screen layout
    - Pull-to-refresh
    - State-based rendering
    - Error display
    - Write widget tests

### Phase 5: Integration & Polish (Days 10-12)

13. **Integration Testing**
    - Write end-to-end flow tests
    - Test permission flows
    - Test deletion flows
    - Test error scenarios

14. **Performance Optimization**
    - Implement thumbnail caching
    - Optimize scroll performance
    - Profile and fix performance bottlenecks

15. **Polish & Documentation**
    - Add user feedback messages
    - Improve error messages
    - Add code documentation
    - Update README

## Security Considerations

### Privacy Protection

1. **Minimal Permissions**: Request only necessary permissions (READ_MEDIA_IMAGES, READ_MEDIA_VIDEO)
2. **No MANAGE_EXTERNAL_STORAGE**: Avoid requesting broad storage access
3. **System Dialogs**: Use platform-provided deletion dialogs for user confirmation
4. **No Direct File Access**: Access media only through photo_manager APIs
5. **Scoped Storage Compliance**: Full compliance with Android Scoped Storage requirements

### Data Handling

1. **No Cloud Upload**: All operations are local; no data leaves the device
2. **Thumbnail Caching**: Cached thumbnails stored in app-private directory
3. **Cache Cleanup**: Implement cache eviction to prevent excessive storage use
4. **No Analytics**: No tracking of user media or deletion patterns

### Permission Best Practices

1. **Clear Rationale**: Provide clear explanation before requesting permissions
2. **Graceful Degradation**: Handle permission denial without crashing
3. **Settings Access**: Provide easy access to system settings for permission management
4. **No Repeated Prompts**: Don't repeatedly ask for permanently denied permissions

## Accessibility Considerations

### Screen Reader Support

1. **Semantic Labels**: All interactive elements have clear semantic labels
2. **Delete Button**: "Delete photo" or "Delete video" labels
3. **Grid Items**: "Photo taken on [date]" or "Video recorded on [date]"
4. **Loading States**: Announce loading and completion states

### Visual Accessibility

1. **Contrast Ratios**: Ensure delete button has sufficient contrast (WCAG AA minimum)
2. **Touch Targets**: Delete buttons are at least 44x44 points (iOS) / 48x48 dp (Android)
3. **Focus Indicators**: Clear focus indicators for keyboard/switch navigation
4. **Text Scaling**: Support dynamic type/font scaling

### Implementation

```dart
Semantics(
  label: 'Delete ${mediaItem.type == MediaType.photo ? 'photo' : 'video'}',
  button: true,
  child: IconButton(
    icon: Icon(Icons.delete),
    onPressed: onDeleteTap,
    tooltip: 'Delete',
  ),
)
```

## Monitoring and Logging

### Logging Strategy

Implement structured logging for debugging and monitoring:

```dart
class GalleryLogger {
  static const _tag = 'CleanGallery';

  void logPermissionRequest(String platform, String version) {
    debugPrint('[$_tag] Requesting permission on $platform $version');
  }

  void logPermissionResult(PermissionStatus status) {
    debugPrint('[$_tag] Permission result: $status');
  }

  void logMediaLoad(int count, Duration duration) {
    debugPrint('[$_tag] Loaded $count media items in ${duration.inMilliseconds}ms');
  }

  void logDeletion(String mediaId, DeletionResultType result) {
    debugPrint('[$_tag] Deletion of $mediaId: $result');
  }

  void logError(String operation, dynamic error, StackTrace? stackTrace) {
    debugPrint('[$_tag] Error in $operation: $error');
    if (stackTrace != null) {
      debugPrint('[$_tag] Stack trace: $stackTrace');
    }
  }
}
```

### Performance Metrics

Track key performance indicators:

1. **Load Time**: Time to load and display 50 media items
2. **Thumbnail Load Time**: Average time to load a single thumbnail
3. **Scroll Performance**: Frame rate during scrolling (target: 60 FPS)
4. **Deletion Time**: Time from user confirmation to UI update
5. **Memory Usage**: Peak memory usage during normal operation

### Error Tracking

Log all errors with context for debugging:

```dart
try {
  await operation();
} catch (e, stackTrace) {
  logger.logError('operation_name', e, stackTrace);
  // Handle error gracefully
}
```

## Future Enhancements

### Potential Features (Out of Scope for Initial Release)

1. **Multi-Select Deletion**
   - Allow users to select multiple items for batch deletion
   - Requires UI changes and batch deletion API

2. **Filtering and Sorting**
   - Filter by media type (photos only, videos only)
   - Sort by size, date, or name
   - Search functionality

3. **Storage Analytics**
   - Show storage space used by media
   - Display potential space savings
   - Storage usage charts

4. **Smart Suggestions**
   - Identify duplicate photos
   - Detect blurry or low-quality images
   - Suggest items for deletion based on ML analysis

5. **Undo Functionality**
   - Temporary trash/recycle bin
   - Restore deleted items within time window
   - Requires additional storage management

6. **Cloud Backup Integration**
   - Check if items are backed up before deletion
   - Integration with Google Photos, iCloud, etc.

7. **Advanced Permissions**
   - Request MANAGE_EXTERNAL_STORAGE for power users (Android 11+)
   - Provide option for full storage access with clear warnings

### Technical Debt to Address

1. **Thumbnail Cache Persistence**: Implement proper disk cache with expiration
2. **Pagination**: Load media in pages rather than all at once
3. **Background Processing**: Move thumbnail generation to background isolate
4. **Offline Support**: Handle airplane mode and network issues gracefully

## Design Decisions and Rationale

### 1. Why Riverpod for State Management?

**Decision**: Use Riverpod instead of Provider or Bloc

**Rationale**:

- Already integrated in the project (hooks_riverpod, flutter_riverpod)
- Compile-time safety and better testability
- Simpler dependency injection
- Better performance with fine-grained reactivity

### 2. Why photo_manager Package?

**Decision**: Use photo_manager v3.0.0+ for gallery access

**Rationale**:

- Industry-standard package with 1000+ pub points
- Built-in Scoped Storage support for Android 11+
- Cross-platform (Android & iOS) with consistent API
- Active maintenance and community support
- Handles platform-specific complexities

### 3. Why System Deletion Dialogs?

**Decision**: Use platform-provided deletion dialogs instead of custom UI

**Rationale**:

- Required for Scoped Storage compliance on Android 11+
- Better user trust (familiar system UI)
- Automatic handling of permission edge cases
- Consistent with platform conventions
- Reduces implementation complexity

### 4. Why 3-Column Grid Layout?

**Decision**: Fixed 3-column grid with 200x200 pixel thumbnails

**Rationale**:

- Optimal for mobile screen sizes (most phones are 360-420dp wide)
- Balances visibility and information density
- Consistent with popular gallery apps (Google Photos, iOS Photos)
- 200x200 thumbnails provide sufficient detail without excessive memory use
- 4-pixel spacing provides visual separation without wasting space

### 5. Why Load Only 50 Recent Items?

**Decision**: Initial load limited to 50 most recent media items

**Rationale**:

- Meets 3-second load time requirement for most devices
- Reduces memory footprint
- Users typically want to delete recent photos
- Can be extended with pagination in future
- Balances performance and functionality

### 6. Why Two-Level Caching?

**Decision**: Implement both memory and disk caching for thumbnails

**Rationale**:

- Memory cache provides instant access for recently viewed items
- Disk cache reduces network/storage I/O on subsequent app launches
- LRU eviction prevents unbounded memory growth
- Significantly improves scroll performance
- Standard pattern in image-heavy applications

### 7. Why Feature-Based Architecture?

**Decision**: Organize code by feature (clean_gallery) rather than by layer

**Rationale**:

- Easier to locate related code
- Better encapsulation and modularity
- Facilitates feature removal or extraction
- Scales better as app grows
- Aligns with modern Flutter best practices

### 8. Why No MANAGE_EXTERNAL_STORAGE?

**Decision**: Do not request MANAGE_EXTERNAL_STORAGE permission

**Rationale**:

- Google Play Store restrictions (requires justification)
- Privacy concerns (too broad access)
- Not necessary for gallery management
- Scoped Storage APIs provide sufficient access
- Better user trust and app store compliance

## Risks and Mitigations

### Risk 1: Platform API Changes

**Risk**: photo_manager or platform APIs may change in future OS versions

**Impact**: High - Could break core functionality

**Mitigation**:

- Use stable, well-maintained packages (photo_manager v3.0.0+)
- Abstract platform access behind repository interface
- Implement comprehensive integration tests
- Monitor package updates and OS release notes
- Plan for regular maintenance updates

### Risk 2: Performance on Low-End Devices

**Risk**: Thumbnail loading and grid scrolling may be slow on older devices

**Impact**: Medium - Poor user experience on some devices

**Mitigation**:

- Implement aggressive caching strategy
- Use lazy loading for thumbnails
- Optimize image rendering (cacheWidth, cacheHeight, filterQuality)
- Test on low-end devices (Android API 21, older iPhones)
- Provide loading indicators for user feedback

### Risk 3: Permission Denial

**Risk**: Users may deny permissions, making the app unusable

**Impact**: High - Core functionality unavailable

**Mitigation**:

- Provide clear permission rationale
- Implement graceful permission denial handling
- Offer easy access to system settings
- Display helpful instructions for enabling permissions
- Consider alternative use cases if permissions denied

### Risk 4: Memory Issues with Large Galleries

**Risk**: Loading thumbnails for thousands of items may cause memory issues

**Impact**: Medium - App crashes or slowdowns

**Mitigation**:

- Limit initial load to 50 items
- Implement pagination for larger galleries
- Use memory-efficient image loading (cacheWidth/Height)
- Implement LRU cache with size limits
- Monitor memory usage during testing
- Consider background isolate for thumbnail processing

### Risk 5: Deletion Failures

**Risk**: System deletion dialog may fail or be cancelled frequently

**Impact**: Low - User frustration but no data loss

**Mitigation**:

- Provide clear feedback for all deletion outcomes
- Handle cancellation gracefully
- Log deletion failures for debugging
- Implement retry mechanism for transient failures
- Display helpful error messages

### Risk 6: Cross-Platform Inconsistencies

**Risk**: Behavior differences between Android and iOS

**Impact**: Medium - Inconsistent user experience

**Mitigation**:

- Abstract platform differences in service layer
- Test thoroughly on both platforms
- Document platform-specific behaviors
- Use photo_manager's cross-platform abstractions
- Implement platform-specific UI where necessary

## Conclusion

The Clean Gallery feature design provides a comprehensive, privacy-focused solution for managing device gallery content within a Flutter mobile application. The architecture emphasizes:

1. **Platform Compliance**: Full adherence to Android Scoped Storage and iOS photo library requirements
2. **Clean Architecture**: Clear separation of concerns with testable, maintainable code
3. **Performance**: Optimized thumbnail loading and smooth scrolling through caching and lazy loading
4. **User Experience**: Clear feedback, graceful error handling, and intuitive UI
5. **Privacy**: Minimal permissions, system dialogs, and no external data transmission

### Key Technical Highlights

- **Layered Architecture**: Presentation, domain, and data layers with clear boundaries
- **Riverpod State Management**: Type-safe, testable state management integrated with existing project
- **photo_manager Integration**: Industry-standard package with Scoped Storage support
- **Comprehensive Testing**: Unit, widget, and integration tests with mock-based strategies
- **Performance Optimization**: Two-level caching, lazy loading, and efficient rendering

### Success Criteria

The implementation will be considered successful when:

1. All acceptance criteria from requirements document are met
2. Test coverage exceeds 85% for service and state management layers
3. Gallery loads within 3 seconds for collections under 10,000 items
4. Scrolling maintains 60 FPS on mid-range devices
5. All platform-specific permissions are properly configured
6. Deletion operations complete within 2 seconds
7. Error handling provides clear, actionable feedback

### Next Steps

1. Review and approve this design document
2. Proceed to task breakdown and implementation planning
3. Set up development environment with required dependencies
4. Begin Phase 1 implementation (Foundation)
