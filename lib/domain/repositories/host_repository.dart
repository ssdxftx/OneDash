import '../../data/dto/common/page_result.dart';
import '../../data/dto/host/disk_dto.dart';
import '../../data/dto/host/host_diagnostics_dto.dart';
import '../../data/dto/host/host_network_dto.dart';
import '../../data/dto/host/remote_host_dto.dart';
import '../../data/dto/host/ssh_cert_dto.dart';
import '../../data/dto/host/ssh_info_dto.dart';
import '../../data/dto/host/ssh_log_dto.dart';
import '../../data/dto/host/terminal_capability_dto.dart';

abstract interface class HostRepository {
  Future<Map<String, dynamic>> getMonitorSetting();
  Future<void> updateMonitorSetting(String key, String value);
  Future<List<Map<String, dynamic>>> searchMonitor({
    String param,
    required DateTime startTime,
    required DateTime endTime,
  });
  Future<SshInfoDto> getSshInfo();
  Future<String> loadSshFile(String name);
  Future<void> updateSshFile(String key, String path, String value);
  Future<void> updateSsh(String key, String newValue);
  Future<bool> checkLocalSshConnection();
  Future<void> operateSsh(String operation);

  /// 清理监控数据。
  Future<void> cleanMonitor({String type = 'host'});

  /// 清理 SSH 登录日志。
  Future<void> cleanSshLogs();
  Future<PageResult<SshLogDto>> searchSshLogs(SshLogSearchReq req);
  Future<String> exportSshLogs(SshLogSearchReq req);

  Future<bool> testHostConnection(Map<String, dynamic> body);
  Future<List<SshCertDto>> searchSshCerts();

  Future<PageResult<RemoteHostDto>> searchRemoteHosts({
    int page,
    int pageSize,
    int groupId,
    String info,
  });
  Future<List<RemoteHostTreeDto>> getRemoteHostTree({String info});
  Future<void> createRemoteHost(Map<String, dynamic> body);
  Future<void> updateRemoteHost(Map<String, dynamic> body);
  Future<void> deleteRemoteHosts(List<int> ids);
  Future<bool> testRemoteHost(Map<String, dynamic> body);
  Future<bool> testRemoteHostById(int id);
  Future<void> createSshCert(SshCertOperateReq req);

  /// 同步面板中的 SSH 密钥。
  Future<void> syncSshCerts();
  Future<void> editSshCert(SshCertOperateReq req);

  Future<void> deleteSshCert(int id);
  Future<List<Map<String, dynamic>>> searchTerminalSessions();
  Future<void> closeTerminalSession(String id);
  Future<void> closeAllTerminalSessions();
  Future<CompleteDiskDto> getDisks();
  Future<void> mountDisk(DiskMountReq req);
  Future<void> partitionDisk(DiskPartitionReq req);
  Future<void> unmountDisk(String mountPoint);
  Future<DiagnosticsSummaryDto> getDiagnosticsSummary();

  Future<DiagnosticsSummaryDto> getCoreDiagnosticsSummary();

  Future<GoroutineSnapshotDto> getCoreGoroutineSnapshot();

  Future<List<int>> createCoreDiagnosticsProfile({
    required String type,
    required int duration,
  });
  Future<GoroutineSnapshotDto> getGoroutineSnapshot();
  Future<List<int>> createDiagnosticsProfile({
    required String type,
    required int duration,
  });
  Future<ComponentInfoDto> getComponentInfo(String name);

  Future<HostNetworkOverview> getHostNetworkOverview();
  Future<void> addHostNetworkAddress({
    required String interfaceName,
    required String address,
  });
  Future<void> deleteHostNetworkAddress({
    required String interfaceName,
    required String address,
  });
  Future<void> addHostNetworkRoute(HostNetworkRoute route);
  Future<void> deleteHostNetworkRoute(HostNetworkRoute route);
  Future<HostNetworkRouteCheck> checkHostNetworkRoute(HostNetworkRoute route);
  Future<List<HostNetworkRouteCheck>> checkHostNetworkRoutes(
    List<HostNetworkRoute> routes,
  );
  Future<List<String>> listHostUsers();
  Future<bool> getDiskDependencies();

  /// 1Panel 内部终端控制面能力（普通界面不使用）。
  Future<TerminalCapabilitiesDto> getTerminalCapabilities();

  /// 1Panel 内部终端会话吊销（普通界面不使用）。
  Future<void> revokeTerminalSessions({
    required String scope,
    String userId,
    String authSessionId,
  });
}
