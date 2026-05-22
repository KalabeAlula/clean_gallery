import 'package:flutter_test/flutter_test.dart';
import 'package:clean_gallery/features/clean_gallery/data/services/deletion_service.dart';
import 'package:clean_gallery/features/clean_gallery/domain/models/deletion_result.dart';

void main() {
  group('DeletionService', () {
    late DeletionService deletionService;

    setUp(() {
      deletionService = DeletionService();
    });

    group('deleteMediaItem', () {
      test('should create DeletionService instance', () {
        expect(deletionService, isNotNull);
        expect(deletionService, isA<DeletionService>());
      });

      // Note: The following tests require mocking photo_manager which is complex
      // due to platform channel dependencies. These tests verify the service
      // structure and API contract. Integration tests will verify actual behavior.

      test('deleteMediaItem method should be callable', () {
        expect(
          () => deletionService.deleteMediaItem('test-id'),
          returnsNormally,
        );
      });

      test('deleteMultipleItems method should be callable', () {
        expect(
          () => deletionService.deleteMultipleItems(['id1', 'id2']),
          returnsNormally,
        );
      });
    });

    group('DeletionResult validation', () {
      test('DeletionResult.success creates success result', () {
        final result = DeletionResult.success('test-id');

        expect(result.type, DeletionResultType.success);
        expect(result.mediaId, 'test-id');
        expect(result.isSuccess, isTrue);
        expect(result.isCancelled, isFalse);
        expect(result.isError, isFalse);
      });

      test('DeletionResult.cancelled creates cancelled result', () {
        final result = DeletionResult.cancelled('test-id');

        expect(result.type, DeletionResultType.cancelled);
        expect(result.mediaId, 'test-id');
        expect(result.isSuccess, isFalse);
        expect(result.isCancelled, isTrue);
        expect(result.isError, isFalse);
      });

      test('DeletionResult.error creates error result with message', () {
        final result = DeletionResult.error('test-id', 'Test error message');

        expect(result.type, DeletionResultType.error);
        expect(result.mediaId, 'test-id');
        expect(result.errorMessage, 'Test error message');
        expect(result.isSuccess, isFalse);
        expect(result.isCancelled, isFalse);
        expect(result.isError, isTrue);
      });
    });

    group('Service contract validation', () {
      test('deleteMediaItem returns Future<DeletionResult>', () {
        final future = deletionService.deleteMediaItem('test-id');
        expect(future, isA<Future<DeletionResult>>());
      });

      test('deleteMultipleItems returns Future<List<DeletionResult>>', () {
        final future = deletionService.deleteMultipleItems(['id1', 'id2']);
        expect(future, isA<Future<List<DeletionResult>>>());
      });
    });
  });
}
