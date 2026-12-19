/// 终端会话能力（1Panel v2.6.1 `/internal/terminal/capabilities`）。
class TerminalCapabilitiesDto {
  const TerminalCapabilitiesDto({this.apiKeyLeaseVersion = 0});

  factory TerminalCapabilitiesDto.fromJson(Map<String, dynamic> json) =>
      TerminalCapabilitiesDto(
        apiKeyLeaseVersion: json['apiKeyLeaseVersion'] is num
            ? (json['apiKeyLeaseVersion'] as num).toInt()
            : int.tryParse('${json['apiKeyLeaseVersion'] ?? ''}') ?? 0,
      );

  /// 面板要求的 API Key 租约版本；0 表示面板未返回该字段。
  final int apiKeyLeaseVersion;
}
