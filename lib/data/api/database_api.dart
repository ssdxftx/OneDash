import 'dart:convert';

import '../../core/network/api_response_parser.dart';
import '../../core/network/dio_client.dart';
import '../dto/common/page_result.dart';
import '../dto/cronjob/cronjob_form_data_dto.dart';
import '../dto/database/database_instance_dto.dart';
import '../dto/database/database_pg_user_dto.dart';

/// 数据库 API。
///
/// 对应 1Panel `/databases` 相关接口。
class DatabaseApi {
  DatabaseApi(this._client);

  final DioClient _client;

  /// 获取数据库实例列表。
  ///
  /// [types] 为逗号分隔的数据库类型，如
  /// `postgresql,postgresql-cluster,mysql,mariadb,mysql-cluster,redis,redis-cluster`。
  Future<List<DatabaseInstanceDto>> listInstances(String types) async {
    final resp = await _client.get<Map<String, dynamic>>(
      '/api/v2/databases/db/list/$types',
    );
    final data = resp.data?['data'];
    if (data == null) return const [];
    return (data as List)
        .whereType<Map<String, dynamic>>()
        .map(DatabaseInstanceDto.fromJson)
        .toList();
  }

  /// 搜索数据库实例中的数据库列表。
  Future<PageResult<DatabaseSearchItemDto>> searchDatabases({
    required String database,
    int page = 1,
    int pageSize = 20,
    String info = '',
    String orderBy = 'createdAt',
    String? order,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/search',
      data: {
        'page': page,
        'pageSize': pageSize,
        'info': info,
        'database': database,
        'orderBy': orderBy,
        'order': order ?? 'null',
      },
    );
    return PageResult<DatabaseSearchItemDto>.fromJson(
      ApiResponseParser.map(resp),
      DatabaseSearchItemDto.fromJson,
    );
  }

  /// 搜索 PostgreSQL 实例中的数据库列表。
  Future<PageResult<DatabaseSearchItemDto>> searchPgDatabases({
    required String database,
    int page = 1,
    int pageSize = 20,
    String info = '',
    String orderBy = 'createdAt',
    String? order,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/search',
      data: {
        'page': page,
        'pageSize': pageSize,
        'info': info,
        'database': database,
        'orderBy': orderBy,
        'order': order ?? 'null',
      },
    );
    return PageResult<DatabaseSearchItemDto>.fromJson(
      ApiResponseParser.map(resp),
      DatabaseSearchItemDto.fromJson,
    );
  }

  /// 搜索 MongoDB 实例中的数据库列表。
  Future<PageResult<DatabaseSearchItemDto>> searchMongoDatabases({
    required String database,
    int page = 1,
    int pageSize = 20,
    String info = '',
    String orderBy = 'createdAt',
    String? order,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/mongodb/search',
      data: {
        'page': page,
        'pageSize': pageSize,
        'info': info,
        'database': database,
        'orderBy': orderBy,
        'order': order ?? 'null',
      },
    );
    return PageResult<DatabaseSearchItemDto>.fromJson(
      ApiResponseParser.map(resp),
      DatabaseSearchItemDto.fromJson,
    );
  }

  /// 从 PostgreSQL 服务器同步数据库列表到面板。
  ///
  /// [database] 为 PG 实例名（URL 路径参数）。
  Future<void> loadPgFromRemote({required String database}) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/$database/load',
    );
  }

  /// 获取数据库运行状态与性能指标。
  Future<Map<String, String>> getStatus({
    required String type,
    required String name,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/status',
      data: {'type': type, 'name': name},
    );
    final raw = ApiResponseParser.map(resp);
    return raw.map((k, v) => MapEntry(k, v?.toString() ?? ''));
  }

  /// 删除前检查：是否有网站/应用占用该数据库。
  ///
  /// 返回空数组表示无占用，可以安全删除。
  Future<List<DBResourceDto>> checkDelete({
    required int id,
    required String type,
    required String database,
  }) async {
    final path = _typePath(type, '/del/check');
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases$path',
      data: {'id': id, 'type': type, 'database': database},
    );
    final data = resp.data?['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(DBResourceDto.fromJson)
        .toList();
  }

  /// 删除数据库。
  Future<void> deleteDatabase({
    required int id,
    required String type,
    required String database,
    bool forceDelete = false,
    bool deleteBackup = false,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases${_typePath(type, '/del')}',
      data: {
        'id': id,
        'type': type,
        'database': database,
        'forceDelete': forceDelete,
        'deleteBackup': deleteBackup,
      },
    );
  }

  /// 修改数据库密码。
  ///
  /// [value] 为明文新密码，方法内部按 1Panel 要求做 Base64 编码。
  Future<void> changePassword({
    required int id,
    required String from,
    required String type,
    required String database,
    required String value,
    String? name,
  }) async {
    final encoded = _base64(value);
    if (type == 'mongodb') {
      await _client.post<Map<String, dynamic>>(
        '/api/v2/databases/mongodb/password',
        data: {
          'database': database,
          'name': name ?? database,
          'password': encoded,
        },
      );
      return;
    }
    if (type.startsWith('postgresql')) {
      await _client.post<Map<String, dynamic>>(
        '/api/v2/databases/pg/password',
        data: {
          'id': id,
          'from': from,
          'type': type,
          'database': database,
          'value': encoded,
        },
      );
      return;
    }
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/change/password',
      data: {
        'id': id,
        'from': from,
        'type': type,
        'database': database,
        'value': encoded,
      },
    );
  }

  /// 测试远程数据库连接。
  ///
  /// [body] 为 `DatabaseCreate` 结构的字段映射。
  /// 返回 `true` 表示连接成功。
  Future<bool> checkRemoteConnection(Map<String, dynamic> body) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/db/check',
      data: body,
    );
    return resp.data?['data'] == true;
  }

  /// 创建远程数据库连接。
  Future<void> createRemoteDatabase(Map<String, dynamic> body) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/db',
      data: body,
    );
  }

  /// 搜索远程数据库连接列表。
  Future<PageResult<DatabaseInstanceDto>> searchRemoteDatabases({
    required String type,
    int page = 1,
    int pageSize = 20,
    String info = '',
    String orderBy = 'createdAt',
    String? order,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/db/search',
      data: {
        'page': page,
        'pageSize': pageSize,
        'info': info,
        'type': type,
        'orderBy': orderBy,
        'order': order ?? 'null',
      },
    );
    return PageResult<DatabaseInstanceDto>.fromJson(
      ApiResponseParser.map(resp),
      DatabaseInstanceDto.fromJson,
    );
  }

  /// 检查数据库是否允许远程 root 访问（仅本地数据库）。
  ///
  /// 返回 `true` 表示已开启远程访问。
  Future<bool> getRemoteAccess({
    required String type,
    required String name,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/remote',
      data: {'type': type, 'name': name},
    );
    return resp.data?['data'] == true;
  }

  /// 设置本地数据库实例是否允许远程 root 访问。
  Future<void> updateRemoteAccess({
    required String type,
    required String database,
    required bool remote,
  }) async {
    // 1Panel 修改 root 远程访问权限。
    // id: 0 表示修改 root，database 传实例名，from 固定为 local。
    await changeAccess(
      id: 0,
      from: 'local',
      type: type,
      database: database,
      value: remote ? '%' : 'localhost',
    );
  }

  /// 获取远程数据库连接详情。
  ///
  /// 返回包含 `address`、`port`、`username`、`password` 等字段的原始映射。
  Future<Map<String, dynamic>> getDatabase(String name) async {
    final resp = await _client.get<Map<String, dynamic>>(
      '/api/v2/databases/db/$name',
    );
    return (resp.data?['data'] as Map<String, dynamic>?) ?? {};
  }

  /// 更新远程数据库连接。
  Future<void> updateRemoteDatabase(Map<String, dynamic> body) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/db/update',
      data: body,
    );
  }

  /// 解绑远程数据库实例。
  Future<void> deleteRemoteDatabase({
    required int id,
    required String database,
    bool forceDelete = false,
    bool deleteBackup = false,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/db/del',
      data: {
        'id': id,
        'database': database,
        'deleteBackup': deleteBackup,
        'forceDelete': forceDelete,
      },
    );
  }

  /// 获取字符集与排序规则选项。
  ///
  /// [name] 为当前连接名（实例名），不是新库名。
  Future<List<FormatCollationOption>> getFormatOptions(String name) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/format/options',
      data: {'name': name},
    );
    final data = resp.data?['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map<String, dynamic>>()
        .map(FormatCollationOption.fromJson)
        .toList();
  }

  /// 创建数据库。
  Future<void> createDatabase(Map<String, dynamic> body) async {
    final data = _withEncodedPassword(body);
    await _client.post<Map<String, dynamic>>('/api/v2/databases', data: data);
  }

  /// 创建 PostgreSQL 数据库。
  Future<void> createPgDatabase(Map<String, dynamic> body) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg',
      data: _withEncodedPassword(body),
    );
  }

  /// 从服务器同步数据库（将面板记录与 MySQL 实例对齐）。
  Future<void> loadFromRemote({
    required String from,
    required String type,
    required String database,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/load',
      data: {'from': from, 'type': type, 'database': database},
    );
  }

  /// 修改数据库访问权限。
  ///
  /// [value] 为主机规则：`%`（任意）、`localhost`（仅本机）、或自定义 IP/网段。
  Future<void> changeAccess({
    required int id,
    required String from,
    required String type,
    required String database,
    required String value,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/change/access',
      data: {
        'id': id,
        'from': from,
        'type': type,
        'database': database,
        'value': value,
      },
    );
  }

  /// 加载数据库配置文件内容（如 my.cnf）。
  Future<String> loadConfigFile({
    required String type,
    required String name,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/common/load/file',
      data: {'type': type, 'name': name},
    );
    return ApiResponseParser.primitive<String>(resp);
  }

  /// 更新数据库配置文件。
  Future<void> updateConfigFile({
    required String type,
    required String database,
    required String file,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/common/update/conf',
      data: {'type': type, 'database': database, 'file': file},
    );
    ApiResponseParser.ok(resp);
  }

  /// 加载 MySQL 性能变量。
  Future<MysqlVariables> loadVariables({
    required String type,
    required String name,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/variables',
      data: {'type': type, 'name': name},
    );
    return ApiResponseParser.object(resp, MysqlVariables.fromJson);
  }

  /// 更新 MySQL 性能变量。
  Future<void> updateVariables({
    required String type,
    required String database,
    required List<Map<String, dynamic>> variables,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/variables/update',
      data: {'type': type, 'database': database, 'variables': variables},
    );
    ApiResponseParser.ok(resp);
  }

  // ── Redis 专用接口 ──────────────────────────────────────────

  /// 获取 Redis 运行状态（专用接口，返回结构化指标）。
  Future<Map<String, String>> getRedisStatus({
    required String type,
    required String name,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/redis/status',
      data: {'type': type, 'name': name},
    );
    final raw = ApiResponseParser.map(resp);
    return raw.map((k, v) => MapEntry(k, v?.toString() ?? ''));
  }

  /// 获取 Redis 配置。
  Future<RedisConfDto> getRedisConf({
    required String type,
    required String name,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/redis/conf',
      data: {'type': type, 'name': name},
    );
    return ApiResponseParser.object(resp, RedisConfDto.fromJson);
  }

  /// 更新 Redis 配置（timeout / maxclients / maxmemory）。
  Future<void> updateRedisConf({
    required String dbType,
    required String database,
    required String timeout,
    required String maxclients,
    required String maxmemory,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/redis/conf/update',
      data: {
        'dbType': dbType,
        'database': database,
        'timeout': timeout,
        'maxclients': maxclients,
        'maxmemory': maxmemory,
      },
    );
    ApiResponseParser.ok(resp);
  }

  /// 修改 Redis 密码。
  Future<void> changeRedisPassword({
    required String database,
    required String value,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/redis/password',
      data: {'database': database, 'value': _base64(value)},
    );
    ApiResponseParser.ok(resp);
  }

  /// 获取 Redis 持久化配置。
  Future<RedisPersistenceDto> getRedisPersistence({
    required String type,
    required String name,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/redis/persistence/conf',
      data: {'type': type, 'name': name},
    );
    return ApiResponseParser.object(resp, RedisPersistenceDto.fromJson);
  }

  /// 更新 Redis AOF 持久化配置。
  Future<void> updateRedisAofPersistence({
    required String dbType,
    required String database,
    required String appendonly,
    required String appendfsync,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/redis/persistence/update',
      data: {
        'dbType': dbType,
        'database': database,
        'type': 'aof',
        'appendonly': appendonly,
        'appendfsync': appendfsync,
      },
    );
    ApiResponseParser.ok(resp);
  }

  /// 更新 Redis RDB 持久化配置。
  ///
  /// [save] 为逗号分隔的规则串，如 `"3600 1,300 100,60 10000"`。
  Future<void> updateRedisRdbPersistence({
    required String dbType,
    required String database,
    required String save,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/redis/persistence/update',
      data: {
        'dbType': dbType,
        'database': database,
        'type': 'rbd',
        'save': save,
      },
    );
    ApiResponseParser.ok(resp);
  }

  /// 检查 redis-cli 是否已安装。
  /// GET /api/v2/databases/redis/check
  Future<bool> checkRedisCli() async {
    final resp = await _client.get<Map<String, dynamic>>(
      '/api/v2/databases/redis/check',
    );
    return resp.data?['data'] == true;
  }

  /// 安装 redis-cli（用于远程 Redis 终端）。
  Future<void> installRedisCli() async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/redis/install/cli',
    );
    ApiResponseParser.ok(resp);
  }

  /// 创建 MongoDB 数据库。
  Future<void> createMongoDatabase(Map<String, dynamic> body) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/mongodb',
      data: _withEncodedPassword(body),
    );
  }

  /// 删除 PostgreSQL 数据库。
  Future<void> deletePgDatabase({
    required int id,
    required String type,
    required String database,
    bool forceDelete = false,
    bool deleteBackup = false,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/del',
      data: {
        'id': id,
        'type': type,
        'database': database,
        'forceDelete': forceDelete,
        'deleteBackup': deleteBackup,
      },
    );
  }

  /// 删除 MongoDB 数据库。
  Future<void> deleteMongoDatabase({
    required int id,
    required String database,
    bool forceDelete = false,
    bool deleteBackup = false,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/mongodb/del',
      data: {
        'id': id,
        'type': 'mongodb',
        'database': database,
        'forceDelete': forceDelete,
        'deleteBackup': deleteBackup,
      },
    );
  }

  /// 修改 PostgreSQL 用户权限。
  Future<void> changePgPrivileges({
    required String database,
    required String name,
    required String username,
    required bool superUser,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/privileges',
      data: {
        'database': database,
        'name': name,
        'username': username,
        'superUser': superUser,
      },
    );
  }

  /// 为 PostgreSQL 数据库绑定用户。
  Future<void> bindPgUser({
    required String database,
    required String name,
    required String username,
    required String password,
    bool superUser = false,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/bind',
      data: {
        'database': database,
        'name': name,
        'username': username,
        'password': password,
        'superUser': superUser,
      },
    );
  }

  /// 读取 MongoDB 用户权限。
  Future<String> loadMongoPrivileges({
    required String database,
    required String name,
    required String username,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/mongodb/privileges',
      data: {'database': database, 'name': name, 'username': username},
    );
    return ApiResponseParser.primitive<String>(resp);
  }

  /// 修改 MongoDB 用户权限。
  Future<void> changeMongoPrivileges({
    required String database,
    required String name,
    required String username,
    required String permission,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/mongodb/privileges/change',
      data: {
        'database': database,
        'name': name,
        'username': username,
        'permission': permission,
      },
    );
  }

  /// 为 MongoDB 数据库绑定用户。
  Future<void> bindMongoUser({
    required String database,
    required String name,
    required String username,
    required String password,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/mongodb/bind',
      data: {
        'database': database,
        'name': name,
        'username': username,
        'password': _base64(password),
      },
    );
  }

  // ── 通用用户与授权 ──────────────────────────────────────────

  /// 搜索数据库实例下的用户。
  Future<List<Map<String, dynamic>>> searchUsers({
    required String database,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/users/search',
      data: {'database': database},
    );
    final data = resp.data?['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList(growable: false);
  }

  /// 创建数据库用户。
  Future<void> createUser({
    required String database,
    required String username,
    required String host,
    required String password,
    List<String> dbs = const [],
    String description = '',
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/users',
      data: {
        'database': database,
        'username': username,
        'host': host,
        'password': _base64(password),
        'dbs': dbs,
        'description': description,
      },
    );
  }

  /// 删除数据库用户。
  Future<void> deleteUser({
    required String database,
    required String username,
    required String host,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/users/del',
      data: {'database': database, 'username': username, 'host': host},
    );
  }

  /// 修改数据库用户密码。
  Future<void> changeUserPassword({
    required String database,
    required String username,
    required String host,
    required String password,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/users/password',
      data: {
        'database': database,
        'username': username,
        'host': host,
        'password': _base64(password),
      },
    );
  }

  /// 更新数据库用户（主机与描述）。
  Future<void> updateUser({
    required String database,
    required String username,
    required String host,
    required String newHost,
    String description = '',
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/users/update',
      data: {
        'database': database,
        'username': username,
        'host': host,
        'newHost': newHost,
        'description': description,
      },
    );
  }

  /// 仅保存用户密码到面板记录，不修改数据库中的密码。
  Future<void> saveUserPassword({
    required String database,
    required String username,
    required String host,
    required String password,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/users/password/save',
      data: {
        'database': database,
        'username': username,
        'host': host,
        'password': _base64(password),
      },
    );
  }

  /// 查询 MySQL 授权汇总。
  Future<Map<String, dynamic>> getGrantsSummary({
    required String database,
    required List<String> dbs,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/grants/summary',
      data: {'database': database, 'dbs': dbs},
    );
    return ApiResponseParser.map(resp);
  }

  /// 更新数据库描述。
  Future<void> updateDescription({
    required int id,
    required String type,
    required String description,
  }) async {
    final path = type == 'mongodb'
        ? '/mongodb/description'
        : type.startsWith('postgresql')
        ? '/pg/description'
        : '/description/update';
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases$path',
      data: {'id': id, 'description': description},
    );
  }

  /// 查询数据库实例基础信息。
  Future<Map<String, dynamic>> getCommonInfo({
    required String name,
    required String type,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/common/info',
      data: {'name': name, 'type': type},
    );
    return ApiResponseParser.map(resp);
  }

  /// 从远程载入 MongoDB 数据库。
  Future<void> loadMongoFromRemote({
    required String database,
    String from = 'remote',
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/mongodb/load',
      data: {'from': from, 'type': 'mongodb', 'database': database},
    );
  }

  /// 修改 MongoDB root 密码。
  Future<void> changeMongoRootPassword({
    required int id,
    required String database,
    required String password,
    String from = 'local',
    String type = 'mongodb',
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/mongodb/root/password',
      data: {
        'id': id,
        'from': from,
        'type': type,
        'database': database,
        'value': _base64(password),
      },
    );
  }

  /// 查询用户授权。
  Future<List<Map<String, dynamic>>> searchGrants({
    required String database,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/grants/search',
      data: {'database': database},
    );
    final data = resp.data?['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList(growable: false);
  }

  /// 授予用户数据库权限。
  Future<void> grantUser({
    required String database,
    required String db,
    required String username,
    required String host,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/grants',
      data: {
        'database': database,
        'db': db,
        'username': username,
        'host': host,
      },
    );
  }

  /// 回收用户数据库权限。
  Future<void> revokeGrant({
    required String database,
    required String db,
    required String username,
    required String host,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/grants/del',
      data: {
        'database': database,
        'db': db,
        'username': username,
        'host': host,
      },
    );
  }

  // ── PostgreSQL 用户与授权 ───────────────────────────────────

  /// 查询 PostgreSQL 用户列表（含授权库与是否受保护）。
  Future<List<DatabasePgUserDto>> searchPgUsers({required String database}) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/users/search',
      data: {'database': database},
    );
    return ApiResponseParser.list(resp, DatabasePgUserDto.fromJson);
  }

  /// 新建 PostgreSQL 用户。
  Future<void> createPgUser({
    required String database,
    required String username,
    required String password,
    String description = '',
    bool superUser = false,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/users',
      data: {
        'database': database,
        'username': username,
        'password': _base64(password),
        'description': description,
        'superUser': superUser,
      },
    );
  }

  /// 修改 PostgreSQL 用户描述与超级用户标记。
  Future<void> updatePgUser({
    required String database,
    required String username,
    String description = '',
    bool superUser = false,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/users/update',
      data: {
        'database': database,
        'username': username,
        'description': description,
        'superUser': superUser,
      },
    );
  }

  /// 删除 PostgreSQL 用户。
  Future<void> deletePgUser({
    required String database,
    required String username,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/users/del',
      data: {'database': database, 'username': username},
    );
  }

  /// 修改 PostgreSQL 用户密码（同步数据库与面板记录）。
  Future<void> changePgUserPassword({
    required String database,
    required String username,
    required String password,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/users/password',
      data: {
        'database': database,
        'username': username,
        'password': _base64(password),
      },
    );
  }

  /// 查询使用该 PostgreSQL 用户的应用列表。
  Future<List<String>> checkPgUserPasswordApps({
    required String database,
    required String username,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/users/password/check',
      data: {'database': database, 'username': username},
    );
    return ApiResponseParser.primitiveList<String>(resp);
  }

  /// 仅保存 PostgreSQL 用户密码到面板记录，不修改数据库。
  Future<void> savePgUserPassword({
    required String database,
    required String username,
    required String password,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/users/password/save',
      data: {
        'database': database,
        'username': username,
        'password': _base64(password),
      },
    );
  }

  /// 授予 PostgreSQL 用户某个数据库的全部权限。
  Future<void> grantPgDatabase({
    required String database,
    required String name,
    required String username,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/grants',
      data: {'database': database, 'name': name, 'username': username},
    );
  }

  /// 回收 PostgreSQL 用户某个数据库的全部权限。
  Future<void> revokePgDatabase({
    required String database,
    required String name,
    required String username,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/pg/grants/del',
      data: {'database': database, 'name': name, 'username': username},
    );
  }

  /// 查询 MySQL 用户修改主机/密码时受影响的应用列表。
  Future<List<String>> checkMysqlUserPasswordApps({
    required String database,
    required String username,
    required String host,
    required String newHost,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/users/password/check',
      data: {
        'database': database,
        'username': username,
        'host': host,
        'newHost': newHost,
      },
    );
    return ApiResponseParser.primitiveList<String>(resp);
  }

  /// 逻辑库删除前检查：返回通过远程绑定使用该库的应用名称。
  Future<List<String>> checkRemoteDatabaseDelete({required int id}) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/databases/db/del/check',
      data: {'id': id},
    );
    return ApiResponseParser.primitiveList<String>(resp);
  }

  /// 获取数据库项列表（按类型，用于计划任务表单选择）。
  Future<List<DatabaseItemDto>> loadDatabaseItems(String dbType) async {
    final resp = await _client.get<Map<String, dynamic>>(
      '/api/v2/databases/db/item/$dbType',
    );
    return ApiResponseParser.list(resp, DatabaseItemDto.fromJson);
  }

  static String _base64(String value) => base64Encode(utf8.encode(value));

  static Map<String, dynamic> _withEncodedPassword(Map<String, dynamic> body) {
    final data = Map<String, dynamic>.from(body);
    final password = data['password'];
    if (password is String && password.isNotEmpty) {
      data['password'] = _base64(password);
    }
    return data;
  }

  static String _typePath(String type, String suffix) {
    if (type.startsWith('postgresql')) return '/pg$suffix';
    if (type == 'mongodb') return '/mongodb$suffix';
    return suffix;
  }
}
