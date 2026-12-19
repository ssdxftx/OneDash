import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/network/dio_client_provider.dart';
import '../../domain/repositories/database_repository.dart';
import '../../presentation/features/server_detail/providers/active_server_provider.dart';
import '../api/app_api.dart';
import '../api/database_api.dart';
import '../api/file_api.dart';
import '../dto/common/page_result.dart';
import '../dto/database/database_instance_dto.dart';
import '../dto/database/database_pg_user_dto.dart';
import '../dto/database/slow_log_file_dto.dart';

part 'database_repository_impl.g.dart';

/// [DatabaseRepository] 的默认实现。
class DatabaseRepositoryImpl implements DatabaseRepository {
  DatabaseRepositoryImpl(this._api, this._fileApi, this._appApi);

  final DatabaseApi _api;
  final FileApi _fileApi;
  final AppApi _appApi;

  @override
  Future<List<DatabaseInstanceDto>> listInstances(String types) =>
      _api.listInstances(types);

  @override
  Future<PageResult<DatabaseInstanceDto>> searchRemoteDatabases({
    required String type,
    int page = 1,
    int pageSize = 100,
    String info = '',
    String orderBy = 'createdAt',
    String? order,
  }) => _api.searchRemoteDatabases(
    type: type,
    page: page,
    pageSize: pageSize,
    info: info,
    orderBy: orderBy,
    order: order,
  );

  @override
  Future<DatabaseCheckDto> checkInstalled({
    required String key,
    required String name,
  }) => _appApi.checkInstalledByKey(key: key, name: name);

  @override
  Future<int> getInstalledAppPort({required String type, String name = ''}) =>
      _appApi.getInstalledAppPort(type: type, name: name);

  @override
  Future<PageResult<DatabaseSearchItemDto>> searchDatabases({
    required String database,
    int page = 1,
    int pageSize = 20,
    String info = '',
  }) => _api.searchDatabases(
    database: database,
    page: page,
    pageSize: pageSize,
    info: info,
  );

  @override
  Future<Map<String, String>> getStatus({
    required String type,
    required String name,
  }) => _api.getStatus(type: type, name: name);

  @override
  Future<PageResult<DatabaseSearchItemDto>> searchPgDatabases({
    required String database,
    int page = 1,
    int pageSize = 20,
    String info = '',
  }) => _api.searchPgDatabases(
    database: database,
    page: page,
    pageSize: pageSize,
    info: info,
  );

  @override
  Future<void> loadPgFromRemote({required String database}) =>
      _api.loadPgFromRemote(database: database);

  @override
  Future<List<DBResourceDto>> checkDelete({
    required int id,
    required String type,
    required String database,
  }) => _api.checkDelete(id: id, type: type, database: database);

  @override
  Future<void> deleteDatabase({
    required int id,
    required String type,
    required String database,
    bool forceDelete = false,
    bool deleteBackup = false,
  }) => _api.deleteDatabase(
    id: id,
    type: type,
    database: database,
    forceDelete: forceDelete,
    deleteBackup: deleteBackup,
  );

  @override
  Future<void> changePassword({
    required int id,
    required String from,
    required String type,
    required String database,
    required String value,
    String? name,
  }) => _api.changePassword(
    id: id,
    from: from,
    type: type,
    database: database,
    value: value,
    name: name,
  );

  @override
  Future<void> changeAccess({
    required int id,
    required String from,
    required String type,
    required String database,
    required String value,
  }) => _api.changeAccess(
    id: id,
    from: from,
    type: type,
    database: database,
    value: value,
  );

  @override
  Future<bool> checkRemoteConnection(Map<String, dynamic> body) =>
      _api.checkRemoteConnection(body);

  @override
  Future<void> createRemoteDatabase(Map<String, dynamic> body) =>
      _api.createRemoteDatabase(body);

  @override
  Future<Map<String, dynamic>> getConnInfo({
    required String type,
    required String name,
  }) => _appApi.getInstalledConnInfo(type: type, name: name);

  @override
  Future<bool> getRemoteAccess({required String type, required String name}) =>
      _api.getRemoteAccess(type: type, name: name);

  @override
  Future<void> updateRemoteAccess({
    required String type,
    required String database,
    required bool remote,
  }) => _api.updateRemoteAccess(type: type, database: database, remote: remote);

  @override
  Future<Map<String, dynamic>> getDatabase(String name) =>
      _api.getDatabase(name);

  @override
  Future<void> updateRemoteDatabase(Map<String, dynamic> body) =>
      _api.updateRemoteDatabase(body);

  @override
  Future<void> deleteRemoteDatabase({
    required int id,
    required String database,
    bool forceDelete = false,
    bool deleteBackup = false,
  }) => _api.deleteRemoteDatabase(
    id: id,
    database: database,
    forceDelete: forceDelete,
    deleteBackup: deleteBackup,
  );

  @override
  Future<List<FormatCollationOption>> getFormatOptions(String name) =>
      _api.getFormatOptions(name);

  @override
  Future<void> createDatabase(Map<String, dynamic> body) =>
      _api.createDatabase(body);

  @override
  Future<void> createPgDatabase(Map<String, dynamic> body) =>
      _api.createPgDatabase(body);

  @override
  Future<void> loadFromRemote({
    required String from,
    required String type,
    required String database,
  }) => _api.loadFromRemote(from: from, type: type, database: database);

  @override
  Future<String> loadConfigFile({required String type, required String name}) =>
      _api.loadConfigFile(type: type, name: name);

  @override
  Future<void> updateConfigFile({
    required String type,
    required String database,
    required String file,
  }) => _api.updateConfigFile(type: type, database: database, file: file);

  @override
  Future<MysqlVariables> loadVariables({
    required String type,
    required String name,
  }) => _api.loadVariables(type: type, name: name);

  @override
  Future<void> updateVariables({
    required String type,
    required String database,
    required List<Map<String, dynamic>> variables,
  }) => _api.updateVariables(
    type: type,
    database: database,
    variables: variables,
  );

  @override
  Future<SlowLogFileDto> readSlowLog({
    required String type,
    required String name,
    int page = 1,
    bool latest = true,
  }) => _fileApi.readFile<SlowLogFileDto>(
    id: 0,
    type: '$type-slow-logs',
    name: name,
    fromJson: SlowLogFileDto.fromJson,
    page: page,
    pageSize: 500,
    latest: latest,
  );

  // ── Redis 专用 ──────────────────────────────────────────────

  @override
  Future<Map<String, String>> getRedisStatus({
    required String type,
    required String name,
  }) => _api.getRedisStatus(type: type, name: name);

  @override
  Future<RedisConfDto> getRedisConf({
    required String type,
    required String name,
  }) => _api.getRedisConf(type: type, name: name);

  @override
  Future<void> updateRedisConf({
    required String dbType,
    required String database,
    required String timeout,
    required String maxclients,
    required String maxmemory,
  }) => _api.updateRedisConf(
    dbType: dbType,
    database: database,
    timeout: timeout,
    maxclients: maxclients,
    maxmemory: maxmemory,
  );

  @override
  Future<void> changeRedisPassword({
    required String database,
    required String value,
  }) => _api.changeRedisPassword(database: database, value: value);

  @override
  Future<RedisPersistenceDto> getRedisPersistence({
    required String type,
    required String name,
  }) => _api.getRedisPersistence(type: type, name: name);

  @override
  Future<void> updateRedisAofPersistence({
    required String dbType,
    required String database,
    required String appendonly,
    required String appendfsync,
  }) => _api.updateRedisAofPersistence(
    dbType: dbType,
    database: database,
    appendonly: appendonly,
    appendfsync: appendfsync,
  );

  @override
  Future<void> updateRedisRdbPersistence({
    required String dbType,
    required String database,
    required String save,
  }) => _api.updateRedisRdbPersistence(
    dbType: dbType,
    database: database,
    save: save,
  );

  @override
  Future<bool> checkRedisCli() => _api.checkRedisCli();

  @override
  Future<void> installRedisCli() => _api.installRedisCli();

  @override
  Future<PageResult<DatabaseSearchItemDto>> searchMongoDatabases({
    required String database,
    int page = 1,
    int pageSize = 20,
    String info = '',
  }) => _api.searchMongoDatabases(
    database: database,
    page: page,
    pageSize: pageSize,
    info: info,
  );

  @override
  Future<void> createMongoDatabase(Map<String, dynamic> body) =>
      _api.createMongoDatabase(body);

  @override
  Future<void> deletePgDatabase({
    required int id,
    required String type,
    required String database,
    bool forceDelete = false,
    bool deleteBackup = false,
  }) => _api.deletePgDatabase(
    id: id,
    type: type,
    database: database,
    forceDelete: forceDelete,
    deleteBackup: deleteBackup,
  );

  @override
  Future<void> deleteMongoDatabase({
    required int id,
    required String database,
    bool forceDelete = false,
    bool deleteBackup = false,
  }) => _api.deleteMongoDatabase(
    id: id,
    database: database,
    forceDelete: forceDelete,
    deleteBackup: deleteBackup,
  );

  @override
  Future<void> changePgPrivileges({
    required String database,
    required String name,
    required String username,
    required bool superUser,
  }) => _api.changePgPrivileges(
    database: database,
    name: name,
    username: username,
    superUser: superUser,
  );

  @override
  Future<void> bindPgUser({
    required String database,
    required String name,
    required String username,
    required String password,
    bool superUser = false,
  }) => _api.bindPgUser(
    database: database,
    name: name,
    username: username,
    password: password,
    superUser: superUser,
  );

  @override
  Future<String> loadMongoPrivileges({
    required String database,
    required String name,
    required String username,
  }) => _api.loadMongoPrivileges(
    database: database,
    name: name,
    username: username,
  );

  @override
  Future<void> changeMongoPrivileges({
    required String database,
    required String name,
    required String username,
    required String permission,
  }) => _api.changeMongoPrivileges(
    database: database,
    name: name,
    username: username,
    permission: permission,
  );

  @override
  Future<void> bindMongoUser({
    required String database,
    required String name,
    required String username,
    required String password,
  }) => _api.bindMongoUser(
    database: database,
    name: name,
    username: username,
    password: password,
  );

  @override
  Future<List<Map<String, dynamic>>> searchUsers({required String database}) =>
      _api.searchUsers(database: database);

  @override
  Future<void> createUser({
    required String database,
    required String username,
    required String host,
    required String password,
    List<String> dbs = const [],
    String description = '',
  }) => _api.createUser(
    database: database,
    username: username,
    host: host,
    password: password,
    dbs: dbs,
    description: description,
  );

  @override
  Future<void> deleteUser({
    required String database,
    required String username,
    required String host,
  }) => _api.deleteUser(database: database, username: username, host: host);

  @override
  Future<void> updateUser({
    required String database,
    required String username,
    required String host,
    required String newHost,
    String description = '',
  }) => _api.updateUser(
    database: database,
    username: username,
    host: host,
    newHost: newHost,
    description: description,
  );

  @override
  Future<void> saveUserPassword({
    required String database,
    required String username,
    required String host,
    required String password,
  }) => _api.saveUserPassword(
    database: database,
    username: username,
    host: host,
    password: password,
  );

  @override
  Future<Map<String, dynamic>> getGrantsSummary({
    required String database,
    required List<String> dbs,
  }) => _api.getGrantsSummary(database: database, dbs: dbs);

  @override
  Future<void> updateDescription({
    required int id,
    required String type,
    required String description,
  }) => _api.updateDescription(id: id, type: type, description: description);

  @override
  Future<Map<String, dynamic>> getCommonInfo({
    required String name,
    required String type,
  }) => _api.getCommonInfo(name: name, type: type);

  @override
  Future<void> loadMongoFromRemote({
    required String database,
    String from = 'remote',
  }) => _api.loadMongoFromRemote(database: database, from: from);

  @override
  Future<void> changeMongoRootPassword({
    required int id,
    required String database,
    required String password,
    String from = 'local',
    String type = 'mongodb',
  }) => _api.changeMongoRootPassword(
    id: id,
    database: database,
    password: password,
    from: from,
    type: type,
  );

  @override
  Future<void> changeUserPassword({
    required String database,
    required String username,
    required String host,
    required String password,
  }) => _api.changeUserPassword(
    database: database,
    username: username,
    host: host,
    password: password,
  );

  @override
  Future<List<Map<String, dynamic>>> searchGrants({required String database}) =>
      _api.searchGrants(database: database);

  @override
  Future<void> grantUser({
    required String database,
    required String db,
    required String username,
    required String host,
  }) => _api.grantUser(
    database: database,
    db: db,
    username: username,
    host: host,
  );

  @override
  Future<void> revokeGrant({
    required String database,
    required String db,
    required String username,
    required String host,
  }) => _api.revokeGrant(
    database: database,
    db: db,
    username: username,
    host: host,
  );

  @override
  Future<List<DatabasePgUserDto>> searchPgUsers({required String database}) =>
      _api.searchPgUsers(database: database);

  @override
  Future<void> createPgUser({
    required String database,
    required String username,
    required String password,
    String description = '',
    bool superUser = false,
  }) => _api.createPgUser(
    database: database,
    username: username,
    password: password,
    description: description,
    superUser: superUser,
  );

  @override
  Future<void> updatePgUser({
    required String database,
    required String username,
    String description = '',
    bool superUser = false,
  }) => _api.updatePgUser(
    database: database,
    username: username,
    description: description,
    superUser: superUser,
  );

  @override
  Future<void> deletePgUser({
    required String database,
    required String username,
  }) => _api.deletePgUser(database: database, username: username);

  @override
  Future<void> changePgUserPassword({
    required String database,
    required String username,
    required String password,
  }) => _api.changePgUserPassword(
    database: database,
    username: username,
    password: password,
  );

  @override
  Future<List<String>> checkPgUserPasswordApps({
    required String database,
    required String username,
  }) => _api.checkPgUserPasswordApps(
    database: database,
    username: username,
  );

  @override
  Future<void> savePgUserPassword({
    required String database,
    required String username,
    required String password,
  }) => _api.savePgUserPassword(
    database: database,
    username: username,
    password: password,
  );

  @override
  Future<void> grantPgDatabase({
    required String database,
    required String name,
    required String username,
  }) => _api.grantPgDatabase(
    database: database,
    name: name,
    username: username,
  );

  @override
  Future<void> revokePgDatabase({
    required String database,
    required String name,
    required String username,
  }) => _api.revokePgDatabase(
    database: database,
    name: name,
    username: username,
  );

  @override
  Future<List<String>> checkMysqlUserPasswordApps({
    required String database,
    required String username,
    required String host,
    required String newHost,
  }) => _api.checkMysqlUserPasswordApps(
    database: database,
    username: username,
    host: host,
    newHost: newHost,
  );

  @override
  Future<List<String>> checkRemoteDatabaseDelete({required int id}) =>
      _api.checkRemoteDatabaseDelete(id: id);
}

/// 基于当前激活服务器的仓库 Provider。
@Riverpod()
Future<DatabaseRepository> databaseRepository(Ref ref) async {
  final serverId = ref.watch(activeServerIdProvider);
  final client = await ref.watch(dioClientProvider(serverId).future);
  return DatabaseRepositoryImpl(
    DatabaseApi(client),
    FileApi(client),
    AppApi(client),
  );
}
