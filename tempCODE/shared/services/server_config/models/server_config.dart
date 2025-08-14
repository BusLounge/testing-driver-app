class ServerConfig {
  final String id;
  final String name;
  final String apiUrl;
  final String mqttHost;
  final int mqttPort;
  final bool useTls;
  final String? username;
  final String? password;
  final Map<String, dynamic>? additionalSettings;
  final ServerEnvironment environment;

  ServerConfig({
    required this.id,
    required this.name,
    required this.apiUrl,
    required this.mqttHost,
    required this.mqttPort,
    this.useTls = false,
    this.username,
    this.password,
    this.additionalSettings,
    this.environment = ServerEnvironment.development,
  });

  factory ServerConfig.fromMap(Map<String, dynamic> map) {
    return ServerConfig(
      id: map['id'],
      name: map['name'],
      apiUrl: map['apiUrl'],
      mqttHost: map['mqttHost'],
      mqttPort: map['mqttPort'],
      useTls: map['useTls'] ?? false,
      username: map['username'],
      password: map['password'],
      additionalSettings: map['additionalSettings'],
      environment: ServerEnvironment.values.firstWhere(
        (e) => e.toString() == 'ServerEnvironment.${map['environment']}',
        orElse: () => ServerEnvironment.development,
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'apiUrl': apiUrl,
      'mqttHost': mqttHost,
      'mqttPort': mqttPort,
      'useTls': useTls,
      'username': username,
      'password': password,
      'additionalSettings': additionalSettings,
      'environment': environment.toString().split('.').last,
    };
  }

  ServerConfig copyWith({
    String? id,
    String? name,
    String? apiUrl,
    String? mqttHost,
    int? mqttPort,
    bool? useTls,
    String? username,
    String? password,
    Map<String, dynamic>? additionalSettings,
    ServerEnvironment? environment,
  }) {
    return ServerConfig(
      id: id ?? this.id,
      name: name ?? this.name,
      apiUrl: apiUrl ?? this.apiUrl,
      mqttHost: mqttHost ?? this.mqttHost,
      mqttPort: mqttPort ?? this.mqttPort,
      useTls: useTls ?? this.useTls,
      username: username ?? this.username,
      password: password ?? this.password,
      additionalSettings: additionalSettings ?? this.additionalSettings,
      environment: environment ?? this.environment,
    );
  }
}

enum ServerEnvironment {
  development,
  staging,
  production,
  custom,
}