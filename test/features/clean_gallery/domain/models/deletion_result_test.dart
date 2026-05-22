import 'package:flutter_test/flutter_test.dart';
import 'package:clean_gallery/features/clean_gallery/domain/models/deletion_result.dart';

void main() {
  group('DeletionResultType', () {
    test('enum has correct values', () {
      expect(DeletionResultType.values.length, 3);
      expect(DeletionResultType.values, contains(DeletionResultType.success));
      expect(DeletionResultType.values, contains(DeletionResultType.cancelled));
      expect(DeletionResultType.values, contains(DeletionResultType.error));
    });
  });

  group('DeletionResult', () {
    const testMediaId = 'test-media-123';
    const testErrorMessage = 'Failed to delete media item';

    group('factory constructors', () {
      test('success factory creates correct result', () {
        final result = DeletionResult.success(testMediaId);

        expect(result.type, DeletionResultType.success);
        expect(result.mediaId, testMediaId);
        expect(result.errorMessage, isNull);
      });

      test('cancelled factory creates correct result', () {
        final result = DeletionResult.cancelled(testMediaId);

        expect(result.type, DeletionResultType.cancelled);
        expect(result.mediaId, testMediaId);
        expect(result.errorMessage, isNull);
      });

      test('error factory creates correct result', () {
        final result = DeletionResult.error(testMediaId, testErrorMessage);

        expect(result.type, DeletionResultType.error);
        expect(result.mediaId, testMediaId);
        expect(result.errorMessage, testErrorMessage);
      });
    });

    group('helper getters', () {
      test('isSuccess returns true for success type', () {
        final result = DeletionResult.success(testMediaId);
        expect(result.isSuccess, isTrue);
        expect(result.isCancelled, isFalse);
        expect(result.isError, isFalse);
      });

      test('isCancelled returns true for cancelled type', () {
        final result = DeletionResult.cancelled(testMediaId);
        expect(result.isSuccess, isFalse);
        expect(result.isCancelled, isTrue);
        expect(result.isError, isFalse);
      });

      test('isError returns true for error type', () {
        final result = DeletionResult.error(testMediaId, testErrorMessage);
        expect(result.isSuccess, isFalse);
        expect(result.isCancelled, isFalse);
        expect(result.isError, isTrue);
      });
    });

    group('equality and hashCode', () {
      test('two success results with same mediaId are equal', () {
        final result1 = DeletionResult.success(testMediaId);
        final result2 = DeletionResult.success(testMediaId);

        expect(result1, equals(result2));
        expect(result1.hashCode, equals(result2.hashCode));
      });

      test('two cancelled results with same mediaId are equal', () {
        final result1 = DeletionResult.cancelled(testMediaId);
        final result2 = DeletionResult.cancelled(testMediaId);

        expect(result1, equals(result2));
        expect(result1.hashCode, equals(result2.hashCode));
      });

      test(
        'two error results with same mediaId and errorMessage are equal',
        () {
          final result1 = DeletionResult.error(testMediaId, testErrorMessage);
          final result2 = DeletionResult.error(testMediaId, testErrorMessage);

          expect(result1, equals(result2));
          expect(result1.hashCode, equals(result2.hashCode));
        },
      );

      test('results with different types are not equal', () {
        final result1 = DeletionResult.success(testMediaId);
        final result2 = DeletionResult.cancelled(testMediaId);

        expect(result1, isNot(equals(result2)));
      });

      test('results with different mediaIds are not equal', () {
        final result1 = DeletionResult.success('media-1');
        final result2 = DeletionResult.success('media-2');

        expect(result1, isNot(equals(result2)));
      });

      test('error results with different error messages are not equal', () {
        final result1 = DeletionResult.error(testMediaId, 'Error 1');
        final result2 = DeletionResult.error(testMediaId, 'Error 2');

        expect(result1, isNot(equals(result2)));
      });
    });

    group('toString', () {
      test('success result has correct string representation', () {
        final result = DeletionResult.success(testMediaId);
        expect(
          result.toString(),
          'DeletionResult(type: DeletionResultType.success, mediaId: $testMediaId, errorMessage: null)',
        );
      });

      test('cancelled result has correct string representation', () {
        final result = DeletionResult.cancelled(testMediaId);
        expect(
          result.toString(),
          'DeletionResult(type: DeletionResultType.cancelled, mediaId: $testMediaId, errorMessage: null)',
        );
      });

      test('error result has correct string representation', () {
        final result = DeletionResult.error(testMediaId, testErrorMessage);
        expect(
          result.toString(),
          'DeletionResult(type: DeletionResultType.error, mediaId: $testMediaId, errorMessage: $testErrorMessage)',
        );
      });
    });

    group('edge cases', () {
      test('handles empty mediaId', () {
        final result = DeletionResult.success('');
        expect(result.mediaId, isEmpty);
        expect(result.isSuccess, isTrue);
      });

      test('handles empty error message', () {
        final result = DeletionResult.error(testMediaId, '');
        expect(result.errorMessage, isEmpty);
        expect(result.isError, isTrue);
      });

      test('direct constructor allows null errorMessage', () {
        final result = DeletionResult(
          type: DeletionResultType.success,
          mediaId: testMediaId,
          errorMessage: null,
        );
        expect(result.errorMessage, isNull);
      });

      test('direct constructor allows errorMessage for success type', () {
        // This tests that the constructor doesn't enforce business rules
        final result = DeletionResult(
          type: DeletionResultType.success,
          mediaId: testMediaId,
          errorMessage: 'This should not happen',
        );
        expect(result.errorMessage, isNotNull);
        expect(result.isSuccess, isTrue);
      });
    });
  });
}
