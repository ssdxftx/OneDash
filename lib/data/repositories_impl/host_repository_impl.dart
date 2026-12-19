import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/dio_client_provider.dart';
import '../../domain/repositories/host_repository.dart';
import '../api/host_api.dart';
import '../dto/host/disk_dto.dart';
import '../dto/common/page_result.dart';
import '../dto/host/host_diagnostics_dto.dart';
import '../dto/host/host_network_dto.dart';
import '../dto/host/remote_host_dto.dart';
import '../dto/host/ssh_cert_dto.dart';
import '../dto/host/ssh_info_dto.dart';
import '../dto/host/ssh_log_dto.dart';
import '../dto/host/terminal_capability_dto.dart';

class HostRepositoryImpl implements HostRepository {
  HostRepositoryImpl(this._api);

  final HostApi _api;

  @override
  Future<Map<String, dynamic>> getMonitorSetting() => _api.getMonitorSetting();

  @override
  Future<void> updateMonitorSetting(String key, String value) =>
      _api.updateMonitorSetting(key, value);

  @override
  Future<List<Map<String, dynamic>>> searchMonitor({
    String param = 'all',
    required DateTime startTime,
    required DateTime endTime,
  }) =>
      _api.searchMonitor(param: param, startTime: startTime, endTime: endTime);

  @override
  Future<void> cleanMonitor({String type = 'host'}) =>
      _api.cleanMonitor(type: type);

  @override
  Future<void> cleanSshLogs() => _api.cleanSshLogs();

  @override
  Future<PageResult<SshLogDto>> searchSshLogs(SshLogSearchReq req) =>
      _api.searchSshLogs(req);

  @override
  Future<String> exportSshLogs(SshLogSearchReq req) => _api.exportSshLogs(req);

  @override
  Future<SshInfoDto> getSshInfo() => _api.getSshInfo();

  @override
  Future<String> loadSshFile(String name) => _api.loadSshFile(name);

  @override
  Future<void> updateSshFile(String key, String path, String value) =>
      _api.updateSshFile(key, path, value);

  @override
  Future<void> updateSsh(String key, String newValue) =>
      _api.updateSsh(key, newValue);

  @override
  Future<void> operateSsh(String operation) => _api.operateSsh(operation);

  @override
  Future<bool> checkLocalSshConnection() => _api.checkLocalSshConnection();

  @override
  Future<bool> testHostConnection(Map<String, dynamic> body) =>
      _api.testHostConnection(body);

  @override
  Future<PageResult<RemoteHostDto>> searchRemoteHosts({
    int page = 1,
    int pageSize = 100,
    int groupId = 0,
    String info = '',
  }) => _api.searchRemoteHosts(
    page: page,
    pageSize: pageSize,
    groupId: groupId,
    info: info,
  );

  @override
  Future<List<RemoteHostTreeDto>> getRemoteHostTree({String info = ''}) =>
      _api.getRemoteHostTree(info: info);

  @override
  Future<void> createRemoteHost(Map<String, dynamic> body) =>
      _api.createRemoteHost(body);

  @override
  Future<void> updateRemoteHost(Map<String, dynamic> body) =>
      _api.updateRemoteHost(body);

  @override
  Future<void> deleteRemoteHosts(List<int> ids) => _api.deleteRemoteHosts(ids);

  @override
  Future<bool> testRemoteHost(Map<String, dynamic> body) =>
      _api.testRemoteHost(body);

  @override
  Future<bool> testRemoteHostById(int id) => _api.testRemoteHostById(id);

  @override
  Future<List<SshCertDto>> searchSshCerts() async {
    final page = await _api.searchCerts(pageSize: 100);
    return page.items;
  }

  @override
  Future<void> createSshCert(SshCertOperateReq req) => _api.createCert(req);

  @override
  Future<void> editSshCert(SshCertOperateReq req) => _api.editCert(req);

  @override
  Future<void> deleteSshCert(int id) => _api.deleteCert([id]);

  @override
  Future<void> syncSshCerts() => _api.syncCert();

  @override
  Future<List<Map<String, dynamic>>> searchTerminalSessions() =>
      _api.searchTerminalSessions();

  @override
  Future<void> closeTerminalSession(String id) => _api.closeTerminalSession(id);

  @override
  Future<void> closeAllTerminalSessions() => _api.closeAllTerminalSessions();

  @override
  Future<CompleteDiskDto> getDisks() => _api.listDisks();

  @override
  Future<void> mountDisk(DiskMountReq req) => _api.mountDisk(req);

  @override
  Future<void> partitionDisk(DiskPartitionReq req) => _api.partitionDisk(req);

  @override
  Future<void> unmountDisk(String mountPoint) => _api.unmountDisk(mountPoint);

  @override
  Future<DiagnosticsSummaryDto> getDiagnosticsSummary() =>
      _api.getDiagnosticsSummary();

  @override
  Future<DiagnosticsSummaryDto> getCoreDiagnosticsSummary() =>
      _api.getCoreDiagnosticsSummary();

  @override
  Future<GoroutineSnapshotDto> getCoreGoroutineSnapshot() =>
      _api.getCoreGoroutineSnapshot();

  @override
  Future<List<int>> createCoreDiagnosticsProfile({
    required String type,
    required int duration,
  }) => _api.createCoreDiagnosticsProfile(type: type, duration: duration);

  @override
  Future<GoroutineSnapshotDto> getGoroutineSnapshot() =>
      _api.getGoroutineSnapshot();

  @override
  Future<List<int>> createDiagnosticsProfile({
    required String type,
    required int duration,
  }) => _api.createDiagnosticsProfile(type: type, duration: duration);

  @override
  Future<ComponentInfoDto> getComponentInfo(String name) =>
      _api.getComponentInfo(name);

  @override
  Future<HostNetworkOverview> getHostNetworkOverview() =>
      _api.getHostNetworkOverview();

  @override
  Future<void> addHostNetworkAddress({
    required String interfaceName,
    required String address,
  }) => _api.addHostNetworkAddress(
    interfaceName: interfaceName,
    address: address,
  );

  @override
  Future<void> deleteHostNetworkAddress({
    required String interfaceName,
    required String address,
  }) => _api.deleteHostNetworkAddress(
    interfaceName: interfaceName,
    address: address,
  );

  @override
  Future<void> addHostNetworkRoute(HostNetworkRoute route) =>
      _api.addHostNetworkRoute(route);

  @override
  Future<void> deleteHostNetworkRoute(HostNetworkRoute route) =>
      _api.deleteHostNetworkRoute(route);

  @override
  Future<HostNetworkRouteCheck> checkHostNetworkRoute(HostNetworkRoute route) =>
      _api.checkHostNetworkRoute(route);

  @override
  Future<List<HostNetworkRouteCheck>> checkHostNetworkRoutes(
    List<HostNetworkRoute> routes,
  ) => _api.checkHostNetworkRoutes(routes);

  @override
  Future<List<String>> listHostUsers() => _api.listHostUsers();

  @override
  Future<bool> getDiskDependencies() => _api.getDiskDependencies();

  @override
  Future<TerminalCapabilitiesDto> getTerminalCapabilities() =>
      _api.getTerminalCapabilities();

  @override
  Future<void> revokeTerminalSessions({
    required String scope,
    String userId = '',
    String authSessionId = '',
  }) => _api.revokeTerminalSessions(
    scope: scope,
    userId: userId,
    authSessionId: authSessionId,
  );
}

final hostRepositoryProvider = FutureProvider.autoDispose
    .family<HostRepository, int>((ref, serverId) async {
      final client = await ref.watch(dioClientProvider(serverId).future);
      return HostRepositoryImpl(HostApi(client));
    }, name: 'hostRepositoryProvider');
