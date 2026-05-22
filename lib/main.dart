import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/clean_gallery/presentation/screens/gallery_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: CleanGalleryApp(),
    ),
  );
}

class CleanGalleryApp extends StatelessWidget {
  const CleanGalleryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clean Gallery',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const GalleryScreen(),
    );
  }
}
