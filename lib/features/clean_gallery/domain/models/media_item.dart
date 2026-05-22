import 'dart:typed_data';

/// Enum representing the type of media item
enum MediaType {
  /// Photo/image media type
  photo,

  /// Video media type
  video,
}

/// Represents a photo or video item from the device gallery
///
/// **Validates: Requirements 2.2, 3.1**
class MediaItem {
  /// Unique identifier for the media item
  final String id;

  /// Type of media (photo or video)
  final MediaType type;

  /// Creation date and time of the media item
  final DateTime createdAt;

  /// Optional title/name of the media item
  final String? title;

  /// Width of the media in pixels
  final int? width;

  /// Height of the media in pixels
  final int? height;

  /// Duration in seconds (for videos only)
  final int? duration;

  /// Cached thumbnail data as bytes
  final Uint8List? thumbnailData;

  const MediaItem({
    required this.id,
    required this.type,
    required this.createdAt,
    this.title,
    this.width,
    this.height,
    this.duration,
    this.thumbnailData,
  });

  /// Creates a copy of this MediaItem with the given fields replaced with new values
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
      other is MediaItem && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'MediaItem(id: $id, type: $type, createdAt: $createdAt, title: $title, '
        'width: $width, height: $height, duration: $duration, '
        'hasThumbnail: ${thumbnailData != null})';
  }
}
