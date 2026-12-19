import 'package:dio/dio.dart';

import '../../core/network/api_response_parser.dart';
import '../../core/network/dio_client.dart';
import '../dto/common/page_result.dart';
import '../dto/host/disk_dto.dart';
import '../dto/host/host_diagnostics_dto.dart';
import '../dto/host/host_network_dto.dart';
import '../dto/host/ssh_cert_dto.dart';
import '../dto/host/remote_host_dto.dart';
import '../dto/host/ssh_info_dto.dart';
import '../dto/host/ssh_log_dto.dart';
import '../dto/host/terminal_capability_dto.dart';

/// 主机信息 API。
///
/// 对应 1Panel `/hosts` 相关接口。
class HostApi {
  HostApi(this._client);

  final DioClient _client;

  /// GET `/hosts/monitor/iooptions` - 获取可监控磁盘列表。
  Future<List<String>> getMonitorIoOptions() async {
    final resp = await _client.get<dynamic>('/api/v2/hosts/monitor/iooptions');
    return _optionsFromResponse(resp.data);
  }

  /// GET `/hosts/monitor/netoptions` - 获取可监控网卡列表。
  Future<List<String>> getMonitorNetOptions() async {
    final resp = await _client.get<dynamic>('/api/v2/hosts/monitor/netoptions');
    return _optionsFromResponse(resp.data);
  }

  /// GET /api/v2/hosts/monitor/setting
  Future<Map<String, dynamic>> getMonitorSetting() async {
    final resp = await _client.get<Map<String, dynamic>>(
      '/api/v2/hosts/monitor/setting',
    );
    return ApiResponseParser.map(resp);
  }

  /// POST /api/v2/hosts/monitor/setting/update
  Future<void> updateMonitorSetting(String key, String value) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/monitor/setting/update',
      data: {'key': key, 'value': value},
    );
  }

  /// POST /api/v2/hosts/monitor/search
  Future<List<Map<String, dynamic>>> searchMonitor({
    String param = 'all',
    required DateTime startTime,
    required DateTime endTime,
    String io = 'all',
    String network = 'all',
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/monitor/search',
      data: {
        'param': param,
        'startTime': startTime.toUtc().toIso8601String(),
        'endTime': endTime.toUtc().toIso8601String(),
        'io': io,
        'network': network,
      },
    );
    final data = resp.data?['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList(growable: false);
  }

  /// POST /api/v2/hosts/monitor/clean
  Future<void> cleanMonitor({String type = 'host'}) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/monitor/clean',
      data: {'type': type},
    );
  }

  /// POST /api/v2/hosts/ssh/log — 分页查询 SSH 登录日志。
  Future<PageResult<SshLogDto>> searchSshLogs(SshLogSearchReq req) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/ssh/log',
      data: req.toJson(),
    );
    return PageResult<SshLogDto>.fromJson(
      ApiResponseParser.map(resp),
      SshLogDto.fromJson,
    );
  }

  /// POST /api/v2/hosts/ssh/log/export — 导出当前筛选的 SSH 登录日志。
  Future<String> exportSshLogs(SshLogSearchReq req) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/ssh/log/export',
      data: req.toJson(),
    );
    return ApiResponseParser.primitive<String>(resp);
  }

  /// POST /api/v2/hosts/ssh/log/clean
  Future<void> cleanSshLogs() async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/ssh/log/clean',
      data: const {},
    );
  }

  /// POST /api/v2/hosts/test/byinfo
  Future<bool> testHostConnection(Map<String, dynamic> body) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/test/byinfo',
      data: body,
    );
    return resp.data?['data'] == true;
  }

  /// POST /api/v2/hosts/search — 分页查询远程主机。
  Future<PageResult<RemoteHostDto>> searchRemoteHosts({
    int page = 1,
    int pageSize = 100,
    int groupId = 0,
    String info = '',
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/search',
      data: {
        'page': page,
        'pageSize': pageSize,
        'groupID': groupId,
        'info': info,
      },
    );
    return PageResult<RemoteHostDto>.fromJson(
      ApiResponseParser.map(resp),
      RemoteHostDto.fromJson,
    );
  }

  /// POST /api/v2/hosts/tree — 查询远程主机分组树。
  Future<List<RemoteHostTreeDto>> getRemoteHostTree({String info = ''}) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/tree',
      data: {'info': info},
    );
    return ApiResponseParser.list(resp, RemoteHostTreeDto.fromJson);
  }

  /// POST /api/v2/hosts — 新增远程主机。
  Future<void> createRemoteHost(Map<String, dynamic> body) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts',
      data: body,
    );
    ApiResponseParser.ok(resp);
  }

  /// POST /api/v2/hosts/update — 更新远程主机。
  Future<void> updateRemoteHost(Map<String, dynamic> body) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/update',
      data: body,
    );
    ApiResponseParser.ok(resp);
  }

  /// POST /api/v2/hosts/del — 删除远程主机。
  Future<void> deleteRemoteHosts(List<int> ids) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/del',
      data: {'ids': ids},
    );
    ApiResponseParser.ok(resp);
  }

  /// POST /api/v2/hosts/test/byinfo — 使用连接信息测试远程主机。
  Future<bool> testRemoteHost(Map<String, dynamic> body) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/test/byinfo',
      data: body,
    );
    return ApiResponseParser.primitive<bool>(resp);
  }

  /// POST /api/v2/hosts/test/byid — 按 ID 测试远程主机。
  Future<bool> testRemoteHostById(int id) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/test/byid',
      data: {'id': id},
    );
    return ApiResponseParser.primitive<bool>(resp);
  }

  /// POST /api/v2/hosts/ssh/search
  Future<SshInfoDto> getSshInfo() async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/ssh/search',
      data: const {},
    );
    return ApiResponseParser.object(resp, SshInfoDto.fromJson);
  }

  /// POST /api/v2/hosts/ssh/operate
  Future<void> operateSsh(String operation) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/ssh/operate',
      data: {'operation': operation},
    );
  }

  /// POST /api/v2/hosts/ssh/update — 按 key 更新单项 SSH 配置。
  Future<void> updateSsh(String key, String newValue) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/ssh/update',
      data: {'key': key, 'newValue': newValue},
    );
  }

  /// POST /api/v2/settings/ssh/check — 检查面板本地 SSH 连接是否可用。
  Future<bool> checkLocalSshConnection() async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/settings/ssh/check',
      data: const {},
    );
    return resp.data?['data'] == true;
  }

  /// POST /api/v2/hosts/ssh/file — 读取 SSH 配置文件内容。
  ///
  /// [name] 为 `"sshd"` 或 `"authKeys"`。
  Future<String> loadSshFile(String name) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/ssh/file',
      data: {'name': name},
    );
    return ApiResponseParser.primitive<String>(resp);
  }

  /// POST /api/v2/hosts/ssh/file/update — 写入 SSH 配置文件。
  Future<void> updateSshFile(String key, String path, String value) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/ssh/file/update',
      data: {'key': key, 'path': path, 'value': value},
    );
  }

  // ── SSH 证书/密钥管理 ──────────────────────────────────────────────────

  /// POST /api/v2/hosts/ssh/cert/search — 分页查询 SSH 密钥列表。
  Future<PageResult<SshCertDto>> searchCerts({
    int page = 1,
    int pageSize = 20,
  }) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/ssh/cert/search',
      data: {'page': page, 'pageSize': pageSize},
    );
    return PageResult<SshCertDto>.fromJson(
      ApiResponseParser.map(resp),
      SshCertDto.fromJson,
    );
  }

  /// POST /api/v2/hosts/ssh/cert — 创建 SSH 密钥。
  Future<void> createCert(SshCertOperateReq req) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/ssh/cert',
      data: req.toJson(),
    );
  }

  /// POST /api/v2/hosts/ssh/cert/update — 更新 SSH 密钥。
  Future<void> editCert(SshCertOperateReq req) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/ssh/cert/update',
      data: req.toJson(),
    );
  }

  /// POST /api/v2/hosts/ssh/cert/delete — 删除 SSH 密钥。
  Future<void> deleteCert(List<int> ids, {bool forceDelete = false}) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/ssh/cert/delete',
      data: {'ids': ids, 'forceDelete': forceDelete},
    );
  }

  /// POST /api/v2/hosts/ssh/cert/sync — 同步磁盘密钥到数据库。
  Future<void> syncCert() async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/ssh/cert/sync',
      data: const {},
    );
  }

  // ── 终端会话 ──────────────────────────────────────────────────────────

  /// POST /api/v2/hosts/terminal/sessions/search
  Future<List<Map<String, dynamic>>> searchTerminalSessions() async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/terminal/sessions/search',
      data: const {},
    );
    final data = resp.data?['data'];
    if (data is! List) return const [];
    return data
        .whereType<Map>()
        .map((e) => e.cast<String, dynamic>())
        .toList(growable: false);
  }

  /// POST /api/v2/hosts/terminal/sessions/close
  Future<void> closeTerminalSession(String id) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/terminal/sessions/close',
      data: {'id': id},
    );
  }

  /// POST /api/v2/hosts/terminal/sessions/closeAll
  Future<void> closeAllTerminalSessions() async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/terminal/sessions/closeAll',
      data: const {},
    );
  }

  // ── 磁盘与分区 ────────────────────────────────────────────────────────

  /// GET /api/v2/hosts/disks
  Future<CompleteDiskDto> listDisks() async {
    final resp = await _client.get<Map<String, dynamic>>('/api/v2/hosts/disks');
    return ApiResponseParser.object(resp, CompleteDiskDto.fromJson);
  }

  /// POST /api/v2/hosts/disks/mount
  Future<void> mountDisk(DiskMountReq req) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/disks/mount',
      data: req.toJson(),
    );
  }

  /// POST /api/v2/hosts/disks/partition
  Future<void> partitionDisk(DiskPartitionReq req) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/disks/partition',
      data: req.toJson(),
    );
  }

  /// POST /api/v2/hosts/disks/unmount
  Future<void> unmountDisk(String mountPoint) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/disks/unmount',
      data: {'mountPoint': mountPoint},
    );
  }

  // ── 主机网络配置 ──────────────────────────────────────────────────────

  /// GET /api/v2/hosts/network
  Future<HostNetworkOverview> getHostNetworkOverview() async {
    final resp = await _client.get<Map<String, dynamic>>(
      '/api/v2/hosts/network',
    );
    return ApiResponseParser.object(resp, HostNetworkOverview.fromJson);
  }

  /// POST /api/v2/hosts/network/address
  Future<void> addHostNetworkAddress({
    required String interfaceName,
    required String address,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/network/address',
      data: {
        'interface': interfaceName,
        'address': address,
        'confirmation': interfaceName,
      },
    );
  }

  /// POST /api/v2/hosts/network/address/del
  Future<void> deleteHostNetworkAddress({
    required String interfaceName,
    required String address,
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/network/address/del',
      data: {
        'interface': interfaceName,
        'address': address,
        'confirmation': interfaceName,
      },
    );
  }

  /// POST /api/v2/hosts/network/routes
  Future<void> addHostNetworkRoute(HostNetworkRoute route) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/network/routes',
      data: {...route.toJson(), 'confirmation': route.interface},
    );
  }

  /// POST /api/v2/hosts/network/routes/del
  Future<void> deleteHostNetworkRoute(HostNetworkRoute route) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/network/routes/del',
      data: {...route.toJson(), 'confirmation': route.interface},
    );
  }

  /// POST /api/v2/hosts/network/routes/check
  Future<HostNetworkRouteCheck> checkHostNetworkRoute(
    HostNetworkRoute route,
  ) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/network/routes/check',
      data: route.toJson(),
    );
    return ApiResponseParser.object(resp, HostNetworkRouteCheck.fromJson);
  }

  /// POST /api/v2/hosts/network/routes/check/batch
  Future<List<HostNetworkRouteCheck>> checkHostNetworkRoutes(
    List<HostNetworkRoute> routes,
  ) async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/network/routes/check/batch',
      data: {
        'routes': routes.map((e) => e.toJson()).toList(),
      },
    );
    return ApiResponseParser.list(resp, HostNetworkRouteCheck.fromJson);
  }

  /// POST /api/v2/hosts/users — 主机 SSH 用户列表。
  Future<List<String>> listHostUsers() async {
    final resp = await _client.post<Map<String, dynamic>>(
      '/api/v2/hosts/users',
      data: const {},
    );
    return ApiResponseParser.primitiveList<String>(resp);
  }

  /// GET /api/v2/hosts/disks/dependencies — 分区工具依赖状态。
  Future<bool> getDiskDependencies() async {
    final resp = await _client.get<Map<String, dynamic>>(
      '/api/v2/hosts/disks/dependencies',
    );
    return ApiResponseParser.map(resp)['installed'] == true;
  }

  // ── 内部终端会话控制（1Panel 内部服务间接口） ────────────────────────

  /// GET /api/v2/internal/terminal/capabilities
  ///
  /// 返回面板要求的终端 API Key 租约版本。该路由属于 1Panel 内部控制面，
  /// 普通用户界面不使用。
  Future<TerminalCapabilitiesDto> getTerminalCapabilities() async {
    final resp = await _client.get<Map<String, dynamic>>(
      '/api/v2/internal/terminal/capabilities',
    );
    return TerminalCapabilitiesDto.fromJson(ApiResponseParser.map(resp));
  }

  /// POST /api/v2/internal/terminal/sessions/revoke
  ///
  /// 吊销终端会话。`scope` 取值 `auth_session`、`user` 或 `all`；
  /// `auth_session` 需要同时提供 `userId` 与 `authSessionId`，
  /// `user` 需要 `userId`。该路由属于 1Panel 内部控制面。
  Future<void> revokeTerminalSessions({
    required String scope,
    String userId = '',
    String authSessionId = '',
  }) async {
    await _client.post<Map<String, dynamic>>(
      '/api/v2/internal/terminal/sessions/revoke',
      data: {
        'scope': scope,
        'userId': userId,
        'authSessionId': authSessionId,
      },
    );
  }

  // ── 运行时诊断 ────────────────────────────────────────────────────────

  /// GET /api/v2/hosts/diagnostics/summary
  Future<DiagnosticsSummaryDto> getDiagnosticsSummary() async {
    final resp = await _client.get<Map<String, dynamic>>(
      '/api/v2/hosts/diagnostics/summary',
    );
    return ApiResponseParser.object(resp, DiagnosticsSummaryDto.fromJson);
  }

  /// GET /api/v2/core/hosts/diagnostics/summary
  Future<DiagnosticsSummaryDto> getCoreDiagnosticsSummary() async {
    final resp = await _client.get<Map<String, dynamic>>(
      '/api/v2/core/hosts/diagnostics/summary',
    );
    return ApiResponseParser.object(resp, DiagnosticsSummaryDto.fromJson);
  }

  /// GET /api/v2/hosts/diagnostics/goroutines
  Future<GoroutineSnapshotDto> getGoroutineSnapshot() async {
    final resp = await _client.get<Map<String, dynamic>>(
      '/api/v2/hosts/diagnostics/goroutines',
    );
    return ApiResponseParser.object(resp, GoroutineSnapshotDto.fromJson);
  }

  /// GET /api/v2/core/hosts/diagnostics/goroutines
  Future<GoroutineSnapshotDto> getCoreGoroutineSnapshot() async {
    final resp = await _client.get<Map<String, dynamic>>(
      '/api/v2/core/hosts/diagnostics/goroutines',
    );
    return ApiResponseParser.object(resp, GoroutineSnapshotDto.fromJson);
  }

  /// GET /api/v2/hosts/components/:name — 检测主机组件。
  Future<ComponentInfoDto> getComponentInfo(String name) async {
    final resp = await _client.get<Map<String, dynamic>>(
      '/api/v2/hosts/components/${Uri.encodeComponent(name)}',
    );
    return ApiResponseParser.object(resp, ComponentInfoDto.fromJson);
  }

  /// POST /api/v2/hosts/diagnostics/profiles — 返回 pprof 二进制内容。
  Future<List<int>> createDiagnosticsProfile({
    required String type,
    required int duration,
  }) async {
    final resp = await _client.post<List<int>>(
      '/api/v2/hosts/diagnostics/profiles',
      data: {'type': type, 'duration': duration},
      options: Options(responseType: ResponseType.bytes),
    );
    return resp.data ?? const [];
  }

  /// POST /api/v2/core/hosts/diagnostics/profiles — 返回 pprof 二进制内容。
  Future<List<int>> createCoreDiagnosticsProfile({
    required String type,
    required int duration,
  }) async {
    final resp = await _client.post<List<int>>(
      '/api/v2/core/hosts/diagnostics/profiles',
      data: {'type': type, 'duration': duration},
      options: Options(responseType: ResponseType.bytes),
    );
    return resp.data ?? const [];
  }

  static List<String> _optionsFromResponse(Object? body) {
    final data = body is Map ? body['data'] : null;
    if (data is! List) return const [];

    return data
        .map((item) {
          if (item is Map) return item['option']?.toString();
          return item?.toString();
        })
        .whereType<String>()
        .where((option) => option.isNotEmpty)
        .toList(growable: false);
  }
}
