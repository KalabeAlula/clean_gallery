import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/permission_state.dart';
import '../providers/gallery_state_provider.dart';
import '../providers/permission_state_provider.dart';
import '../widgets/empty_gallery_widget.dart';
import '../widgets/media_grid_view.dart';
import '../widgets/permission_request_widget.dart';

class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});

  @override
  ConsumerState<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends ConsumerState<GalleryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkPermissionsAndLoad();
    });
  }

  Future<void> _checkPermissionsAndLoad() async {
    final permissionNotifier = ref.read(permissionStateProvider.notifier);
    await permissionNotifier.checkPermissionStatus();

    final permissionState = ref.read(permissionStateProvider);
    if (permissionState.isGranted ||
        permissionState.status == PermissionStatus.limited) {
      ref.read(galleryStateProvider.notifier).loadMediaItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissionState = ref.watch(permissionStateProvider);
    final galleryState = ref.watch(galleryStateProvider);

    // Handle error messages using ScaffoldMessenger.showSnackBar
    ref.listen(galleryStateProvider.select((state) => state.errorMessage), (
      previous,
      next,
    ) {
      if (next != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next),
            action: SnackBarAction(
              label: 'Dismiss',
              onPressed: () {
                ref.read(galleryStateProvider.notifier).clearError();
              },
            ),
          ),
        );
      }
    });

    Widget body;

    if (!permissionState.isGranted &&
        permissionState.status != PermissionStatus.limited) {
      body = PermissionRequestWidget(
        onRequestPermission: () async {
          await ref.read(permissionStateProvider.notifier).requestPermission();
          final updatedState = ref.read(permissionStateProvider);
          if (updatedState.isGranted ||
              updatedState.status == PermissionStatus.limited) {
            ref.read(galleryStateProvider.notifier).loadMediaItems();
          }
        },
        onOpenSettings: () async {
          await ref.read(permissionStateProvider.notifier).openAppSettings();
          // Note: When the user returns to the app from settings, they can check permissions again.
          // AppLifecycleState listeners could be used here to automate this.
          await _checkPermissionsAndLoad();
        },
        permissionState: permissionState,
        rationaleMessage: permissionState.message ?? '',
      );
    } else if (galleryState.isLoading && galleryState.mediaItems.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (galleryState.mediaItems.isEmpty) {
      body = const EmptyGalleryWidget();
    } else {
      body = RefreshIndicator(
        onRefresh: () =>
            ref.read(galleryStateProvider.notifier).refreshMediaItems(),
        child: MediaGridView(
          mediaItems: galleryState.mediaItems,
          isLoading: galleryState.isLoading,
          onDeleteTap: (item) async {
            final success = await ref
                .read(galleryStateProvider.notifier)
                .deleteMediaItem(item);
            if (!context.mounted) return;
            if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Photo deleted successfully')),
                );
              } else {
                final stateError = ref.read(galleryStateProvider).errorMessage;
                if (stateError != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Failed to delete photo. Please try again.',
                      ),
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Deletion cancelled')),
                  );
                }
              }
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Clean Gallery'),
            if (galleryState.mediaItems.isNotEmpty)
              Text(
                '${galleryState.totalCount} items',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
      ),
      body: body,
    );
  }
}
