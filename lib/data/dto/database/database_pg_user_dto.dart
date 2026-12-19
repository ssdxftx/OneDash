/// PostgreSQL 实例中的用户。
class DatabasePgUserDto {
  const DatabasePgUserDto({
    required this.username,
    required this.password,
    required this.description,
    required this.superUser,
    required this.protected,
    required this.databases,
  });

  final String username;
  final String password;
  final String description;
  final bool superUser;
  final bool protected;
  final List<String> databases;

  factory DatabasePgUserDto.fromJson(Map<String, dynamic> json) {
    return DatabasePgUserDto(
      username: json['username']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      superUser: json['superUser'] as bool? ?? false,
      protected: json['protected'] as bool? ?? false,
      databases:
          (json['databases'] as List?)
              ?.map((e) => e.toString())
              .toList(growable: false) ??
          const [],
    );
  }
}
