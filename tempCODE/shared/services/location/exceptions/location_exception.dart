class LocationException implements Exception {
  final String message;
  final String? code;

  LocationException(this.message, {this.code});

  @override
  String toString() => 'LocationException: $message${code != null ? ' (Code: $code)' : ''}';
}