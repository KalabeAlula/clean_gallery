import 'package:flutter/material.dart';
import '../../domain/models/permission_state.dart';

/// A widget that displays permission request UI for gallery access.
///
/// This widget shows:
/// - An icon representing the gallery/photo library
/// - A permission rationale message explaining why access is needed
/// - Action buttons based on the current permission state:
///   - "Request Permission" button for denied state
///   - "Open Settings" button for permanentlyDenied state
///
/// The widget uses Material Design 3 components and centers content vertically.
///
/// **Validates: Requirements 1.5, 8.1**
///
/// Example usage:
/// ```dart
/// PermissionRequestWidget(
///   permissionState: PermissionState(status: PermissionStatus.denied),
///   rationaleMessage: 'We need access to your photos...',
///   onRequestPermission: () async {
///     // Request permission logic
///   },
///   onOpenSettings: () async {
///     // Open settings logic
///   },
/// )
/// ```
class PermissionRequestWidget extends StatelessWidget {
  /// The current permission state determining which UI to display.
  final PermissionState permissionState;

  /// The rationale message explaining why permission is needed.
  /// This should be obtained from PermissionService.getPermissionRationale().
  final String rationaleMessage;

  /// Callback invoked when the user taps "Request Permission" button.
  /// This should trigger the permission request flow.
  final VoidCallback onRequestPermission;

  /// Callback invoked when the user taps "Open Settings" button.
  /// This should open the app's settings page in system settings.
  final VoidCallback onOpenSettings;

  /// Creates a [PermissionRequestWidget].
  ///
  /// All parameters are required to ensure proper functionality.
  const PermissionRequestWidget({
    super.key,
    required this.permissionState,
    required this.rationaleMessage,
    required this.onRequestPermission,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Gallery icon
            Icon(Icons.photo_library, size: 80, color: colorScheme.primary),
            const SizedBox(height: 24),

            // Title
            Text(
              'Gallery Access Required',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Rationale message
            Text(
              rationaleMessage,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),

            // Action button based on permission state
            _buildActionButton(context),
          ],
        ),
      ),
    );
  }

  /// Builds the appropriate action button based on the current permission state.
  ///
  /// - For [PermissionStatus.denied]: Shows "Request Permission" button
  /// - For [PermissionStatus.permanentlyDenied]: Shows "Open Settings" button
  /// - For other states: Shows "Request Permission" button as fallback
  Widget _buildActionButton(BuildContext context) {
    final theme = Theme.of(context);

    if (permissionState.status == PermissionStatus.permanentlyDenied) {
      // Show "Open Settings" button for permanently denied state
      return Column(
        children: [
          // Additional message for permanently denied state
          Text(
            'Permission was permanently denied. Please enable it in Settings.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onOpenSettings,
            icon: const Icon(Icons.settings),
            label: const Text('Open Settings'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ],
      );
    } else {
      // Show "Request Permission" button for denied or not requested state
      return ElevatedButton.icon(
        onPressed: onRequestPermission,
        icon: const Icon(Icons.check_circle),
        label: const Text('Request Permission'),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
        ),
      );
    }
  }
}
