class AppInstalledInfoDto {
  const AppInstalledInfoDto({
    required this.id,
    required this.name,
    required this.version,
    required this.status,
    required this.message,
    required this.httpPort,
    required this.container,
    required this.composePath,
    required this.appKey,
    this.env = const {},
    this.appPorts = const [],
    this.recoveryRequired = false,
    this.recoveryTaskID = '',
    this.restorePending = false,
  });

  final int id;
  final String name;
  final String version;
  final String status;
  final String message;
  final int httpPort;
  final String container;
  final String composePath;
  final String appKey;
  final Map<String, String> env;
  final List<int> appPorts;
  final bool recoveryRequired;
  final String recoveryTaskID;
  final bool restorePending;

  factory AppInstalledInfoDto.fromJson(Map<String, dynamic> json) {
    return AppInstalledInfoDto(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      version: json['version'] as String? ?? '',
      status: json['status'] as String? ?? '',
      message: json['message'] as String? ?? '',
      httpPort: json['HttpPort'] as int? ?? json['httpPort'] as int? ?? 0,
      container: json['container'] as String? ?? '',
      composePath: json['composePath'] as String? ?? '',
      appKey: json['appKey'] as String? ?? '',
      env: _parseStringMap(json['env']),
      appPorts:
          (json['appPorts'] as List?)
              ?.map((item) => (item as num?)?.toInt() ?? 0)
              .where((item) => item > 0)
              .toList(growable: false) ??
          const [],
      recoveryRequired: json['recoveryRequired'] as bool? ?? false,
      recoveryTaskID: json['recoveryTaskID'] as String? ?? '',
      restorePending: json['restorePending'] as bool? ?? false,
    );
  }

  static Map<String, String> _parseStringMap(Object? value) {
    if (value is! Map) return const {};
    return value.map((key, item) => MapEntry(key.toString(), item.toString()));
  }
}
