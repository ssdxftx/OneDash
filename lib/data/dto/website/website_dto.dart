/// 网站 DTO
class WebsiteDto {
  const WebsiteDto({
    required this.id,
    required this.primaryDomain,
    required this.status,
    required this.type,
    required this.protocol,
    required this.expireDate,
    required this.sslExpireDate,
    required this.remark,
    required this.createdAt,
    required this.updatedAt,
    required this.siteDir,
    required this.sitePath,
    required this.runtimeName,
    required this.websiteRuntimeType,
    required this.dbID,
    required this.dbType,
    this.streamPorts = '',
    this.algorithm = '',
    this.udp = false,
    this.servers = const [],
    this.proxy = '',
    this.proxyType = 'tcp',
    this.parentWebsiteId = 0,
    this.favorite = false,
    this.sortOrder = 0,
    this.sslDomainMismatch = false,
    this.alias = '',
    this.appInstallId = 0,
    this.runtimeId = 0,
    this.appName = '',
    this.webSiteGroupId = 0,
    this.ipv6 = false,
  });

  final int id;
  final String primaryDomain;
  final String status;
  final String type;
  final String protocol;
  final String expireDate;
  final String sslExpireDate;
  final String remark;
  final String createdAt;
  final String updatedAt;
  final String siteDir;
  final String sitePath;
  final String runtimeName;
  final String websiteRuntimeType;
  final int dbID;
  final String dbType;
  final String streamPorts;
  final String algorithm;
  final bool udp;
  final List<dynamic> servers;
  final String proxy;
  final String proxyType;
  final int parentWebsiteId;
  final bool favorite;
  final int sortOrder;
  final bool sslDomainMismatch;
  final String alias;
  final int appInstallId;
  final int runtimeId;
  final String appName;
  final int webSiteGroupId;
  final bool ipv6;

  factory WebsiteDto.fromJson(Map<String, dynamic> json) {
    return WebsiteDto(
      id: json['id'] as int? ?? 0,
      primaryDomain: json['primaryDomain'] as String? ?? '',
      status: json['status'] as String? ?? '',
      type: json['type'] as String? ?? '',
      protocol: json['protocol'] as String? ?? '',
      expireDate: json['expireDate'] as String? ?? '',
      sslExpireDate: json['sslExpireDate'] as String? ?? '',
      remark: json['remark'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      updatedAt: json['updatedAt'] as String? ?? '',
      siteDir: json['siteDir'] as String? ?? '',
      sitePath: json['sitePath'] as String? ?? '',
      runtimeName: json['runtimeName'] as String? ?? '',
      websiteRuntimeType: json['runtimeType'] as String? ?? '',
      dbID: json['dbID'] as int? ?? 0,
      dbType: json['dbType'] as String? ?? '',
      streamPorts: json['streamPorts'] as String? ?? '',
      algorithm: json['algorithm'] as String? ?? '',
      udp: json['udp'] as bool? ?? false,
      servers: json['servers'] as List? ?? const [],
      proxy: json['proxy'] as String? ?? '',
      proxyType: json['proxyType'] as String? ?? 'tcp',
      parentWebsiteId: (json['parentWebsiteID'] as num?)?.toInt() ?? 0,
      favorite: json['favorite'] as bool? ?? false,
      sortOrder: json['sortOrder'] as int? ?? 0,
      sslDomainMismatch: json['sslDomainMismatch'] as bool? ?? false,
      alias: json['alias'] as String? ?? '',
      appInstallId: (json['appInstallId'] as num?)?.toInt() ?? 0,
      runtimeId: (json['runtimeId'] as num?)?.toInt() ?? 0,
      appName: json['appName'] as String? ?? '',
      webSiteGroupId: (json['webSiteGroupId'] as num?)?.toInt() ?? 0,
      ipv6: json['IPV6'] as bool? ?? false,
    );
  }
}
