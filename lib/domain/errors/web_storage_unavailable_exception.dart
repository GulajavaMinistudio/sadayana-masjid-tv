/// Pure-Dart typed exception raised when browser storage (IndexedDB)
/// is unavailable or blocked (e.g., strict Private/Incognito mode).
class WebStorageUnavailableException implements Exception {
  final String message;
  final Object? cause;

  const WebStorageUnavailableException(this.message, {this.cause});

  @override
  String toString() => 'WebStorageUnavailableException: $message';
}
