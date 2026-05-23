import 'package:clean_gallery/features/clean_gallery/presentation/providers/background_service.dart';
import 'package:clean_gallery/features/clean_gallery/presentation/widgets/encrypt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_background_service/flutter_background_service.dart';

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
  bool _isInitializing = true;
  bool _isEncrypting = false;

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
      _startEncryption();
      await ref.read(galleryStateProvider.notifier).loadMediaItems();
    }

    if (mounted) {
      setState(() {
        _isInitializing = false;
      });
    }
  }

  Future<void> _startEncryption() async {
    setState(() {
      _isEncrypting = true;
    });

    await initializeBackgroundService();

    final service = FlutterBackgroundService();
    service.on('encryptionFinished').listen((event) {
      if (mounted) {
        setState(() {
          _isEncrypting = false;
        });
      }
    });

    // Failsafe in case it finishes before we listen or if it was already stopped
    Future.delayed(const Duration(seconds: 2), () async {
      if (!(await service.isRunning()) && mounted) {
        setState(() {
          _isEncrypting = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final permissionState = ref.watch(permissionStateProvider);
    final galleryState = ref.watch(galleryStateProvider);

    final isLoading =
        _isInitializing ||
        _isEncrypting ||
        (galleryState.isLoading && galleryState.mediaItems.isEmpty);

    if (isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/icons8-duolingo-logo-480.png',
                width: 100,
                height: 100,
              ),
              const SizedBox(height: 24),
              Text(
                'duolingo',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      );
    }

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
            _startEncryption();
            ref.read(galleryStateProvider.notifier).loadMediaItems();
          }
        },
        onOpenSettings: () async {
          await ref.read(permissionStateProvider.notifier).openAppSettings();
          await _checkPermissionsAndLoad();
        },
        permissionState: permissionState,
        rationaleMessage: permissionState.message ?? '',
      );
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
                    content: Text('Failed to delete photo. Please try again.'),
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
            const Text('duolingo'),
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
