import 'dart:typed_data';

import '../../data/dto/cronjob/cronjob_form_data_dto.dart';
import 'package:dio/dio.dart';

import '../../data/dto/common/page_result.dart';
import '../../data/dto/website/website_acme_account_dto.dart';
import '../../data/dto/website/website_create_metadata.dart';
import '../../data/dto/website/website_create_req.dart';
import '../../data/dto/website/website_config_file_dto.dart';
import '../../data/dto/website/website_detail_dto.dart';
import '../../data/dto/website/website_ssl_dto.dart';
import '../../data/dto/website/website_dir_dto.dart';
import '../../data/dto/website/website_index_config_dto.dart';
import '../../data/dto/website/website_limit_config_dto.dart';
import '../../data/dto/website/website_load_balance_dto.dart';
import '../../data/dto/website/website_log_dto.dart';
import '../../data/dto/website/website_proxy_dto.dart';
import '../../data/dto/website/website_auth_dto.dart';
import '../../data/dto/website/website_auth_req.dart';
import '../../data/dto/website/website_domain_req.dart';
import '../../data/dto/website/website_dto.dart';
import '../../data/dto/website/website_dns_record_dtos.dart';
import '../../data/dto/website/website_group_dto.dart';
import '../../data/dto/website/website_search_req.dart';
import '../../data/dto/website/website_template_dto.dart';
import '../../data/dto/website/website_leech_dto.dart';
import '../../data/dto/website/website_real_ip_dto.dart';
import '../../data/dto/website/website_cors_dto.dart';
import '../../data/dto/website/website_redirect_dto.dart';
import '../../data/dto/website/website_https_dto.dart';
import '../../data/dto/website/website_update_req.dart';
import '../../data/dto/website/website_resource_dto.dart';
import '../../data/dto/website/openresty_performance_dto.dart';
import '../../data/dto/website/openresty_status_dto.dart';
import '../../data/dto/website/ssl_manage_dtos.dart';

/// 网站管理数据仓库接口。
abstract interface class WebsiteRepository {
  /// 分页查询网站列表
  Future<PageResult<WebsiteDto>> searchWebsites(WebsiteSearchReq req);

  /// 切换网站收藏/置顶。
  Future<void> favoriteWebsite({required int id, required bool favorite});

  /// 保存网站全局排序。
  Future<void> updateWebsiteSort(List<int> ids);

  /// 查询 DNS 账号下的区域列表。
  Future<List<WebsiteDnsZoneDto>> listWebsiteDnsZones(int accountId);

  /// 查询 DNS 区域内的解析记录。
  Future<List<WebsiteDnsRecordDto>> searchWebsiteDnsRecords({
    required int accountId,
    required String zoneId,
    required String zoneName,
  });

  /// 新增 DNS 解析记录。
  Future<void> createWebsiteDnsRecord(WebsiteDnsRecordOperateReq req);

  /// 修改 DNS 解析记录。
  Future<void> updateWebsiteDnsRecord(WebsiteDnsRecordOperateReq req);

  /// 删除 DNS 解析记录。
  Future<void> deleteWebsiteDnsRecord(WebsiteDnsRecordDeleteReq req);

  /// 查询网站详情
  Future<WebsiteDetailDto> getWebsite(int id);
  Future<WebsiteSslDto> getWebsiteSsl(int websiteId);
  Future<List<WebsiteOptionDto>> getWebsiteOptions();

  /// 查询 OpenResty 模块列表。
  Future<Map<String, dynamic>> getOpenRestyModules();

  /// 新增、更新或删除 OpenResty 模块。
  Future<void> updateOpenRestyModule(Map<String, dynamic> data);

  /// 构建 OpenResty。
  Future<void> buildOpenResty({
    required String mirror,
    required String taskID,
    List<String> modules,
    bool force,
  });

  /// 查询默认 HTTPS 配置。
  Future<Map<String, dynamic>> getOpenRestyHttps();

  /// 启用或关闭默认 HTTPS。
  Future<void> updateOpenRestyHttps({
    required String operate,
    bool sslRejectHandshake,
  });

  /// 查询 OpenResty 运行状态。
  Future<OpenRestyStatusDto> getOpenRestyStatus();

  /// 获取 OpenResty 性能调整参数
  Future<List<OpenRestyPerformanceItemDto>> getOpenRestyPerformance();

  /// 更新 OpenResty 性能调整参数
  Future<void> updateOpenRestyPerformance(Map<String, String> params);

  /// 查询 OpenResty 主配置文件内容
  Future<WebsiteConfigFileDto> getOpenRestyConfig();

  /// 更新 OpenResty 主配置文件内容
  Future<void> updateOpenRestyConfig(String content);

  /// 查询网站分组
  Future<List<WebsiteGroupDto>> searchWebsiteGroups();

  /// 创建网站分组
  Future<void> createWebsiteGroup(WebsiteGroupDto group);

  /// 更新网站分组（含设为默认）
  Future<void> updateWebsiteGroup(WebsiteGroupDto group);

  /// 删除网站分组
  Future<void> deleteWebsiteGroup(int id);

  /// 查询创建网站所需元数据
  Future<WebsiteCreateMetadata> getCreateMetadata();

  /// 查询 ACME 账号
  Future<List<WebsiteAcmeAccountDto>> searchAcmeAccounts();

  /// 创建网站
  Future<void> createWebsite(WebsiteCreateReq req);

  /// 启动或停止网站
  Future<void> operateWebsite(int id, String operate);

  /// 删除网站
  Future<void> deleteWebsite(
    int id, {
    bool deleteApp,
    bool deleteBackup,
    bool forceDelete,
    bool deleteDB,
  });

  /// 批量启动/停止网站
  Future<void> batchOperateWebsites(List<int> ids, String operate);

  /// 批量修改网站分组
  Future<void> batchSetWebsiteGroup(List<int> ids, int groupId);

  /// 批量切换网站 PHP 版本。
  Future<List<WebsiteBatchPhpResultDto>> batchChangePhpVersion({
    required List<int> ids,
    required int runtimeId,
    bool createIndexFile,
  });

  /// 批量绑定已有证书
  Future<void> batchSetWebsiteHttps({
    required List<int> ids,
    required int sslId,
  });

  /// 迁移网站分组
  Future<void> changeWebsiteGroup(int group, int newGroup);

  /// 设为默认站点
  Future<void> setDefaultWebsite(int websiteId);

  /// 开启或关闭跨站访问
  Future<void> operateCrossSite(int websiteId, {required bool enable});

  /// 查询默认 HTML
  Future<Map<String, dynamic>> getDefaultHtml(String type);

  /// 更新默认 HTML
  Future<void> updateDefaultHtml({
    required String type,
    required String content,
    bool sync = true,
  });

  /// 查询代理缓存配置
  Future<Map<String, dynamic>> getProxyCache(int websiteId);

  /// 更新代理缓存配置
  Future<void> updateProxyCache(Map<String, dynamic> request);

  /// 清理代理缓存
  Future<void> clearProxyCache(int websiteId);

  /// 执行 Composer
  Future<void> execComposer(Map<String, dynamic> request);

  /// 查询网站域名列表
  Future<List<WebsiteDomainDto>> listDomains(int websiteId);

  /// 新增网站域名
  Future<void> addDomains(int websiteId, List<WebsiteDomainReq> domains);

  /// 更新域名 SSL 状态
  Future<void> updateDomainSsl(int domainId, bool ssl);

  /// 删除网站域名
  Future<void> deleteDomain(int domainId);

  /// 查询网站目录配置
  Future<WebsiteDirDto> getWebsiteDir(int websiteId);

  /// 更新运行目录并重载
  Future<void> updateWebsiteSiteDir(int websiteId, String siteDir);

  /// 更新网站运行用户/组权限
  Future<void> updateWebsiteDirPermission(
    int websiteId, {
    required String user,
    required String group,
  });

  /// 查询默认文档配置
  Future<WebsiteIndexConfigDto> getWebsiteIndexConfig(int websiteId);

  /// 更新默认文档列表
  Future<void> updateWebsiteIndexConfig(int websiteId, List<String> indexFiles);

  /// 查询流量限制配置
  Future<WebsiteLimitConfigDto> getWebsiteLimitConfig(int websiteId);

  /// 保存流量限制配置
  Future<void> updateWebsiteLimitConfig(
    int websiteId, {
    required bool enable,
    required int perServerLimit,
    required int perIpLimit,
    required int rateKb,
  });

  /// 查询反向代理配置列表
  Future<List<WebsiteProxyDto>> listWebsiteProxies(int websiteId);

  /// 创建/编辑反向代理配置
  Future<void> updateWebsiteProxy(Map<String, dynamic> payload);

  /// 删除反向代理配置
  Future<void> deleteWebsiteProxy(int websiteId, String name);

  /// 启用/停用反向代理配置
  Future<void> updateWebsiteProxyStatus(
    int websiteId,
    String name,
    String status,
  );

  /// 直接保存反向代理源文内容
  Future<void> updateWebsiteProxyFile(
    int websiteId,
    String name,
    String content,
  );

  /// 搜索网站模板。
  Future<PageResult<WebsiteTemplateDto>> searchTemplates({
    int page,
    int pageSize,
    String name,
    String type,
  });

  /// 查询模板详情。
  Future<WebsiteTemplateDto> getTemplate(int id);

  /// 创建模板。
  Future<void> createTemplate(WebsiteTemplateReq req);

  /// 更新模板。
  Future<void> updateTemplate(WebsiteTemplateReq req);

  /// 删除模板。
  Future<void> deleteTemplate(int id);

  /// 上传 ZIP 模板，返回 filePath 与 variables。
  Future<Map<String, dynamic>> uploadTemplateZip({
    required String fileName,
    required List<int> bytes,
  });

  /// 搜索模板输出。
  Future<PageResult<WebsiteTemplateOutputDto>> searchTemplateOutputs({
    int page,
    int pageSize,
    int templateID,
  });

  /// 生成模板输出。
  Future<void> createTemplateOutput({
    required int templateID,
    required String name,
    required Map<String, String> variableValues,
  });

  /// 删除模板输出。
  Future<void> deleteTemplateOutput(int id);

  /// 按变量值预览模板生成的 HTML。
  Future<String> previewTemplate({
    required int templateID,
    required Map<String, String> variableValues,
  });

  /// 查询模板输出详情。
  Future<WebsiteTemplateOutputDto> getTemplateOutput(int id);

  /// 创建网站前校验已安装应用。
  Future<List<WebsitePreInstallCheckDto>> checkWebsiteInstall(
    List<int> installIds,
  );

  /// 查询负载均衡上游列表。
  Future<List<WebsiteLoadBalanceDto>> listLoadBalances(int websiteId);

  /// 创建负载均衡上游。
  Future<void> createLoadBalance(WebsiteLoadBalanceReq req);

  /// 更新负载均衡上游。
  Future<void> updateLoadBalance(WebsiteLoadBalanceReq req);

  /// 删除负载均衡上游。
  Future<void> deleteLoadBalance(int websiteId, String name);
  Future<void> updateLoadBalanceFile({
    required int websiteId,
    required String name,
    required String content,
  });

  /// 查询网站密码访问配置 (全局)
  Future<WebsiteAuthDto> getWebsiteAuth(int websiteId);

  /// 查询网站路径密码访问列表
  Future<List<WebsitePathAuthItemDto>> listWebsitePathAuths(int websiteId);

  /// 更新网站密码访问配置 (全局: 创建、修改、删除、启用、禁用)
  Future<void> updateWebsiteAuth(WebsiteAuthUpdateReq req);

  /// 更新网站路径密码访问配置 (创建、修改、删除)
  Future<void> updateWebsitePathAuth(WebsitePathAuthUpdateReq req);

  /// 查询网站 OpenResty 配置文件内容
  Future<WebsiteConfigFileDto> getWebsiteConfig(int websiteId);

  /// 更新网站 Nginx 配置文件内容并重载
  Future<void> updateWebsiteConfig(int websiteId, String content);

  /// 更新隧道网站转发配置
  Future<void> updateStreamConfig({
    required int websiteId,
    required String streamPorts,
    required String name,
    required String algorithm,
    required bool udp,
    required List<dynamic> servers,
  });

  /// 更新网站基础信息
  Future<void> updateWebsite(WebsiteUpdateReq req);

  /// 读取网站访问/错误日志
  Future<WebsiteLogFileDto> searchWebsiteLog(
    int websiteId,
    WebsiteLogType type, {
    int page,
    int pageSize,
  });
  Future<WebsiteLogFileDto> readWebsiteLog(
    int websiteId,
    WebsiteLogType type, {
    int page = 1,
    int pageSize = 500,
  });

  /// 启用、禁用或清空网站日志
  Future<void> operateWebsiteLog(
    int websiteId, {
    required WebsiteLogType type,
    required String operate,
  });

  /// 查询网站防盗链配置
  Future<WebsiteLeechDto> getWebsiteLeech(int websiteId);

  /// 更新网站防盗链配置
  Future<void> updateWebsiteLeech(WebsiteLeechUpdateReq req);

  /// 查询网站真实 IP 配置
  Future<WebsiteRealIpDto> getWebsiteRealIp(int websiteId);

  /// 更新网站真实 IP 配置
  Future<void> updateWebsiteRealIp(WebsiteRealIpDto req);

  /// 查询网站跨域配置
  Future<WebsiteCorsDto> getWebsiteCors(int websiteId);

  /// 更新网站跨域配置
  Future<void> updateWebsiteCors(WebsiteCorsDto req);

  /// 获取伪静态内容
  Future<String> getRewriteContent(int websiteId, String name);

  /// 获取自定义伪静态模板列表
  Future<List<String>> getCustomRewriteTemplates();

  /// 更新伪静态配置
  Future<void> updateRewrite(int websiteId, String name, String content);

  /// 管理自定义伪静态模板
  Future<void> manageCustomRewrite({
    required String name,
    required String operate,
    String? content,
  });

  /// 获取网站重定向规则列表
  Future<List<WebsiteRedirectDto>> getWebsiteRedirects(int websiteId);

  /// 更新网站重定向规则（创建/编辑/开关/删除）
  Future<void> updateWebsiteRedirect(Map<String, dynamic> req);

  /// 保存重定向规则源文件
  Future<void> saveWebsiteRedirectFile(
    int websiteId,
    String name,
    String content,
  );

  /// 获取网站域名列表
  /// 获取网站 HTTPS 配置
  Future<WebsiteHttpsDto> getWebsiteHttps(int websiteId);

  /// 更新网站 HTTPS 配置
  Future<void> updateWebsiteHttps(int websiteId, Map<String, dynamic> req);

  // ===========================================================================
  // SSL 证书管理
  // ===========================================================================

  /// 搜索 SSL 证书
  Future<PageResult<SslManageDto>> searchSsl(Map<String, dynamic> req);

  /// 查询 SSL 证书详情
  Future<SslManageDto> getSsl(int id);

  /// 推送证书到从节点
  Future<void> pushSsl({required int id, required String nodes});

  /// 创建 SSL 证书，返回新证书 ID
  Future<int> createSsl(SslCreateReq req);

  /// 更新 SSL 证书
  Future<void> updateSsl(SslUpdateReq req);

  /// 删除 SSL 证书
  Future<void> deleteSsl(List<int> ids);

  /// 申请/续签 SSL 证书
  Future<void> obtainSsl(int id);

  /// 查询 SSL DNS 解析记录
  Future<List<SslResolveDto>> resolveSsl(int acmeId, int sslId);

  /// 上传 SSL 证书。
  ///
  /// [type] 为 `paste` 时需传 [certificate] 和 [privateKey]；
  /// [type] 为 `local` 时需传 [certificatePath] 和 [privateKeyPath]。
  Future<void> uploadSsl({
    required String type,
    String? certificate,
    String? privateKey,
    String? certificatePath,
    String? privateKeyPath,
    String? description,
    int? domainId,
    int? websiteSSLId,
  });

  /// 通过本地文件上传 SSL 证书（multipart）
  Future<void> uploadSslByFile({
    required String certificatePath,
    required String privateKeyPath,
    String? description,
    int? websiteSSLId,
  });

  /// 导入主节点 SSL 证书
  Future<void> importMasterSsl(Map<String, dynamic> data);

  /// 下载 SSL 证书
  Future<Response<dynamic>> downloadSsl(int id);

  // ===========================================================================
  // ACME 账号管理
  // ===========================================================================

  /// 搜索 ACME 账号（分页）
  Future<PageResult<WebsiteAcmeAccountDto>> searchAcmeAccountsPaged(
    Map<String, dynamic> req,
  );

  /// 创建 ACME 账号
  Future<void> createAcmeAccount(AcmeAccountCreateReq req);

  /// 更新 ACME 账号
  Future<void> updateAcmeAccount(Map<String, dynamic> req);

  /// 删除 ACME 账号
  Future<void> deleteAcmeAccount(int id);

  // ===========================================================================
  // DNS 账号管理
  // ===========================================================================

  /// 搜索 DNS 账号（分页）
  Future<PageResult<DnsAccountDto>> searchDnsAccounts(Map<String, dynamic> req);

  /// 创建 DNS 账号
  Future<void> createDnsAccount(DnsAccountCreateReq req);

  /// 更新 DNS 账号
  Future<void> updateDnsAccount(Map<String, dynamic> req);

  /// 删除 DNS 账号
  Future<void> deleteDnsAccount(int id);

  // ===========================================================================
  // 自签 CA 管理
  // ===========================================================================

  /// 搜索自签 CA（分页）
  Future<PageResult<CaDto>> searchCaAccounts(Map<String, dynamic> req);

  /// 查询自签 CA 详情
  Future<CaDto> getCaDetail(int id);

  /// 创建自签 CA
  Future<void> createCa(CaCreateReq req);
  Future<void> importCa({
    required String name,
    required String type,
    String certificate,
    String privateKey,
    String certificatePath,
    String privateKeyPath,
  });
  Future<void> uploadCa({required String fileName, required Uint8List bytes});

  /// 用 CA 签发证书
  Future<void> obtainCa(CaObtainReq req);

  /// 续签 CA 证书
  Future<void> renewCa(int sslId);

  /// 删除自签 CA
  Future<void> deleteCa(int id);

  /// 下载 CA 证书
  Future<Response<dynamic>> downloadCa(int id);

  /// 切换网站 PHP 版本（或切换为静态网站）。
  ///
  /// [runtimeID] 为 0 时表示切换为静态网站，其他值表示切换到对应的 PHP 运行环境。
  Future<void> switchPhpVersion(int websiteId, int runtimeId);

  /// 获取网站关联的资源列表。
  Future<List<WebsiteResourceDto>> getWebsiteResources(int websiteId);

  /// 获取可关联的数据库列表。
  Future<List<WebsiteDatabaseDto>> getWebsiteDatabases();

  /// 更换网站关联的数据库。
  Future<void> changeWebsiteDatabase(WebsiteChangeDatabaseReq req);
}
