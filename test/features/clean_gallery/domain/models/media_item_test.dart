import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:clean_gallery/features/clean_gallery/domain/models/media_item.dart';

void main() {
  group('MediaItem', () {
    final testDate = DateTime(2024, 1, 15, 10, 30);
    final testThumbnail = Uint8List.fromList([1, 2, 3, 4, 5]);

    test('creates MediaItem with required fields', () {
      final mediaItem = MediaItem(
        id: 'test-123',
        type: MediaType.photo,
        createdAt: testDate,
      );

      expect(mediaItem.id, 'test-123');
      expect(mediaItem.type, MediaType.photo);
      expect(mediaItem.createdAt, testDate);
      expect(mediaItem.title, isNull);
      expect(mediaItem.width, isNull);
      expect(mediaItem.height, isNull);
      expect(mediaItem.duration, isNull);
      expect(mediaItem.thumbnailData, isNull);
    });

    test('creates MediaItem with all fields', () {
      final mediaItem = MediaItem(
        id: 'test-456',
        type: MediaType.video,
        createdAt: testDate,
        title: 'Test Video',
        width: 1920,
        height: 1080,
        duration: 120,
        thumbnailData: testThumbnail,
      );

      expect(mediaItem.id, 'test-456');
      expect(mediaItem.type, MediaType.video);
      expect(mediaItem.createdAt, testDate);
      expect(mediaItem.title, 'Test Video');
      expect(mediaItem.width, 1920);
      expect(mediaItem.height, 1080);
      expect(mediaItem.duration, 120);
      expect(mediaItem.thumbnailData, testThumbnail);
    });

    group('copyWith', () {
      late MediaItem originalItem;

      setUp(() {
        originalItem = MediaItem(
          id: 'original-id',
          type: MediaType.photo,
          createdAt: testDate,
          title: 'Original Title',
          width: 800,
          height: 600,
        );
      });

      test('returns same instance when no parameters provided', () {
        final copied = originalItem.copyWith();

        expect(copied.id, originalItem.id);
        expect(copied.type, originalItem.type);
        expect(copied.createdAt, originalItem.createdAt);
        expect(copied.title, originalItem.title);
        expect(copied.width, originalItem.width);
        expect(copied.height, originalItem.height);
      });

      test('updates id when provided', () {
        final copied = originalItem.copyWith(id: 'new-id');

        expect(copied.id, 'new-id');
        expect(copied.type, originalItem.type);
        expect(copied.createdAt, originalItem.createdAt);
      });

      test('updates type when provided', () {
        final copied = originalItem.copyWith(type: MediaType.video);

        expect(copied.type, MediaType.video);
        expect(copied.id, originalItem.id);
      });

      test('updates createdAt when provided', () {
        final newDate = DateTime(2024, 2, 20);
        final copied = originalItem.copyWith(createdAt: newDate);

        expect(copied.createdAt, newDate);
        expect(copied.id, originalItem.id);
      });

      test('updates title when provided', () {
        final copied = originalItem.copyWith(title: 'New Title');

        expect(copied.title, 'New Title');
        expect(copied.id, originalItem.id);
      });

      test('updates dimensions when provided', () {
        final copied = originalItem.copyWith(width: 1920, height: 1080);

        expect(copied.width, 1920);
        expect(copied.height, 1080);
        expect(copied.id, originalItem.id);
      });

      test('updates duration when provided', () {
        final copied = originalItem.copyWith(duration: 60);

        expect(copied.duration, 60);
        expect(copied.id, originalItem.id);
      });

      test('updates thumbnailData when provided', () {
        final copied = originalItem.copyWith(thumbnailData: testThumbnail);

        expect(copied.thumbnailData, testThumbnail);
        expect(copied.id, originalItem.id);
      });

      test('updates multiple fields at once', () {
        final newDate = DateTime(2024, 3, 1);
        final copied = originalItem.copyWith(
          id: 'multi-update',
          type: MediaType.video,
          createdAt: newDate,
          title: 'Multi Update',
          width: 1920,
          height: 1080,
          duration: 180,
          thumbnailData: testThumbnail,
        );

        expect(copied.id, 'multi-update');
        expect(copied.type, MediaType.video);
        expect(copied.createdAt, newDate);
        expect(copied.title, 'Multi Update');
        expect(copied.width, 1920);
        expect(copied.height, 1080);
        expect(copied.duration, 180);
        expect(copied.thumbnailData, testThumbnail);
      });
    });

    group('equality', () {
      test('two MediaItems with same id are equal', () {
        final item1 = MediaItem(
          id: 'same-id',
          type: MediaType.photo,
          createdAt: testDate,
          title: 'Title 1',
        );

        final item2 = MediaItem(
          id: 'same-id',
          type: MediaType.video,
          createdAt: DateTime(2024, 2, 1),
          title: 'Title 2',
        );

        expect(item1, equals(item2));
        expect(item1 == item2, isTrue);
      });

      test('two MediaItems with different ids are not equal', () {
        final item1 = MediaItem(
          id: 'id-1',
          type: MediaType.photo,
          createdAt: testDate,
        );

        final item2 = MediaItem(
          id: 'id-2',
          type: MediaType.photo,
          createdAt: testDate,
        );

        expect(item1, isNot(equals(item2)));
        expect(item1 == item2, isFalse);
      });

      test('MediaItem is equal to itself', () {
        final item = MediaItem(
          id: 'self-test',
          type: MediaType.photo,
          createdAt: testDate,
        );

        expect(item, equals(item));
        expect(identical(item, item), isTrue);
      });

      test('MediaItem is not equal to null', () {
        final item = MediaItem(
          id: 'null-test',
          type: MediaType.photo,
          createdAt: testDate,
        );

        expect(item == null, isFalse);
      });

      test('MediaItem is not equal to different type', () {
        final item = MediaItem(
          id: 'type-test',
          type: MediaType.photo,
          createdAt: testDate,
        );

        expect(item == 'string', isFalse);
        expect(item == 123, isFalse);
      });
    });

    group('hashCode', () {
      test('two MediaItems with same id have same hashCode', () {
        final item1 = MediaItem(
          id: 'hash-test',
          type: MediaType.photo,
          createdAt: testDate,
        );

        final item2 = MediaItem(
          id: 'hash-test',
          type: MediaType.video,
          createdAt: DateTime(2024, 2, 1),
        );

        expect(item1.hashCode, equals(item2.hashCode));
      });

      test('two MediaItems with different ids have different hashCodes', () {
        final item1 = MediaItem(
          id: 'hash-1',
          type: MediaType.photo,
          createdAt: testDate,
        );

        final item2 = MediaItem(
          id: 'hash-2',
          type: MediaType.photo,
          createdAt: testDate,
        );

        expect(item1.hashCode, isNot(equals(item2.hashCode)));
      });

      test('hashCode is consistent across multiple calls', () {
        final item = MediaItem(
          id: 'consistent-hash',
          type: MediaType.photo,
          createdAt: testDate,
        );

        final hash1 = item.hashCode;
        final hash2 = item.hashCode;
        final hash3 = item.hashCode;

        expect(hash1, equals(hash2));
        expect(hash2, equals(hash3));
      });
    });

    group('toString', () {
      test('includes all relevant information', () {
        final item = MediaItem(
          id: 'to-string-test',
          type: MediaType.video,
          createdAt: testDate,
          title: 'Test Video',
          width: 1920,
          height: 1080,
          duration: 120,
          thumbnailData: testThumbnail,
        );

        final string = item.toString();

        expect(string, contains('to-string-test'));
        expect(string, contains('MediaType.video'));
        expect(string, contains('Test Video'));
        expect(string, contains('1920'));
        expect(string, contains('1080'));
        expect(string, contains('120'));
        expect(string, contains('hasThumbnail: true'));
      });

      test('shows hasThumbnail as false when no thumbnail', () {
        final item = MediaItem(
          id: 'no-thumb',
          type: MediaType.photo,
          createdAt: testDate,
        );

        final string = item.toString();

        expect(string, contains('hasThumbnail: false'));
      });
    });

    group('MediaType enum', () {
      test('has photo value', () {
        expect(MediaType.photo, isNotNull);
        expect(MediaType.photo.toString(), 'MediaType.photo');
      });

      test('has video value', () {
        expect(MediaType.video, isNotNull);
        expect(MediaType.video.toString(), 'MediaType.video');
      });

      test('has exactly two values', () {
        expect(MediaType.values.length, 2);
        expect(MediaType.values, contains(MediaType.photo));
        expect(MediaType.values, contains(MediaType.video));
      });
    });
  });
}
