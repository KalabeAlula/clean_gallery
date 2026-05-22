import 'package:flutter/material.dart';

/// Widget displayed when the gallery has no photos or videos.
///
/// Shows a centered message with an icon to indicate the empty state.
/// Uses muted colors to clearly communicate that no content is available.
///
/// **Validates: Requirements 8.2**
class EmptyGalleryWidget extends StatelessWidget {
  const EmptyGalleryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.photo_library_outlined,
            size: 80,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 24),
          Text(
            'No photos or videos found',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
