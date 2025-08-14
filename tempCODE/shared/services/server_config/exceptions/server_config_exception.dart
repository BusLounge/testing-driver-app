class ServerConfigException implements Exception {
  final String message;
  final String? code;

  ServerConfigException(this.message, {this.code});

  @override
  String toString() => 'ServerConfigException: $message${code != null ? ' (Code: $code)' : ''}';
}