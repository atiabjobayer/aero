/// Centralized framework errors/exceptions.
class KernelException implements Exception {
  final String message;
  final Object error;
  final StackTrace stackTrace;

  KernelException(this.message, this.error, this.stackTrace);

  @override
  String toString() =>
      'KernelException: $message\nCaused by: $error\n$stackTrace';
}
