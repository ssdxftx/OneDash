/// 网站 DNS 解析区域（由第三方 DNS 账号提供）。
class WebsiteDnsZoneDto {
  const WebsiteDnsZoneDto({
    required this.id,
    required this.name,
    required this.commentLimit,
  });

  final String id;
  final String name;
  final int commentLimit;

  factory WebsiteDnsZoneDto.fromJson(Map<String, dynamic> json) {
    return WebsiteDnsZoneDto(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      commentLimit: json['commentLimit'] as int? ?? 0,
    );
  }
}

/// 网站 DNS 解析记录。
class WebsiteDnsRecordDto {
  const WebsiteDnsRecordDto({
    required this.id,
    required this.name,
    required this.type,
    required this.value,
    required this.ttl,
    required this.priority,
    required this.proxied,
    required this.remark,
    required this.line,
    required this.status,
    required this.alias,
    required this.setIdentifier,
    required this.readOnly,
    required this.deleteProtected,
  });

  final String id;
  final String name;
  final String type;
  final String value;
  final int ttl;
  final int priority;
  final bool proxied;
  final String remark;
  final String line;
  final String status;
  final String alias;
  final String setIdentifier;
  final bool readOnly;
  final bool deleteProtected;

  factory WebsiteDnsRecordDto.fromJson(Map<String, dynamic> json) {
    return WebsiteDnsRecordDto(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
      ttl: json['ttl'] as int? ?? -1,
      priority: json['priority'] as int? ?? -1,
      proxied: json['proxied'] as bool? ?? false,
      remark: json['remark']?.toString() ?? '',
      line: json['line']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      alias: json['alias']?.toString() ?? '',
      setIdentifier: json['setIdentifier']?.toString() ?? '',
      readOnly: json['readOnly'] as bool? ?? false,
      deleteProtected: json['deleteProtected'] as bool? ?? false,
    );
  }
}

/// DNS 记录新增/修改请求。
class WebsiteDnsRecordOperateReq {
  const WebsiteDnsRecordOperateReq({
    required this.accountId,
    required this.zoneId,
    required this.zoneName,
    required this.type,
    required this.value,
    this.id = '',
    this.name = '',
    this.ttl,
    this.priority,
    this.proxied = false,
    this.remark = '',
  });

  final int accountId;
  final String zoneId;
  final String zoneName;
  final String id;
  final String name;
  final String type;
  final String value;
  final int? ttl;
  final int? priority;
  final bool proxied;
  final String remark;

  Map<String, dynamic> toJson() {
    return {
      'accountId': accountId,
      'zoneId': zoneId,
      'zoneName': zoneName,
      if (id.isNotEmpty) 'id': id,
      if (name.isNotEmpty) 'name': name,
      'type': type,
      'value': value,
      if (ttl != null) 'ttl': ttl,
      if (priority != null) 'priority': priority,
      'proxied': proxied,
      if (remark.isNotEmpty) 'remark': remark,
    };
  }
}

/// DNS 记录删除请求。
class WebsiteDnsRecordDeleteReq {
  const WebsiteDnsRecordDeleteReq({
    required this.accountId,
    required this.zoneId,
    required this.zoneName,
    required this.id,
    this.name = '',
    this.type = '',
  });

  final int accountId;
  final String zoneId;
  final String zoneName;
  final String id;
  final String name;
  final String type;

  Map<String, dynamic> toJson() {
    return {
      'accountId': accountId,
      'zoneId': zoneId,
      'zoneName': zoneName,
      'id': id,
      if (name.isNotEmpty) 'name': name,
      if (type.isNotEmpty) 'type': type,
    };
  }
}

/// 批量切换 PHP 版本后单个网站的执行结果。
class WebsiteBatchPhpResultDto {
  const WebsiteBatchPhpResultDto({
    required this.id,
    required this.domain,
    required this.status,
    required this.message,
  });

  final int id;
  final String domain;
  final String status;
  final String message;

  factory WebsiteBatchPhpResultDto.fromJson(Map<String, dynamic> json) {
    return WebsiteBatchPhpResultDto(
      id: json['id'] as int? ?? 0,
      domain: json['domain']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
    );
  }
}
