/// Enum representing the type of deletion result
enum DeletionResultType {
  /// Deletion completed successfully
  success,

  /// Deletion was cancelled by the user
  cancelled,

  /// Deletion failed with an error
  error,
}

/// Model representing the result of a media item deletion operation
///
/// This model encapsulates the outcome of attempting to delete a media item,
/// including success, cancellation, or error states with optional error details.
class DeletionResult {
  /// The type of deletion result
  final DeletionResultType type;

  /// Optional error message when type is error
  final String? errorMessage;

  /// The ID of the media item that was attempted to be deleted
  final String mediaId;

  /// Creates a DeletionResult with the specified parameters
  DeletionResult({
    required this.type,
    required this.mediaId,
    this.errorMessage,
  });

  /// Factory constructor for successful deletion
  ///
  /// Creates a DeletionResult indicating the media item was successfully deleted
  factory DeletionResult.success(String mediaId) {
    return DeletionResult(type: DeletionResultType.success, mediaId: mediaId);
  }

  /// Factory constructor for cancelled deletion
  ///
  /// Creates a DeletionResult indicating the user cancelled the deletion
  factory DeletionResult.cancelled(String mediaId) {
    return DeletionResult(type: DeletionResultType.cancelled, mediaId: mediaId);
  }

  /// Factory constructor for failed deletion
  ///
  /// Creates a DeletionResult indicating the deletion failed with an error
  factory DeletionResult.error(String mediaId, String errorMessage) {
    return DeletionResult(
      type: DeletionResultType.error,
      mediaId: mediaId,
      errorMessage: errorMessage,
    );
  }

  /// Returns true if the deletion was successful
  bool get isSuccess => type == DeletionResultType.success;

  /// Returns true if the deletion was cancelled
  bool get isCancelled => type == DeletionResultType.cancelled;

  /// Returns true if the deletion resulted in an error
  bool get isError => type == DeletionResultType.error;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeletionResult &&
          runtimeType == other.runtimeType &&
          type == other.type &&
          errorMessage == other.errorMessage &&
          mediaId == other.mediaId;

  @override
  int get hashCode => Object.hash(type, errorMessage, mediaId);

  @override
  String toString() {
    return 'DeletionResult(type: $type, mediaId: $mediaId, errorMessage: $errorMessage)';
  }
}
