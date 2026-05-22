/// Enum representing the various states of a permission request.
///
/// This enum covers all possible permission states across Android and iOS platforms.
enum PermissionStatus {
  /// Permission has not been requested yet.
  notRequested,

  /// Permission has been granted by the user.
  granted,

  /// Permission has been denied by the user, but can be requested again.
  denied,

  /// Permission has been permanently denied by the user.
  /// The user must manually enable it in system settings.
  permanentlyDenied,

  /// Permission has been granted with limitations (iOS only).
  /// For example, limited photo library access on iOS 14+.
  limited,
}

/// Represents the current state of a permission request.
///
/// This class encapsulates the permission status and an optional message
/// that can be used to provide additional context or error information.
class PermissionState {
  /// The current status of the permission.
  final PermissionStatus status;

  /// An optional message providing additional context about the permission state.
  /// This can be used for error messages or user guidance.
  final String? message;

  /// Creates a [PermissionState] with the given [status] and optional [message].
  const PermissionState({required this.status, this.message});

  /// Creates a copy of this [PermissionState] with the given fields replaced
  /// with new values.
  ///
  /// If a field is not provided, the current value is retained.
  PermissionState copyWith({PermissionStatus? status, String? message}) {
    return PermissionState(
      status: status ?? this.status,
      message: message ?? this.message,
    );
  }

  /// Returns `true` if the permission is granted or limited.
  ///
  /// Limited permission (iOS only) is considered granted for most use cases.
  bool get isGranted =>
      status == PermissionStatus.granted || status == PermissionStatus.limited;

  /// Returns `true` if the permission is denied or permanently denied.
  bool get isDenied =>
      status == PermissionStatus.denied ||
      status == PermissionStatus.permanentlyDenied;

  /// Returns `true` if the permission can be requested again.
  ///
  /// Returns `false` if the permission is permanently denied, as the user
  /// must manually enable it in system settings.
  bool get canRequestAgain => status != PermissionStatus.permanentlyDenied;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PermissionState &&
          runtimeType == other.runtimeType &&
          status == other.status &&
          message == other.message;

  @override
  int get hashCode => Object.hash(status, message);

  @override
  String toString() {
    return 'PermissionState(status: $status, message: $message)';
  }
}
