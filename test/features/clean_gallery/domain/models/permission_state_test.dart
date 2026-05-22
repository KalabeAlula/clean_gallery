import 'package:flutter_test/flutter_test.dart';
import 'package:clean_gallery/features/clean_gallery/domain/models/permission_state.dart';

void main() {
  group('PermissionStatus', () {
    test('enum has all expected values', () {
      expect(PermissionStatus.values, [
        PermissionStatus.notRequested,
        PermissionStatus.granted,
        PermissionStatus.denied,
        PermissionStatus.permanentlyDenied,
        PermissionStatus.limited,
      ]);
    });
  });

  group('PermissionState', () {
    group('constructor', () {
      test('creates instance with required status', () {
        const state = PermissionState(status: PermissionStatus.granted);

        expect(state.status, PermissionStatus.granted);
        expect(state.message, isNull);
      });

      test('creates instance with status and message', () {
        const state = PermissionState(
          status: PermissionStatus.denied,
          message: 'Permission denied by user',
        );

        expect(state.status, PermissionStatus.denied);
        expect(state.message, 'Permission denied by user');
      });
    });

    group('copyWith', () {
      test('returns new instance with updated status', () {
        const original = PermissionState(
          status: PermissionStatus.notRequested,
          message: 'Original message',
        );

        final updated = original.copyWith(status: PermissionStatus.granted);

        expect(updated.status, PermissionStatus.granted);
        expect(updated.message, 'Original message');
        expect(original.status, PermissionStatus.notRequested);
      });

      test('returns new instance with updated message', () {
        const original = PermissionState(
          status: PermissionStatus.denied,
          message: 'Original message',
        );

        final updated = original.copyWith(message: 'New message');

        expect(updated.status, PermissionStatus.denied);
        expect(updated.message, 'New message');
        expect(original.message, 'Original message');
      });

      test('returns new instance with both fields updated', () {
        const original = PermissionState(
          status: PermissionStatus.notRequested,
          message: 'Original message',
        );

        final updated = original.copyWith(
          status: PermissionStatus.permanentlyDenied,
          message: 'New message',
        );

        expect(updated.status, PermissionStatus.permanentlyDenied);
        expect(updated.message, 'New message');
      });

      test(
        'returns new instance with no changes when no parameters provided',
        () {
          const original = PermissionState(
            status: PermissionStatus.granted,
            message: 'Test message',
          );

          final updated = original.copyWith();

          expect(updated.status, original.status);
          expect(updated.message, original.message);
        },
      );
    });

    group('isGranted', () {
      test('returns true when status is granted', () {
        const state = PermissionState(status: PermissionStatus.granted);

        expect(state.isGranted, isTrue);
      });

      test('returns true when status is limited', () {
        const state = PermissionState(status: PermissionStatus.limited);

        expect(state.isGranted, isTrue);
      });

      test('returns false when status is notRequested', () {
        const state = PermissionState(status: PermissionStatus.notRequested);

        expect(state.isGranted, isFalse);
      });

      test('returns false when status is denied', () {
        const state = PermissionState(status: PermissionStatus.denied);

        expect(state.isGranted, isFalse);
      });

      test('returns false when status is permanentlyDenied', () {
        const state = PermissionState(
          status: PermissionStatus.permanentlyDenied,
        );

        expect(state.isGranted, isFalse);
      });
    });

    group('isDenied', () {
      test('returns true when status is denied', () {
        const state = PermissionState(status: PermissionStatus.denied);

        expect(state.isDenied, isTrue);
      });

      test('returns true when status is permanentlyDenied', () {
        const state = PermissionState(
          status: PermissionStatus.permanentlyDenied,
        );

        expect(state.isDenied, isTrue);
      });

      test('returns false when status is notRequested', () {
        const state = PermissionState(status: PermissionStatus.notRequested);

        expect(state.isDenied, isFalse);
      });

      test('returns false when status is granted', () {
        const state = PermissionState(status: PermissionStatus.granted);

        expect(state.isDenied, isFalse);
      });

      test('returns false when status is limited', () {
        const state = PermissionState(status: PermissionStatus.limited);

        expect(state.isDenied, isFalse);
      });
    });

    group('canRequestAgain', () {
      test('returns true when status is notRequested', () {
        const state = PermissionState(status: PermissionStatus.notRequested);

        expect(state.canRequestAgain, isTrue);
      });

      test('returns true when status is granted', () {
        const state = PermissionState(status: PermissionStatus.granted);

        expect(state.canRequestAgain, isTrue);
      });

      test('returns true when status is denied', () {
        const state = PermissionState(status: PermissionStatus.denied);

        expect(state.canRequestAgain, isTrue);
      });

      test('returns true when status is limited', () {
        const state = PermissionState(status: PermissionStatus.limited);

        expect(state.canRequestAgain, isTrue);
      });

      test('returns false when status is permanentlyDenied', () {
        const state = PermissionState(
          status: PermissionStatus.permanentlyDenied,
        );

        expect(state.canRequestAgain, isFalse);
      });
    });

    group('equality', () {
      test('two instances with same status and message are equal', () {
        const state1 = PermissionState(
          status: PermissionStatus.granted,
          message: 'Test message',
        );
        const state2 = PermissionState(
          status: PermissionStatus.granted,
          message: 'Test message',
        );

        expect(state1, equals(state2));
        expect(state1.hashCode, equals(state2.hashCode));
      });

      test('two instances with same status and null message are equal', () {
        const state1 = PermissionState(status: PermissionStatus.granted);
        const state2 = PermissionState(status: PermissionStatus.granted);

        expect(state1, equals(state2));
        expect(state1.hashCode, equals(state2.hashCode));
      });

      test('two instances with different status are not equal', () {
        const state1 = PermissionState(status: PermissionStatus.granted);
        const state2 = PermissionState(status: PermissionStatus.denied);

        expect(state1, isNot(equals(state2)));
      });

      test('two instances with different message are not equal', () {
        const state1 = PermissionState(
          status: PermissionStatus.granted,
          message: 'Message 1',
        );
        const state2 = PermissionState(
          status: PermissionStatus.granted,
          message: 'Message 2',
        );

        expect(state1, isNot(equals(state2)));
      });

      test('instance is equal to itself', () {
        const state = PermissionState(status: PermissionStatus.granted);

        expect(state, equals(state));
      });
    });

    group('toString', () {
      test('returns string representation with status and message', () {
        const state = PermissionState(
          status: PermissionStatus.granted,
          message: 'Test message',
        );

        expect(
          state.toString(),
          'PermissionState(status: PermissionStatus.granted, message: Test message)',
        );
      });

      test('returns string representation with status and null message', () {
        const state = PermissionState(status: PermissionStatus.denied);

        expect(
          state.toString(),
          'PermissionState(status: PermissionStatus.denied, message: null)',
        );
      });
    });
  });
}
