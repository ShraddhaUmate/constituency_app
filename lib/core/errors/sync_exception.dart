class SyncException implements Exception {
  final String message;

  /// true = worth retrying later (timeout, no internet, 5xx)
  final bool retryable;

  const SyncException(this.message, {this.retryable = true});

  @override
  String toString() => message;
}