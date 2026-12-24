// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get app_title => 'OneDash';

  @override
  String get common_delete => '删除';

  @override
  String get common_systemDefault => '跟随系统';

  @override
  String get common_saved => '保存成功';

  @override
  String get common_retry => '重试';

  @override
  String get common_search => '搜索';

  @override
  String get common_yes => '是';

  @override
  String get common_no => '否';

  @override
  String get format_relativeUnknown => '未知';

  @override
  String get format_relativeSoon => '即将';

  @override
  String get format_relativeJustNow => '刚刚';

  @override
  String format_relativeMinutesLater(int n) {
    return '$n 分钟后';
  }

  @override
  String format_relativeHoursLater(int n) {
    return '$n 小时后';
  }

  @override
  String format_relativeDaysLater(int n) {
    return '$n 天后';
  }

  @override
  String format_relativeMinutesAgo(int n) {
    return '$n 分钟前';
  }

  @override
  String format_relativeHoursAgo(int n) {
    return '$n 小时前';
  }

  @override
  String format_relativeDaysAgo(int n) {
    return '$n 天前';
  }

  @override
  String get format_timeAgoPrefixBackup => '备份于 ';

  @override
  String get terminal_disconnected => '已断开';

  @override
  String get terminal_connecting => '连接中';

  @override
  String get nav_overview => '概览';

  @override
  String get nav_websites => '网站';

  @override
  String get nav_files => '文件';

  @override
  String get nav_containers => 'Docker';

  @override
  String get nav_more => '更多';

  @override
  String get nav_network => '网络';

  @override
  String get dashboard_system => '系统';

  @override
  String get dashboard_kernel => '内核';

  @override
  String get dashboard_cpuCores => '核心';

  @override
  String get dashboard_uptime => '运行时长';

  @override
  String get dashboard_load => '负载';

  @override
  String get dashboard_processes => '进程数';

  @override
  String get dashboard_arch => '架构';

  @override
  String get dashboard_memory => '内存';

  @override
  String get dashboard_disk => '磁盘';

  @override
  String get dashboard_download => '下载';

  @override
  String get dashboard_upload => '上传';

  @override
  String dashboard_uptimeMinutes(int minutes) {
    return '$minutes分钟';
  }

  @override
  String dashboard_uptimeHoursMinutes(int hours, int minutes) {
    return '$hours小时 $minutes分钟';
  }

  @override
  String dashboard_uptimeDaysHours(int days, int hours) {
    return '$days天 $hours小时';
  }

  @override
  String get files_sortName => '名称';

  @override
  String get files_sortSize => '大小';

  @override
  String get files_sortModifiedTime => '修改时间';

  @override
  String get files_homeDirectory => '主目录';

  @override
  String get files_rootDirectory => '根目录';

  @override
  String get files_actionPreviewImage => '预览图片';

  @override
  String get files_actionDecompress => '解压';

  @override
  String get process_serverMissing => '服务器不存在';

  @override
  String get process_stopTitle => '停止进程';

  @override
  String process_stopContent(int pid) {
    return '确认停止 PID $pid？';
  }

  @override
  String get process_stopAction => '停止';

  @override
  String get more_appStoreSubtitle => '管理已安装应用、升级与应用设置';

  @override
  String get servers_host => '主机地址';

  @override
  String get servers_online => '在线';

  @override
  String get settings_title => '设置';

  @override
  String get settings_appearance_modeLight => '浅色';

  @override
  String get settings_appearance_modeDark => '暗色';

  @override
  String get firewall_panelPort => '面板端口';

  @override
  String get firewall_portChanged => '端口已更新';

  @override
  String get firewall_newPort => '新端口';

  @override
  String get firewall_title => '防火墙';

  @override
  String get firewall_port => '端口';

  @override
  String get firewall_portPlaceholder => '80、8080-8090 或 80,443';

  @override
  String get firewall_strategy => '策略';

  @override
  String get firewall_ipAddress => 'IP 地址';

  @override
  String get firewall_ipAddressPlaceholder => '192.168.1.100 或 10.0.0.0/8';

  @override
  String get firewall_protocolLabel => '协议';

  @override
  String get firewall_descriptionLabel => '描述';

  @override
  String get panelSettings_alerts => '告警通知';

  @override
  String get panelSettings_basicInfo => '基本信息';

  @override
  String get panelSettings_defaultAccessAddress => '默认访问地址';

  @override
  String get panelSettings_notSet => '未设置';

  @override
  String get panelSettings_defaultAccessAddressPlaceholder => '请输入默认访问地址';

  @override
  String get panelSettings_panelUsername => '面板用户名';

  @override
  String get panelSettings_apiKeyManagement => '独立 API Key';

  @override
  String get panelSettings_apiKeyManagementHint => '创建、查看和管理独立 API Key';

  @override
  String get panelSettings_apiKeyCreate => '新建 API Key';

  @override
  String get panelSettings_apiKeyName => '名称';

  @override
  String get panelSettings_apiKeyDescription => '描述';

  @override
  String get panelSettings_apiKeyIpWhiteList => 'IP 白名单';

  @override
  String get panelSettings_apiKeyTrustedProxies => '可信代理';

  @override
  String get panelSettings_apiKeyValidity => '时间戳有效期（分钟）';

  @override
  String get panelSettings_apiKeyAllowAppBinding => '允许应用绑定';

  @override
  String get panelSettings_apiKeyReveal => '显示密钥';

  @override
  String get panelSettings_apiKeyEnable => '启用';

  @override
  String get panelSettings_apiKeyDisable => '停用';

  @override
  String get panelSettings_apiKeyRevoke => '吊销';

  @override
  String get panelSettings_apiKeyDelete => '删除';

  @override
  String get panelSettings_apiKeyEmpty => '暂无独立 API Key';

  @override
  String get panelSettings_apiKeyCreated => 'API Key 已创建并复制';

  @override
  String get panelSettings_apiKeyRevokeConfirm => '吊销后无法恢复，确定继续？';

  @override
  String get panelSettings_apiKeyDeleteConfirm => '删除后无法恢复，确定继续？';

  @override
  String get panelSettings_apiKeyExpires => '过期时间';

  @override
  String get panelSettings_panelLogin => '面板登录';

  @override
  String get panelSettings_panelLoggedIn => '已登录，可管理密码、MFA、Passkey 和 API Key';

  @override
  String get panelSettings_panelNotLoggedIn =>
      '未登录，密码、MFA、Passkey 和 API Key 管理需要面板会话';

  @override
  String get panelSettings_username => '用户名';

  @override
  String get panelSettings_password => '密码';

  @override
  String get panelSettings_login => '登录';

  @override
  String get panelSettings_loginRequired => '该操作需要先登录面板';

  @override
  String get panelSettings_captcha => '验证码';

  @override
  String get panelSettings_logout => '退出登录';

  @override
  String get panelSettings_panelLoginPassword => '面板登录密码';

  @override
  String get panelSettings_changePanelLoginPassword => '修改面板登录密码';

  @override
  String get panelSettings_displaySettingsWebOnly => '显示设置（仅影响 Web 界面）';

  @override
  String get panelSettings_theme => '主题';

  @override
  String get panelSettings_themeLight => '浅色';

  @override
  String get panelSettings_themeDark => '深色';

  @override
  String get panelSettings_language => '语言';

  @override
  String get panelSettings_languageZh => '中文';

  @override
  String get panelSettings_languageZhHant => '繁體中文';

  @override
  String get panelSettings_languageJa => '日本語';

  @override
  String get panelSettings_languageMs => 'Bahasa Melayu';

  @override
  String get panelSettings_languagePtBr => 'Português (Brasil)';

  @override
  String get panelSettings_tabNavigation => '标签页导航';

  @override
  String get panelSettings_tabNavigationSubtitle => '在顶栏显示页面标签';

  @override
  String get panelSettings_securitySettings => '安全设置';

  @override
  String get panelSettings_sessionTimeout => '会话超时';

  @override
  String get panelSettings_neverTimeout => '永不超时';

  @override
  String panelSettings_secondsValue(String seconds) {
    return '$seconds 秒';
  }

  @override
  String get panelSettings_sessionTimeoutPlaceholder => '0 = 永不超时';

  @override
  String get panelSettings_sessionTimeoutDescription =>
      '设置面板登录会话的超时时间（秒）。设为 0 表示永不超时。';

  @override
  String get panelSettings_advancedSettings => '高级设置';

  @override
  String get panelSettings_apiInterface => 'API 接口';

  @override
  String get panelSettings_webPanelRequired => '请在 1Panel 网页面板中操作';

  @override
  String get panelSettings_localApiKey => '此 App 保存的连接密钥';

  @override
  String get panelSettings_enabled => '已启用';

  @override
  String get panelSettings_disabled => '未启用';

  @override
  String get panelSettings_settingUpdated => '设置已更新';

  @override
  String get panelSettings_updateFailed => '更新失败';

  @override
  String get panelSettings_panelPort => '面板端口';

  @override
  String get panelSettings_securityEntrance => '安全入口';

  @override
  String get panelSettings_bindDomain => '绑定域名';

  @override
  String get panelSettings_operationFailed => '操作失败';

  @override
  String get panelSettings_alertList => '告警列表';

  @override
  String get panelSettings_alertLogs => '告警日志';

  @override
  String get panelSettings_noAlertRules => '暂无告警规则';

  @override
  String get alerts_metaTypeLabel => '类型：';

  @override
  String alerts_metaType(String type) {
    return '类型：$type';
  }

  @override
  String get alerts_metaMethodLabel => '方式：';

  @override
  String alerts_metaMethod(String method) {
    return '方式：$method';
  }

  @override
  String get panelSettings_deleted => '已删除';

  @override
  String get panelSettings_deleteFailed => '删除失败';

  @override
  String get panelSettings_logsCleared => '日志已清空';

  @override
  String get panelSettings_clearFailed => '清空失败';

  @override
  String get panelSettings_clearLogs => '清空日志';

  @override
  String get panelSettings_noLogs => '暂无日志';

  @override
  String get panelSettings_notificationMethods => '通知方式';

  @override
  String get panelSettings_emailNotification => '邮件通知';

  @override
  String get panelSettings_smtpSubtitle => '配置 SMTP 邮件发送';

  @override
  String get panelSettings_webhookSubtitle => '配置 Webhook';

  @override
  String get panelSettings_weCom => '企业微信';

  @override
  String get panelSettings_dingTalk => '钉钉';

  @override
  String get panelSettings_feishu => '飞书';

  @override
  String get panelSettings_type => '类型';

  @override
  String get panelSettings_credentials => '身份凭证';

  @override
  String get cronjobs_title => '计划任务';

  @override
  String get cronjobs_enable => '启用';

  @override
  String get cronjobs_disable => '禁用';

  @override
  String get cronjobs_runOnce => '立即执行';

  @override
  String cronjobs_everyMinutes(String n) {
    return '每隔 $n 分钟';
  }

  @override
  String cronjobs_everySeconds(String n) {
    return '每隔 $n 秒';
  }

  @override
  String cronjobs_everyHourAtMinute(String minute) {
    return '每小时第 $minute 分钟';
  }

  @override
  String cronjobs_dailyAt(String time) {
    return '每天 $time';
  }

  @override
  String cronjobs_everyHours(String n) {
    return '每隔 $n 小时';
  }

  @override
  String cronjobs_weeklyAt(String weekday, String time) {
    return '每$weekday $time';
  }

  @override
  String cronjobs_monthlyAt(String day, String time) {
    return '每月 $day 日 $time';
  }

  @override
  String cronjobs_everyDaysAt(String n, String time) {
    return '每隔 $n 天 $time';
  }

  @override
  String get cronjobs_weekdaySun => '周日';

  @override
  String get cronjobs_weekdayMon => '周一';

  @override
  String get cronjobs_weekdayTue => '周二';

  @override
  String get cronjobs_weekdayWed => '周三';

  @override
  String get cronjobs_weekdayThu => '周四';

  @override
  String get cronjobs_weekdayFri => '周五';

  @override
  String get cronjobs_weekdaySat => '周六';

  @override
  String cronjobs_weekdayFallback(String day) {
    return '周$day';
  }

  @override
  String get appStore_installed => '已安装';

  @override
  String get appStore_appKey => '应用标识';

  @override
  String get websites_basicConfig => '基本配置';

  @override
  String get websites_alias => '代号';

  @override
  String get websites_runtime => '运行环境';

  @override
  String get websites_proxySettings => '反向代理设置';

  @override
  String get websites_website => '网站';

  @override
  String get websites_sslCertificate => 'SSL 证书';

  @override
  String get websites_noReverseProxy => '暂无反向代理';

  @override
  String get websites_websiteAlias => '网站代号';

  @override
  String get websites_rootDirectory => '根目录';

  @override
  String get websites_domains => '域名';

  @override
  String get websites_remark => '备注';

  @override
  String get websites_optional => '选填';

  @override
  String get websites_domain => '域名';

  @override
  String get websites_removeDomain => '移除域名';

  @override
  String get websites_noDomains => '暂无域名';

  @override
  String get websites_siteDirectory => '网站目录';

  @override
  String get websites_deleteReverseProxy => '删除反向代理';

  @override
  String get websites_targetAddress => '目标地址';

  @override
  String get websites_logs => '日志';

  @override
  String get websites_configFile => '配置文件';

  @override
  String get websites_accessLog => '访问日志';

  @override
  String get websites_errorLog => '错误日志';

  @override
  String get websites_path => '路径';

  @override
  String get containers_privilegedMode => '特权模式';

  @override
  String get containers_hostname => '主机名';

  @override
  String get containers_mountedVolumes => '挂载卷';

  @override
  String get containers_workingDir => '工作目录';

  @override
  String get containers_command => '命令';

  @override
  String get containers_entrypoint => '入口';

  @override
  String get containers_envVars => '环境变量';

  @override
  String get containers_restartPolicy => '重启策略';

  @override
  String get containers_start => '启动';

  @override
  String get containers_stop => '停止';

  @override
  String get containers_restart => '重启';

  @override
  String get containers_running => '运行中';

  @override
  String get containers_stopped => '已停止';

  @override
  String get containers_compose => '编排';

  @override
  String get containers_logs => '日志';

  @override
  String get containers_all => '全部';

  @override
  String get containers_terminal => '终端';

  @override
  String get containers_images => '镜像';

  @override
  String get containers_pause => '暂停';

  @override
  String get containers_memory => '内存';

  @override
  String get databases_changePassword => '改密';

  @override
  String get databases_changePasswordSubtitle => '修改数据库密码';

  @override
  String get databases_address => '地址';

  @override
  String get databases_port => '端口';

  @override
  String get databases_username => '用户名';

  @override
  String get databases_password => '密码';

  @override
  String get databases_remoteAccess => '远程访问';

  @override
  String get databases_enabled => '已开启';

  @override
  String get databases_disabled => '已关闭';

  @override
  String get databases_deleteDatabase => '删除数据库';

  @override
  String get databases_passwordChanged => '密码修改成功';

  @override
  String get databases_newPassword => '新密码';

  @override
  String get common_notAvailable => '未获取';

  @override
  String get common_empty_title => '这里还没有内容';

  @override
  String get common_empty_message => '暂无数据可显示。';

  @override
  String get error_details => '详情';

  @override
  String get error_auth_title => 'API Key 无效';

  @override
  String get error_auth_message => 'API Key 无效或已过期，请在 1Panel 面板设置中重新生成。';

  @override
  String get error_network_title => '无法连接到面板';

  @override
  String get error_network_message => '请检查网络与面板地址后重试。';

  @override
  String get error_cert_title => '证书不受信任';

  @override
  String get error_cert_message => '面板使用了自签名证书。若你信任该主机，可在服务器设置中允许。';

  @override
  String get error_server_title => '面板内部错误';

  @override
  String error_server_message(int statusCode) {
    return '面板返回 HTTP $statusCode。';
  }

  @override
  String get error_server_missing_message => '当前服务器已不存在，请切换服务器或重新添加。';

  @override
  String get error_not_found_title => '当前版本不支持';

  @override
  String get error_not_found_message => '该面板版本未提供此接口，入口已自动隐藏。';

  @override
  String get error_request_title => '请求被拒绝';

  @override
  String get error_business_title => '操作失败';

  @override
  String get error_format_title => '数据格式不兼容';

  @override
  String get error_format_message => '面板响应格式与应用版本不兼容。';

  @override
  String get error_unknown_title => '出现了一点问题';

  @override
  String get error_unknown_message => '请重试；若持续出现，请查看面板日志。';

  @override
  String get servers_backToList => '返回面板列表';

  @override
  String get servers_websites => '网站';

  @override
  String get servers_databases => '数据库';

  @override
  String get servers_apps => '应用';

  @override
  String get servers_tasks => '任务';

  @override
  String get servers_title => '面板';

  @override
  String get servers_empty_title => '还没有连接任何面板';

  @override
  String get servers_empty_message => '在 1Panel 的「面板设置 → API 接口」中生成密钥。';

  @override
  String get servers_add => '添加面板';

  @override
  String get servers_current => '当前';

  @override
  String get servers_offline => '离线';

  @override
  String get servers_neverConnected => '从未连接';

  @override
  String get servers_sessionActive => '本次会话';

  @override
  String servers_last_seen(String time) {
    return '最后连接 $time';
  }

  @override
  String get servers_delete => '删除面板';

  @override
  String get servers_delete_message => '仅从本机移除该面板，不会影响面板本身。';

  @override
  String get server_edit_add_title => '添加面板';

  @override
  String get server_edit_edit_title => '编辑面板';

  @override
  String get server_edit_address => '地址';

  @override
  String get server_edit_name => '名称';

  @override
  String get server_edit_name_hint => '我的服务器';

  @override
  String get server_edit_host => '主机';

  @override
  String get server_edit_port => '端口';

  @override
  String get server_edit_https => 'HTTPS';

  @override
  String get server_edit_api_key => 'API 密钥';

  @override
  String get server_edit_api_key_hint => '粘贴 1Panel 生成的密钥';

  @override
  String get server_edit_allow_insecure => '允许自签名证书';

  @override
  String get server_edit_allow_insecure_hint => '仅对该主机生效，将跳过证书校验。';

  @override
  String get server_edit_test => '测试连接';

  @override
  String get server_edit_save => '保存并进入';

  @override
  String get server_edit_diag_network => '网络可达';

  @override
  String get server_edit_diag_tls => '证书信任';

  @override
  String get server_edit_diag_auth => '鉴权通过';

  @override
  String get server_edit_diag_capability => '端点能力';

  @override
  String get server_edit_host_hint => '例如 192.168.1.10';

  @override
  String get server_edit_key_guide => '1Panel → 面板设置 → API 接口 → 生成密钥';

  @override
  String get dashboard_health => '健康分';

  @override
  String get dashboard_health_excellent => '优';

  @override
  String get dashboard_health_good => '良';

  @override
  String get dashboard_health_fair => '一般';

  @override
  String get dashboard_health_poor => '差';

  @override
  String get dashboard_cpu => 'CPU';

  @override
  String get dashboard_network => '网络';

  @override
  String get dashboard_system_info => '系统信息';

  @override
  String get dashboard_sites_containers => '网站与容器';

  @override
  String get dashboard_quick_actions => '快捷操作';

  @override
  String get dashboard_clear_cache => '清理缓存';

  @override
  String get dashboard_view_logs => '查看日志';

  @override
  String get dashboard_terminal => '终端';

  @override
  String get dashboard_firewall => '防火墙';

  @override
  String dashboard_cores(int count) {
    return '$count 核';
  }

  @override
  String dashboard_used_of(String used, String total) {
    return '$used / $total';
  }

  @override
  String get dashboard_offline_banner => '连接中断，正在重试';

  @override
  String get files_empty_title => '这个文件夹是空的';

  @override
  String get files_empty_message => '上传文件或新建文件夹开始使用。';

  @override
  String get files_upload => '上传';

  @override
  String get files_new_folder => '新建文件夹';

  @override
  String get files_new_file => '新建文件';

  @override
  String get files_download => '下载';

  @override
  String get files_delete => '删除';

  @override
  String get files_rename => '重命名';

  @override
  String get files_compress => '压缩';

  @override
  String get files_preview => '预览';

  @override
  String get files_directoryTree => '目录树';

  @override
  String get files_remark => '备注';

  @override
  String get files_remarkSaved => '备注已保存';

  @override
  String get files_shareQr => '分享二维码';

  @override
  String get files_mounts => '系统挂载点';

  @override
  String get files_mountPoint => '挂载点';

  @override
  String get files_share => '分享';

  @override
  String get files_sort => '排序';

  @override
  String get files_parent => '上一级';

  @override
  String get websites_title => '网站';

  @override
  String get websites_empty_title => '还没有网站';

  @override
  String get websites_empty_message => '创建一个静态网站或反向代理来开始。';

  @override
  String get websites_create => '创建网站';

  @override
  String get websites_all => '全部';

  @override
  String get websites_running => '运行中';

  @override
  String get websites_stopped => '已停止';

  @override
  String get websites_static => '静态';

  @override
  String get websites_proxy => '反向代理';

  @override
  String get websites_deployment => '应用';

  @override
  String get websites_subsite => '子站';

  @override
  String get websites_php => 'PHP';

  @override
  String websites_expire_days(int days) {
    return '剩余 $days 天';
  }

  @override
  String websites_expired_days(int days) {
    return '已过期 $days 天';
  }

  @override
  String get websites_expire_today => '今天到期';

  @override
  String get containers_title => '容器';

  @override
  String get containers_empty_title => '还没有容器';

  @override
  String get containers_empty_message => '面板上创建的容器会显示在这里。';

  @override
  String get containers_abnormal => '异常';

  @override
  String get containers_config => '配置';

  @override
  String get more_title => '更多';

  @override
  String get more_group_apps => '应用与服务';

  @override
  String get more_group_web => 'Web 服务';

  @override
  String get more_group_ops => '运维';

  @override
  String get more_group_system => '系统';

  @override
  String get more_app_store => '应用商店';

  @override
  String get more_installed_apps => '已安装应用';

  @override
  String get more_databases => '数据库';

  @override
  String get more_cronjobs => '计划任务';

  @override
  String get more_firewall => '防火墙';

  @override
  String get more_logs => '日志中心';

  @override
  String get more_terminal => '终端';

  @override
  String get more_panel_settings => '面板设置';

  @override
  String get more_app_settings => '应用设置';

  @override
  String get more_process => '进程';

  @override
  String get more_backups => '备份';

  @override
  String get more_logsSubtitle => '操作、登录与任务日志';

  @override
  String get more_processSubtitle => '查看资源占用并结束进程';

  @override
  String get more_backupsSubtitle => '备份计划、备份账号与恢复';

  @override
  String get more_firewallSubtitle => '端口放行与 IP 规则';

  @override
  String get more_supervisorSubtitle => '进程守护与自启管理';

  @override
  String get more_toolboxSubtitle => '常用运维工具集合';

  @override
  String get more_runtimes => '运行环境';

  @override
  String get settings_appearance => '外观';

  @override
  String get settings_theme_mode => '主题模式';

  @override
  String get settings_accent => '强调色';

  @override
  String get settings_dynamic_color => '动态取色';

  @override
  String get settings_dynamic_color_hint => '使用 Android 12+ 壁纸取色';

  @override
  String get settings_oled => 'OLED 纯黑';

  @override
  String get settings_oled_hint => '仅在深色主题生效';

  @override
  String get settings_accent_forest => '森林绿';

  @override
  String get settings_accent_ocean => '海洋蓝';

  @override
  String get settings_accent_indigo => '靛蓝';

  @override
  String get settings_accent_violet => '紫罗兰';

  @override
  String get settings_accent_rose => '玫瑰红';

  @override
  String get settings_accent_amber => '琥珀';

  @override
  String get settings_accent_teal => '青碧';

  @override
  String get settings_accent_graphite => '石墨';

  @override
  String get settings_text_scale => '字号缩放';

  @override
  String get settings_interaction => '交互';

  @override
  String get settings_haptics => '触觉反馈';

  @override
  String get settings_list_animations => '列表动画';

  @override
  String get settings_appLanguage => '应用语言';

  @override
  String get settings_appLanguageZh => '简体中文';

  @override
  String get settings_appLanguageEn => 'English';

  @override
  String get settings_about => '关于';

  @override
  String get settings_version => '版本';

  @override
  String get settings_licenses => '开源许可';

  @override
  String get settings_privacy => '隐私';

  @override
  String get settings_security => '安全';

  @override
  String get settings_secure_screen => '禁止截屏';

  @override
  String get settings_network => '网络';

  @override
  String get settings_request_timeout => '请求超时';

  @override
  String settings_request_timeout_seconds(int seconds) {
    return '$seconds 秒';
  }

  @override
  String get settings_request_timeout_invalid => '请输入 5 到 300 秒之间的超时时间。';

  @override
  String get settings_custom_headers => '自定义请求头';

  @override
  String get settings_custom_headers_empty => '未设置';

  @override
  String settings_custom_headers_count(int count) {
    return '$count 个请求头';
  }

  @override
  String get settings_custom_headers_hint =>
      '字符串键值组成的 JSON 对象，例如 X-Example: value';

  @override
  String get settings_custom_headers_invalid => '请输入由字符串键值组成的 JSON 对象。';

  @override
  String get action_retry => '重试';

  @override
  String get action_edit => '编辑';

  @override
  String get action_delete => '删除';

  @override
  String get action_cancel => '取消';

  @override
  String get action_confirm => '确认';

  @override
  String get action_save => '保存';

  @override
  String get action_close => '关闭';

  @override
  String get action_search => '搜索';

  @override
  String get action_refresh => '刷新';

  @override
  String get action_copy => '复制';

  @override
  String get action_more => '更多';

  @override
  String get action_create => '创建';

  @override
  String get action_done => '完成';

  @override
  String get state_empty => '暂无数据';

  @override
  String get terminal_title => '终端';

  @override
  String get terminal_connected => '已连接';

  @override
  String get terminal_disconnect_confirm => '断开当前会话？';

  @override
  String get logs_title => '日志';

  @override
  String get logs_operation => '操作';

  @override
  String get logs_login => '登录';

  @override
  String get logs_ssh => 'SSH';

  @override
  String get logs_task => '任务';

  @override
  String get apps_title => '应用商店';

  @override
  String get apps_search_hint => '搜索应用';

  @override
  String get apps_emptyTitle => '未找到应用';

  @override
  String get apps_emptyMessage => '换个关键词，或先同步应用列表。';

  @override
  String get apps_installedEmptyTitle => '未安装应用';

  @override
  String get apps_installedEmptyMessage => '从应用商店安装后，应用会显示在这里。';

  @override
  String get apps_install => '安装';

  @override
  String get apps_installed => '已安装';

  @override
  String get apps_update_available => '可更新';

  @override
  String get databases_title => '数据库';

  @override
  String get databases_empty_title => '还没有数据库';

  @override
  String get databases_empty_message => '创建数据库后在这里管理。';

  @override
  String get cronjobs_empty_title => '还没有计划任务';

  @override
  String get cronjobs_empty_message => '创建任务按周期执行脚本。';

  @override
  String get firewall_status => '防火墙状态';

  @override
  String get firewall_ports => '端口规则';

  @override
  String get firewall_ips => 'IP 规则';

  @override
  String get firewall_add_rule => '添加规则';

  @override
  String get firewall_allow => '允许';

  @override
  String get firewall_deny => '拒绝';

  @override
  String get backups_title => '备份';

  @override
  String get backups_empty_title => '还没有备份';

  @override
  String get backups_recordUntitled => '未命名备份';

  @override
  String get backups_empty_message => '配置备份账号来保护你的数据。';

  @override
  String get panel_settings_title => '面板设置';

  @override
  String get panel_settings_base => '基础';

  @override
  String get gallery_title => '组件画廊';

  @override
  String get common_show => '显示';

  @override
  String get common_hide => '隐藏';

  @override
  String common_copiedLabel(String label) {
    return '$label 已复制';
  }

  @override
  String get websites_addDomain => '添加域名';

  @override
  String get websites_addDomainAction => '添加';

  @override
  String get websites_domainAdded => '已添加';

  @override
  String get websites_removeDomainMessage => '删除后该域名将不再指向此网站。';

  @override
  String get websites_domainDeleted => '已删除';

  @override
  String get websites_noSslCertificate => '未配置 SSL 证书';

  @override
  String get websites_bindExistingCertificate => '绑定已有证书';

  @override
  String get websites_changeCertificate => '更换/绑定证书';

  @override
  String get websites_noReverseProxyHint => '在面板中为网站添加反向代理规则后会显示在这里。';

  @override
  String websites_deleteProxyMessage(String name, String match) {
    return '将删除规则 $name（$match）。';
  }

  @override
  String get backups_tabApps => '应用';

  @override
  String get backups_tabDatabases => '数据库';

  @override
  String get backups_tabWebsites => '网站';

  @override
  String get backups_tabDirectories => '目录';

  @override
  String get backups_downloadUrl => '获取下载地址';

  @override
  String get backups_restoreThis => '恢复此备份';

  @override
  String get backups_restoreTitle => '恢复备份';

  @override
  String get backups_resourceName => '资源名称';

  @override
  String get backups_appNameHint => '应用名称';

  @override
  String get backups_databaseInstanceHint => '数据库实例名称';

  @override
  String get backups_detailName => '详情名称';

  @override
  String get backups_appDetailHint => '应用详情名称';

  @override
  String get backups_databaseNameHint => '数据库名称';

  @override
  String get backups_databaseType => '数据库类型';

  @override
  String get backups_restoreSecret => '恢复密钥';

  @override
  String get backups_confirmRestore => '确认恢复';

  @override
  String get backups_restoreParamsRequired => '请填写完整恢复参数';

  @override
  String get backups_restoreSubmitted => '恢复任务已提交';

  @override
  String get server_edit_validation_host_required => '请输入主机地址';

  @override
  String get server_edit_validation_host_protocol => '只填写主机名或 IP，不要包含协议';

  @override
  String get server_edit_validation_host_space => '主机地址不能包含空格';

  @override
  String get server_edit_validation_port_range => '端口需在 1-65535 之间';

  @override
  String get server_edit_validation_key_length => 'API Key 长度至少 16 位';

  @override
  String get server_edit_validation_key_space => 'API Key 不能包含空格';

  @override
  String get server_edit_not_found => '服务器不存在';

  @override
  String get server_edit_self_signed_allowed => '自签名证书已允许';

  @override
  String server_edit_clock_drift(int seconds) {
    return '设备时间与面板相差 $seconds 秒';
  }

  @override
  String get files_nameHint => '名称';

  @override
  String get files_archiveName => '压缩包名称';

  @override
  String get files_extractTitle => '解压文件';

  @override
  String files_extractMessage(String name) {
    return '将 $name 解压到当前目录。';
  }

  @override
  String get files_extractToCurrent => '解压到当前目录';

  @override
  String get files_imageTooLarge => '图片超过 30MB，请下载后查看';

  @override
  String get files_downloadTooLarge => '文件超过 50MB，请使用网页版下载';

  @override
  String get files_downloadReady => '文件已准备好，可在分享面板中保存或分享';

  @override
  String files_savedTo(String path) {
    return '已保存到 $path';
  }

  @override
  String files_itemCount(int count) {
    return '$count 项';
  }

  @override
  String get databases_deleteMessage => '该数据库将被永久删除。';

  @override
  String databases_deleteRelatedMessage(int count) {
    return '检测到 $count 个关联资源。删除数据库会同时影响它们。';
  }

  @override
  String get common_running => '运行中';

  @override
  String get common_stopped => '已停止';

  @override
  String common_typeToContinue(String value) {
    return '输入「$value」以继续';
  }

  @override
  String get common_resourceName => '资源名称';

  @override
  String get websites_type => '类型';

  @override
  String get websites_invalidDomainFormat => '域名格式不正确';

  @override
  String get websites_domainAtLeastOne => '请至少填写一个域名';

  @override
  String get websites_proxyTargetRequired => '请填写反向代理目标地址';

  @override
  String get firewall_addIpRule => '添加 IP 规则';

  @override
  String get terminal_sensitivePasteTitle => '粘贴敏感内容？';

  @override
  String get terminal_sensitivePasteMessage => '剪贴板内容可能包含密码或令牌。';

  @override
  String get terminal_paste => '粘贴';

  @override
  String get terminal_fontSize => '字号';

  @override
  String get log_empty => '暂无日志';

  @override
  String get log_jumpLatest => '回到最新';

  @override
  String get log_pause => '暂停';

  @override
  String get log_resume => '继续';

  @override
  String get log_clear => '清屏';

  @override
  String get log_export => '导出';

  @override
  String get ssl_selectCertificate => '请选择证书';

  @override
  String get ssl_bindTitle => '绑定 SSL 证书';

  @override
  String get ssl_acmeAccount => 'ACME 账户';

  @override
  String get ssl_certificate => '证书';

  @override
  String get ssl_noCertificates => '暂无可用证书，请先申请或上传';

  @override
  String apps_requiredMissing(String fields) {
    return '请填写：$fields';
  }

  @override
  String get apps_version => '版本';

  @override
  String get apps_installParams => '安装参数';

  @override
  String get apps_required => '必填';

  @override
  String get cronjobs_neverRun => '从未执行';

  @override
  String get file_editor_unsavedLeave => '有未保存的修改，确定离开？';

  @override
  String get settings_localOnly => '数据仅存本地';

  @override
  String get action_clear => '清空';

  @override
  String get dashboard_coreUsage => '每核心使用率';

  @override
  String get dashboard_noCoreData => '面板未返回每核心数据';

  @override
  String get containers_dockerNotRunningShort => 'Docker 服务未运行';

  @override
  String get apps_detailMissing => '缺少应用详情 ID，无法执行操作';

  @override
  String get panelSettings_openWeb => '打开网页版';

  @override
  String get containers_unlimited => '不限制';

  @override
  String get websites_createdAt => '创建时间';

  @override
  String get websites_sslProvider => '服务商';

  @override
  String get websites_sslExpire => '到期时间';

  @override
  String get websites_sslValidity => '剩余有效期';

  @override
  String websites_sslDaysCount(int days) {
    return '$days 天';
  }

  @override
  String websites_sslDomainsMore(int count) {
    return '等 $count 个';
  }

  @override
  String get websites_sslExpired => '已过期';

  @override
  String get websites_sslProviderDnsAccount => 'DNS 账号';

  @override
  String get websites_sslProviderDnsManual => '手动 DNS';

  @override
  String get websites_sslProviderHttp => 'HTTP';

  @override
  String get websites_sslProviderSelfSigned => '自签名';

  @override
  String get websites_sslProviderManual => '手动上传';

  @override
  String get websites_sslProviderFromMaster => '来自主节点';

  @override
  String panelSettings_deleteAlertConfirm(String title) {
    return '确定要删除告警「$title」吗？';
  }

  @override
  String get panelSettings_clearLogsConfirm => '确定要清空全部告警日志吗？该操作无法撤销。';

  @override
  String get server_edit_port_default => '9999';

  @override
  String websites_count(int count) {
    return '$count 个网站';
  }

  @override
  String containers_count(int count) {
    return '$count 个容器';
  }

  @override
  String dashboard_trafficTotal(String value) {
    return '累计 $value';
  }

  @override
  String get error_request_message => '面板拒绝了该请求，请稍后重试。';

  @override
  String get supervisor_title => '进程守护';

  @override
  String get supervisor_serviceStart => '启动 Supervisor';

  @override
  String get supervisor_serviceStop => '停止 Supervisor';

  @override
  String get supervisor_serviceRestart => '重启 Supervisor';

  @override
  String get supervisor_initSupervisor => '初始化 Supervisor';

  @override
  String supervisor_serviceOperateConfirm(String operation) {
    return '确认对 Supervisor 服务执行“$operation”？';
  }

  @override
  String supervisor_processOperateConfirm(String operation, String name) {
    return '确认对 $name 执行“$operation”？';
  }

  @override
  String get supervisor_operationSuccess => '操作成功';

  @override
  String get supervisor_operationFailed => '操作失败';

  @override
  String get supervisor_notInstalledTitle => '未检测到 supervisord';

  @override
  String get supervisor_notInstalledSubtitle =>
      '请先在服务器上安装 Supervisor，并确认 systemd 服务存在。';

  @override
  String get supervisor_ctlMissingTitle => '未检测到 supervisorctl';

  @override
  String get supervisor_ctlMissingSubtitle => '进程列表和进程操作依赖 supervisorctl。';

  @override
  String get supervisor_needInitTitle => '需要初始化';

  @override
  String get supervisor_needInitSubtitle =>
      '初始化会改写主配置 [include] 的 files 参数，并重启 Supervisor 服务。';

  @override
  String get supervisor_initTitle => '初始化 Supervisor';

  @override
  String get supervisor_initWarning =>
      '初始化会修改主配置文件 [include] 的 files 参数，并重启对应 systemd 服务。';

  @override
  String get supervisor_primaryConfig => '主配置文件';

  @override
  String get supervisor_serviceName => '服务名称';

  @override
  String get supervisor_configPathAndServiceRequired => '请填写主配置路径和服务名';

  @override
  String get supervisor_initSuccess => '初始化成功';

  @override
  String get supervisor_initFailed => '初始化失败';

  @override
  String get supervisor_emptyTitle => '暂无守护进程';

  @override
  String get supervisor_emptySubtitle =>
      '创建进程后会生成对应的 ini 配置和 stdout/stderr 日志路径。';

  @override
  String get supervisor_serviceStoppedWarn =>
      'Supervisor 服务未启动，进程状态可能不可用。可在右上角菜单中启动服务。';

  @override
  String get supervisor_createProcess => '创建守护进程';

  @override
  String get supervisor_name => '名称';

  @override
  String get supervisor_user => '执行用户';

  @override
  String get supervisor_command => '启动命令';

  @override
  String get supervisor_numprocs => '进程数';

  @override
  String get supervisor_environment => '环境变量';

  @override
  String get supervisor_autoRestart => '自动重启';

  @override
  String get supervisor_autoRestartSubtitle => '进程异常退出后由 Supervisor 自动拉起';

  @override
  String get supervisor_autoStart => '自动启动';

  @override
  String get supervisor_autoStartSubtitle => 'Supervisor 启动后自动启动该进程';

  @override
  String get supervisor_requiredFields => '请填写必填项';

  @override
  String get supervisor_nameRule => '名称支持英文、数字、- 和 _，且不能以特殊字符开头';

  @override
  String get supervisor_numprocsRule => '进程数需要在 1 到 9999 之间';

  @override
  String get supervisor_updateSuccess => '更新成功';

  @override
  String get supervisor_createSuccess => '创建成功';

  @override
  String get supervisor_saveFailed => '保存失败';

  @override
  String get supervisor_processStartSubtitle => '启动该进程组';

  @override
  String get supervisor_processStopSubtitle => '停止该进程组';

  @override
  String get supervisor_processRestartSubtitle => '重新启动该进程组';

  @override
  String get supervisor_deleteSubtitle => '删除该进程配置并更新 Supervisor';

  @override
  String get supervisor_workDir => '工作目录';

  @override
  String get toolbox_title => '工具箱';

  @override
  String get toolbox_hostname => '主机名';

  @override
  String get toolbox_systemUser => '系统用户';

  @override
  String get toolbox_timeZone => '时区';

  @override
  String get toolbox_localTime => '本地时间';

  @override
  String get toolbox_cacheClean => '缓存清理';

  @override
  String get toolbox_scan => '扫描';

  @override
  String get toolbox_scanFailed => '扫描失败';

  @override
  String get toolbox_installed => '已安装';

  @override
  String get toolbox_running => '运行中';

  @override
  String get toolbox_enabled => '已启用';

  @override
  String get toolbox_version => '版本';

  @override
  String get toolbox_port => '端口';

  @override
  String get toolbox_virusScan => '病毒扫描';

  @override
  String get toolbox_clamAvRunning => 'ClamAV 运行';

  @override
  String get toolbox_freshClamRunning => 'FreshClam 运行';

  @override
  String get toolbox_virusDatabase => '病毒库';

  @override
  String get toolbox_noCleanItems => '没有可清理项目';

  @override
  String get toolbox_cleanGroupSystem => '系统缓存';

  @override
  String get toolbox_cleanGroupBackup => '备份缓存';

  @override
  String get toolbox_cleanGroupUpload => '上传缓存';

  @override
  String get toolbox_cleanGroupDownload => '下载缓存';

  @override
  String get toolbox_cleanGroupSystemLog => '系统日志';

  @override
  String get toolbox_cleanGroupContainer => '容器缓存';

  @override
  String get websites_groupCreated => '分组已创建';

  @override
  String get websites_groupUpdated => '分组已更新';

  @override
  String get websites_groupDeleted => '分组已删除';

  @override
  String get websites_groupNameRequired => '请输入分组名称';

  @override
  String get common_edit => '编辑';

  @override
  String get websites_groupManagement => '分组管理';

  @override
  String get websites_groupName => '分组名称';

  @override
  String get websites_groupSetDefault => '设为默认';

  @override
  String websites_groupDeleteConfirm(String name) {
    return '删除分组「$name」？该分组下的网站将回退到默认分组。';
  }

  @override
  String get websites_groupEmpty => '暂无分组';

  @override
  String supervisor_deleteConfirm(String name) {
    return '确定要删除守护进程「$name」？';
  }

  @override
  String get supervisor_editProcess => '编辑守护进程';

  @override
  String get supervisor_stateStarting => '启动中';

  @override
  String get websites_groupSystemReserved => '系统保留，不可删除';

  @override
  String get panelSettings_webOnlyTag => '网页版配置';

  @override
  String get alert_type_cpu => 'CPU';

  @override
  String get alert_type_memory => '内存';

  @override
  String get alert_type_disk => '磁盘';

  @override
  String get alert_type_load => '负载';

  @override
  String get alert_type_network => '网络';

  @override
  String get alert_type_smart => 'SMART';

  @override
  String get alert_type_log => '日志';

  @override
  String get alert_method_email => '邮件';

  @override
  String get alert_method_telegram => 'Telegram';

  @override
  String get alert_method_wecom => '企业微信';

  @override
  String get alert_method_dingtalk => '钉钉';

  @override
  String get alert_method_feishu => '飞书';

  @override
  String get alert_method_bark => 'Bark';

  @override
  String get alert_method_webhook => 'Webhook';

  @override
  String get alert_method_sms => '短信';

  @override
  String get alert_status_success => '成功';

  @override
  String get alert_status_failed => '失败';

  @override
  String get alert_status_pending => '待发送';

  @override
  String get dashboard_collecting => '正在采集…';

  @override
  String get toolbox_device_info => '设备信息';

  @override
  String get toolbox_actions => '可执行操作';

  @override
  String get toolbox_readOnlyHint => '以下信息来自面板，修改请到 1Panel 网页';

  @override
  String get app_detail_key => '应用标识';

  @override
  String get app_detail_container => '容器';

  @override
  String get app_detail_compose => '编排文件';

  @override
  String get app_detail_message => '说明';

  @override
  String get server_edit_savedConnecting => '已保存，正在连接…';

  @override
  String get action_add => '添加';

  @override
  String get firewall_tabRules => '规则';

  @override
  String get firewall_tabForward => '转发';

  @override
  String get firewall_tabDocker => 'Docker';

  @override
  String get firewall_tabSettings => '设置';

  @override
  String firewall_rulesCount(int count) {
    return '规则 $count 条';
  }

  @override
  String get firewall_searchHint => '搜索地址、端口或备注';

  @override
  String get firewall_filterAll => '全部';

  @override
  String get firewall_filterIpv4 => 'IPv4';

  @override
  String get firewall_filterIpv6 => 'IPv6';

  @override
  String get firewall_filterAllow => '允许';

  @override
  String get firewall_filterDeny => '拒绝';

  @override
  String get firewall_anyAddress => '所有地址';

  @override
  String get firewall_anyPort => '所有端口';

  @override
  String firewall_ruleDeleteTitle(String name) {
    return '删除规则 $name？';
  }

  @override
  String get firewall_ruleDeleteMessage => '该规则将从面板防火墙中移除。';

  @override
  String get firewall_addForward => '添加转发规则';

  @override
  String get firewall_editForward => '编辑转发规则';

  @override
  String get firewall_forwardEmptyTitle => '暂无转发规则';

  @override
  String get firewall_forwardEmptyMessage => '创建规则把主机端口转发到内部服务。';

  @override
  String get firewall_forwardPort => '监听端口';

  @override
  String get firewall_forwardTargetIp => '目标 IP';

  @override
  String get firewall_forwardTargetPort => '目标端口';

  @override
  String get firewall_forwardInterface => '网卡（可选）';

  @override
  String get firewall_forwardEnabled => '转发已启用';

  @override
  String get firewall_enableForward => '启用转发';

  @override
  String get firewall_dockerGuard => 'Docker 端口守卫';

  @override
  String get firewall_dockerGuardEnabled => '守卫已生效';

  @override
  String get firewall_dockerGuardDisabled => '守卫未生效';

  @override
  String get firewall_dockerGuardEmpty => '暂无已发布的容器端口';

  @override
  String get firewall_dockerEndpoint => '容器端口';

  @override
  String get firewall_settingsService => '服务信息';

  @override
  String get firewall_settingsBackend => '防火墙后端';

  @override
  String get firewall_settingsVersion => '版本';

  @override
  String get firewall_settingsIpv6 => 'IPv6';

  @override
  String get firewall_settingsIpv6Hint => '允许面板管理 IPv6 规则';

  @override
  String get firewall_settingsWhitelist => '端口白名单';

  @override
  String get firewall_settingsPanelPort => '面板端口';

  @override
  String get firewall_settingsSshPort => 'SSH 端口';

  @override
  String get firewall_whitelistAdd => '添加白名单端口';

  @override
  String get firewall_whitelistPort => '端口';

  @override
  String get firewall_whitelistProtocol => '协议';

  @override
  String get firewall_whitelistSources => '允许来源';

  @override
  String get firewall_whitelistSourcesHint => '逗号分隔，例如 0.0.0.0/0';

  @override
  String get firewall_ruleAddress => '来源地址';

  @override
  String get firewall_rulePort => '目标端口';

  @override
  String get firewall_ruleProtocol => '协议';

  @override
  String get firewall_ruleFamily => 'IP 协议族';

  @override
  String get firewall_ruleStrategy => '动作';

  @override
  String get firewall_ruleRemark => '备注';

  @override
  String get firewall_ruleInterface => '网卡';

  @override
  String get firewall_rulePortHint => '80、8000-8100 或 80,443';

  @override
  String get firewall_ruleAddressHint => '留空表示所有地址';

  @override
  String get firewall_ruleInvalidPort => '请输入有效端口或端口范围';

  @override
  String get firewall_editRule => '编辑规则';

  @override
  String get firewall_deleteRule => '删除规则';

  @override
  String get firewall_moveUp => '上移';

  @override
  String get firewall_moveDown => '下移';

  @override
  String get firewall_forwardRequired => '请填写监听端口、目标 IP 和目标端口';

  @override
  String get firewall_whitelistRequired => '请填写端口和至少一个来源';

  @override
  String get websites_start => '启动网站';

  @override
  String get websites_stop => '停止网站';

  @override
  String get websites_delete => '删除网站';

  @override
  String get websites_copyDomain => '复制域名';

  @override
  String get websites_open => '打开网页';

  @override
  String websites_deleteTitle(String name) {
    return '删除 $name？';
  }

  @override
  String get websites_deleteMessage => '网站文件、Nginx 配置和 SSL 证书将一并删除，且不可恢复。';

  @override
  String websites_deleteDatabaseCount(int count) {
    return '同时删除关联数据库（$count 个）';
  }

  @override
  String get websites_deleteBackup => '同时删除网站备份';

  @override
  String get websites_forceDelete => '强制删除（忽略错误）';

  @override
  String get websites_deleted => '网站已删除';

  @override
  String get websites_started => '网站已启动';

  @override
  String get websites_actions => '网站操作';

  @override
  String get containers_create => '新建容器';

  @override
  String get containers_image => '镜像';

  @override
  String get containers_name => '名称';

  @override
  String get containers_ports => '端口映射';

  @override
  String get containers_storageVolumes => '存储卷';

  @override
  String get containers_volumes => '目录挂载';

  @override
  String get containers_env => '环境变量';

  @override
  String get containers_advanced => '高级';

  @override
  String get containers_add => '添加';

  @override
  String get containers_hostPort => '主机端口';

  @override
  String get containers_containerPort => '容器端口';

  @override
  String get containers_sourceDir => '主机路径';

  @override
  String get containers_containerDir => '容器路径';

  @override
  String get containers_envHint => 'KEY=VALUE';

  @override
  String get containers_createSubmit => '创建容器';

  @override
  String get containers_nameInvalid => '仅支持字母、数字、点、横线和下划线';

  @override
  String get containers_imageRequired => '请选择或输入镜像';

  @override
  String get containers_nameRequired => '请输入容器名称';

  @override
  String get containers_selectImage => '选择镜像';

  @override
  String get containers_manualInput => '手动输入';

  @override
  String get containers_noImages => '暂无本地镜像';

  @override
  String get containers_created => '容器已创建';

  @override
  String get containers_removeRow => '移除';

  @override
  String get containers_cpuLimit => 'CPU 限制';

  @override
  String get containers_memoryLimit => '内存限制（MB）';

  @override
  String get containers_autoRemove => '自动删除';

  @override
  String get containers_privileged => '特权模式';

  @override
  String get containers_restartPolicyHint => 'unless-stopped';

  @override
  String get containers_cmdHint => '启动命令，空格分隔';

  @override
  String get containers_entrypointHint => '入口，空格分隔';

  @override
  String get containers_workingDirHint => '/usr/share/nginx/html';

  @override
  String get containers_network => '网络';

  @override
  String get containers_defaultNetwork => '1panel-network';

  @override
  String get containers_advancedHint => '命令、入口、工作目录、网络与资源限制';

  @override
  String get action_restart => '重启';

  @override
  String get system_restartPanel => '重启面板';

  @override
  String get system_restartPanelSubtitle => '仅重启面板服务';

  @override
  String get system_restartPanelMessage => '面板将在几秒内重启，连接可能中断 10 到 30 秒。';

  @override
  String get system_restartServer => '重启服务器';

  @override
  String get system_restartServerSubtitle => '所有服务都会中断';

  @override
  String get system_restartServerMessage =>
      '服务器将立即重启，所有服务会停止，连接通常需要 10 到 30 秒恢复。';

  @override
  String get system_restartSubmitted => '已提交重启，连接可能短暂中断。';

  @override
  String get databases_create => '创建数据库';

  @override
  String get databases_createType => '选择数据库类型';

  @override
  String get databases_databaseName => '数据库名';

  @override
  String get databases_instance => '实例';

  @override
  String get databases_noInstance => '该类型还没有已安装的实例，请先在应用商店安装。';

  @override
  String get databases_charset => '字符集';

  @override
  String get databases_collation => '排序规则';

  @override
  String get databases_template => '模板库';

  @override
  String get databases_host => '允许来源';

  @override
  String get databases_hostHint => '% 表示任意主机，也可以填写指定 IP';

  @override
  String get databases_superUser => '超级用户';

  @override
  String get databases_permission => '权限';

  @override
  String get databases_permissionRead => '只读';

  @override
  String get databases_permissionReadWrite => '读写';

  @override
  String get databases_permissionDbOwner => '库所有者';

  @override
  String get databases_permissionUserAdmin => '用户管理';

  @override
  String get databases_nameRequired => '请输入数据库名';

  @override
  String get databases_usernameRequired => '请输入用户名';

  @override
  String get databases_passwordRequired => '请输入密码';

  @override
  String get databases_created => '数据库已创建';

  @override
  String get databases_usersGrants => '用户与授权';

  @override
  String get databases_addUser => '添加用户';

  @override
  String get databases_bindUser => '绑定用户';

  @override
  String get databases_noUsers => '暂无用户';

  @override
  String get databases_userHost => '允许来源';

  @override
  String get databases_deleteUser => '删除用户';

  @override
  String get databases_grant => '授权';

  @override
  String get databases_grantDatabase => '授权数据库';

  @override
  String get databases_revoke => '取消授权';

  @override
  String get databases_permissionUpdated => '权限已更新';

  @override
  String get databases_redisRemote => 'Redis 连接';

  @override
  String get databases_redisHint => '本地 Redis 通过应用安装。此表单用于登记远程 Redis 连接。';

  @override
  String get databases_normalUser => '普通用户';

  @override
  String get databases_description => '描述';

  @override
  String get databases_userDescription => '用户描述';

  @override
  String get databases_userCreated => '用户已创建';

  @override
  String get databases_grantedDatabases => '已授权数据库';

  @override
  String get databases_noGrants => '暂无授权';

  @override
  String get files_permission => '权限';

  @override
  String get files_permissionOwner => '所有者';

  @override
  String get files_permissionGroup => '用户组';

  @override
  String get files_permissionPublic => '公共';

  @override
  String get files_permissionRead => '读';

  @override
  String get files_permissionWrite => '写';

  @override
  String get files_permissionExecute => '执行';

  @override
  String get files_permissionMode => '权限值';

  @override
  String get files_permissionUser => '用户';

  @override
  String get files_permissionGroupName => '用户组';

  @override
  String get files_permissionUpdated => '权限已更新';

  @override
  String files_selectCount(int count) {
    return '已选 $count 项';
  }

  @override
  String get files_selectAll => '全选';

  @override
  String get files_cancelSelection => '取消';

  @override
  String get files_batchDelete => '删除所选';

  @override
  String files_batchDeleteMessage(int count) {
    return '确定删除选中的 $count 项？';
  }

  @override
  String get files_calculateSize => '计算体积';

  @override
  String files_sizeCalculated(String size) {
    return '体积：$size';
  }

  @override
  String get files_history => '历史';

  @override
  String get files_historyEmpty => '暂无历史版本';

  @override
  String get files_historyRestore => '回滚';

  @override
  String get files_historyRestoreConfirm => '回滚到这个版本？当前文件内容会被替换。';

  @override
  String get files_historyDelete => '删除版本';

  @override
  String get files_historyRestored => '版本已回滚';

  @override
  String get files_moreActions => '更多操作';

  @override
  String get host_title => '主机';

  @override
  String get host_monitor => '监控';

  @override
  String get host_cleanSshLog => '清理 SSH 登录日志';

  @override
  String get dashboard_cleanMonitor => '清理监控数据';

  @override
  String get dashboard_cleanMonitorConfirm => '将删除已采集的监控数据，确认继续？';

  @override
  String get host_ssh => 'SSH';

  @override
  String get host_range1h => '1 小时';

  @override
  String get host_range6h => '6 小时';

  @override
  String get host_range24h => '24 小时';

  @override
  String get host_cpu => 'CPU';

  @override
  String get host_memory => '内存';

  @override
  String get host_load => '负载';

  @override
  String get host_sshPort => 'SSH 端口';

  @override
  String get host_rootLogin => '允许 root 登录';

  @override
  String get host_passwordAuth => '密码登录';

  @override
  String get host_pubkeyAuth => '公钥登录';

  @override
  String get host_sshStatus => 'SSH 服务';

  @override
  String get host_sshUpdated => 'SSH 配置已更新';

  @override
  String get host_monitorEmpty => '暂无监控数据';

  @override
  String get host_monitorEmptyHint => '首次采集完成后会显示监控数据。';

  @override
  String get runtime_detail => '运行环境';

  @override
  String get runtime_extensions => '扩展';

  @override
  String get runtime_phpIni => 'php.ini';

  @override
  String get runtime_fpm => 'FPM';

  @override
  String get runtime_modules => '模块';

  @override
  String get runtime_install => '安装';

  @override
  String get runtime_uninstall => '卸载';

  @override
  String get runtime_update => '更新';

  @override
  String get runtime_installed => '已安装';

  @override
  String get runtime_notInstalled => '未安装';

  @override
  String get runtime_moduleHint => '包名';

  @override
  String get runtime_restartPhpHint => '修改后需要重启 PHP 才会生效。';

  @override
  String get runtime_saved => '已保存';

  @override
  String get toolbox_group_system => '系统';

  @override
  String get toolbox_group_security => '安全';

  @override
  String get toolbox_group_service => '服务';

  @override
  String get toolbox_group_maintenance => '维护';

  @override
  String get toolbox_time => '时区与时间';

  @override
  String get toolbox_swapDns => 'Swap 与 DNS';

  @override
  String get toolbox_clam => 'ClamAV 病毒扫描';

  @override
  String get toolbox_fail2ban => 'Fail2ban';

  @override
  String get toolbox_ftp => 'FTP 账户';

  @override
  String get toolbox_timezone => '时区';

  @override
  String get toolbox_dns => 'DNS';

  @override
  String get toolbox_swap => 'Swap';

  @override
  String get toolbox_addSwap => '添加 Swap';

  @override
  String get toolbox_swapPath => 'Swap 文件路径';

  @override
  String get toolbox_swapSize => '大小（MB）';

  @override
  String get toolbox_sshBan => '封禁 IP';

  @override
  String get toolbox_unban => '解封';

  @override
  String get toolbox_sshProtection => 'SSH 防护';

  @override
  String get toolbox_ftpAdd => '添加 FTP 账户';

  @override
  String get toolbox_ftpUser => 'FTP 用户';

  @override
  String get toolbox_ftpPassword => 'FTP 密码';

  @override
  String get toolbox_ftpPath => 'FTP 根目录';

  @override
  String get toolbox_scanPath => '扫描路径';

  @override
  String get toolbox_scanName => '扫描名称';

  @override
  String get toolbox_startScan => '开始扫描';

  @override
  String get toolbox_stopScan => '停止扫描';

  @override
  String get toolbox_scanRecords => '扫描任务';

  @override
  String get toolbox_noScans => '暂无扫描任务';

  @override
  String get server_edit_diag_failed => '检查失败';

  @override
  String get host_monitorSettings => '监控设置';

  @override
  String get host_monitorInterval => '采集间隔（秒）';

  @override
  String get host_monitorStoreDays => '保留天数';

  @override
  String get host_monitorEnabled => '启用监控';

  @override
  String get host_sshKeys => 'SSH 密钥';

  @override
  String get host_generateKey => '生成密钥';

  @override
  String get host_keyName => '密钥名称';

  @override
  String get host_keyType => '密钥类型';

  @override
  String get host_keyPassphrase => '口令';

  @override
  String get host_keyGenerated => 'SSH 密钥已生成';

  @override
  String get host_deleteKey => '删除密钥';

  @override
  String get host_publicKey => '公钥';

  @override
  String get toolbox_clamRecords => '扫描结果';

  @override
  String get toolbox_clamNoRecords => '暂无扫描结果';

  @override
  String get runtime_fpmConfig => 'FPM 配置';

  @override
  String get runtime_pm => '进程管理模式';

  @override
  String get runtime_maxChildren => '最大子进程';

  @override
  String get runtime_startServers => '启动进程数';

  @override
  String get runtime_minSpare => '最小空闲进程';

  @override
  String get runtime_maxSpare => '最大空闲进程';

  @override
  String get host_disks => '磁盘';

  @override
  String get host_diagnostics => '诊断';

  @override
  String get host_remoteHosts => '远程主机';

  @override
  String get host_addRemote => '添加远程主机';

  @override
  String get host_noRemote => '暂无远程主机';

  @override
  String get host_noRemoteHint => '添加远程主机后可在终端中连接。';

  @override
  String get host_remoteName => '名称';

  @override
  String get host_address => '地址';

  @override
  String get host_port => '端口';

  @override
  String get host_user => '用户名';

  @override
  String get host_authMode => '认证方式';

  @override
  String get host_authPassword => '密码';

  @override
  String get host_authKey => '密钥';

  @override
  String get host_password => '密码';

  @override
  String get host_privateKey => '私钥';

  @override
  String get host_passphrase => '私钥口令';

  @override
  String get host_rememberPassword => '记住密码';

  @override
  String get host_description => '描述';

  @override
  String get host_group => '分组';

  @override
  String get host_noGroup => '未分组';

  @override
  String get host_testConnection => '测试连接';

  @override
  String get host_connectionOk => '连接成功';

  @override
  String get host_connectionFailed => '连接失败';

  @override
  String get host_deleteRemote => '删除远程主机';

  @override
  String host_deleteRemoteMessage(String name) {
    return '确定删除 $name 吗？';
  }

  @override
  String get host_remoteSaved => '远程主机已保存';

  @override
  String get action_test => '测试';

  @override
  String get host_diskSystem => '系统磁盘';

  @override
  String get host_diskUnpartitioned => '未分区磁盘';

  @override
  String get host_diskNormal => '数据磁盘';

  @override
  String get host_diskPartitions => '分区';

  @override
  String get host_diskFilesystem => '文件系统';

  @override
  String get host_diskUsed => '已用';

  @override
  String get host_diskAvail => '可用';

  @override
  String get host_diskMountPoint => '挂载点';

  @override
  String get host_diskUnmounted => '未挂载';

  @override
  String get host_diskSystemHint => '系统磁盘分区在此只读。';

  @override
  String get host_diskPartition => '分区';

  @override
  String get host_diskMount => '挂载';

  @override
  String get host_diskUnmount => '卸载';

  @override
  String get host_diskAutoMount => '开机自动挂载';

  @override
  String get host_diskNoFail => '磁盘缺失时允许开机';

  @override
  String get host_diskMountPointField => '挂载点路径';

  @override
  String get host_diskLabel => '卷标';

  @override
  String get host_diskActionDone => '磁盘操作已完成';

  @override
  String get host_diskPartitionWarning => '分区会清除该磁盘上的数据，请只对可重建的磁盘继续。';

  @override
  String get host_diagSummary => '运行时概览';

  @override
  String get host_diagRss => '常驻内存';

  @override
  String get host_diagHeap => '堆内存占用';

  @override
  String get host_diagObjects => '堆对象数';

  @override
  String get host_diagGoroutines => '协程数';

  @override
  String get host_diagSnapshot => '协程快照';

  @override
  String get host_diagCapturedAt => '抓取时间';

  @override
  String get host_diagTotal => '总数';

  @override
  String get host_diagGroups => '分组';

  @override
  String get host_diagTruncated => '快照已被面板截断。';

  @override
  String get host_diagStack => '调用栈';

  @override
  String get toolbox_fail2banBase => '基础规则';

  @override
  String get toolbox_maxRetry => '最大重试次数';

  @override
  String get toolbox_banTime => '封禁时长';

  @override
  String get toolbox_findTime => '检测窗口';

  @override
  String get toolbox_banAction => '封禁动作';

  @override
  String get toolbox_logPath => '日志路径';

  @override
  String get toolbox_durationHint => '请带单位，例如 300s、10m、1h 或 -1。';

  @override
  String get toolbox_fail2banChanged => '更新 Fail2ban 规则';

  @override
  String get host_diagCapture => '手动抓取';

  @override
  String get host_diagProfileType => '分析类型';

  @override
  String get host_diagProfileCpu => 'CPU 分析';

  @override
  String get host_diagProfileHeap => '堆分析';

  @override
  String get host_diagProfileGoroutine => '协程分析';

  @override
  String get host_diagProfileMutex => '互斥锁分析';

  @override
  String get host_diagProfileBlock => '阻塞分析';

  @override
  String get host_diagDuration => '持续时长（秒）';

  @override
  String get host_diagStartCapture => '开始抓取';

  @override
  String get host_diagProfileSaved => '分析文件已保存';

  @override
  String get host_diagComponent => '组件检测';

  @override
  String get host_diagComponentName => '组件名称';

  @override
  String get host_diagCheck => '检测';

  @override
  String get host_diagComponentExists => '状态';

  @override
  String get host_diagComponentPath => '路径';

  @override
  String get host_diagComponentMissing => '未找到可执行文件';

  @override
  String get websites_loadBalance => '负载均衡';

  @override
  String get websites_lbAdd => '添加上游';

  @override
  String get websites_lbEmpty => '暂无上游';

  @override
  String get websites_lbName => '上游名称';

  @override
  String get websites_lbAlgorithm => '算法';

  @override
  String get websites_lbDefault => '默认（轮询）';

  @override
  String get websites_lbIpHash => 'IP 哈希';

  @override
  String get websites_lbLeastConn => '最少连接';

  @override
  String get websites_lbServers => '服务器';

  @override
  String get websites_lbAddServer => '添加服务器';

  @override
  String get websites_lbServerAddress => '服务器地址';

  @override
  String get websites_lbWeight => '权重';

  @override
  String get websites_lbFlag => '状态';

  @override
  String get websites_lbFlagNone => '启用';

  @override
  String get websites_lbFlagDown => '下线';

  @override
  String get websites_lbFlagBackup => '备用';

  @override
  String get websites_lbMaxFails => '最大失败次数';

  @override
  String get websites_lbFailTimeout => '失败超时';

  @override
  String get websites_lbMaxConns => '最大连接数';

  @override
  String get websites_lbDelete => '删除上游';

  @override
  String get websites_lbSaved => '负载均衡已保存';

  @override
  String get websites_templates => '网站模板';

  @override
  String get websites_templateAdd => '新建模板';

  @override
  String get websites_templateEdit => '编辑模板';

  @override
  String get websites_templateEmpty => '把常用站点配置存成模板，下次建站一键套用';

  @override
  String get websites_templateName => '模板名称';

  @override
  String get websites_templateType => '模板类型';

  @override
  String get websites_templateSingle => '单页模板';

  @override
  String get websites_templateMulti => '多文件模板';

  @override
  String get websites_templateContent => 'HTML 内容';

  @override
  String get websites_templateUpload => '上传 ZIP';

  @override
  String get websites_templateUploaded => '模板已上传';

  @override
  String get websites_templateFilePath => '模板包';

  @override
  String get websites_templateRemark => '备注';

  @override
  String get websites_templateVariables => '模板变量';

  @override
  String get websites_templateAddVariable => '添加变量';

  @override
  String get websites_templateVariableKey => '变量键';

  @override
  String get websites_templateVariableLabel => '显示名称';

  @override
  String get websites_templateVariableType => '类型';

  @override
  String get websites_templateVariableDefault => '默认值';

  @override
  String get websites_templateVariableOptions => '可选项';

  @override
  String get websites_templateVariableRequired => '必填';

  @override
  String get websites_templateAutoDetect => '识别变量';

  @override
  String get websites_templateSaved => '模板已保存';

  @override
  String get websites_templateDelete => '删除模板';

  @override
  String get websites_templateGenerate => '生成';

  @override
  String get websites_templateOutputs => '已生成网站';

  @override
  String get websites_templateOutputName => '输出名称';

  @override
  String get websites_templateOutputEmpty => '暂无生成网站';

  @override
  String get websites_templateOutputGenerated => '网站已生成';

  @override
  String get websites_templateOutputDelete => '删除生成网站';

  @override
  String get websites_templateNoVariables => '无变量';

  @override
  String get websites_templateVariableTypeText => '文本';

  @override
  String get websites_templateVariableTypeTextarea => '长文本';

  @override
  String get websites_templateVariableTypeNumber => '数字';

  @override
  String get websites_templateVariableTypeSelect => '下拉选择';

  @override
  String get websites_templateVariableTypeColor => '颜色';

  @override
  String get files_aiSearch => 'AI 搜索';

  @override
  String get files_aiQuery => '搜索内容';

  @override
  String get files_aiQueryHint => '要查找的文件内容';

  @override
  String get files_aiContainSub => '包含子目录';

  @override
  String get files_aiMatchCase => '区分大小写';

  @override
  String get files_aiWholeWord => '全字匹配';

  @override
  String get files_aiUseRegex => '使用正则表达式';

  @override
  String get files_aiGrepMode => '面板未启用 AI，当前仅显示内容匹配结果。';

  @override
  String get files_aiSummary => 'AI 摘要';

  @override
  String get files_aiHits => '匹配结果';

  @override
  String get files_aiScanned => '扫描文件数';

  @override
  String get files_aiTokens => 'Token 用量';

  @override
  String get files_aiDuration => '耗时';

  @override
  String get files_aiTruncated => '结果已被面板截断。';

  @override
  String get files_aiEmpty => '没有匹配内容';

  @override
  String get files_aiLine => '行';

  @override
  String get terminal_sessions => '终端会话';

  @override
  String get terminal_sessionsEmpty => '暂无终端会话';

  @override
  String get terminal_sessionAttached => '已连接';

  @override
  String get terminal_sessionDetached => '已断开';

  @override
  String get terminal_closeSession => '关闭';

  @override
  String get terminal_closeAllSessions => '全部关闭';

  @override
  String get terminal_closeAllConfirm => '将断开全部终端会话且无法恢复。';

  @override
  String get terminal_kindLocal => '本地';

  @override
  String get terminal_kindSsh => 'SSH';

  @override
  String get terminal_kindContainer => '容器';

  @override
  String get files_uploading => '上传中';

  @override
  String get files_uploadPaused => '已暂停';

  @override
  String get files_uploadPause => '暂停';

  @override
  String get files_uploadResume => '继续';

  @override
  String get files_uploadFailed => '上传失败';

  @override
  String get toolbox_infectedStrategy => '感染文件处理';

  @override
  String get toolbox_infectedNone => '不处理';

  @override
  String get toolbox_infectedRemove => '删除';

  @override
  String get toolbox_infectedMove => '移动';

  @override
  String get toolbox_infectedCopy => '复制';

  @override
  String get toolbox_infectedDir => '感染文件目录';

  @override
  String get toolbox_infectedDirRequired => '请输入感染文件目录';

  @override
  String get firewall_whitelistEdit => '编辑白名单规则';

  @override
  String get firewall_backendUnavailable => '没有可切换的后端';

  @override
  String get action_switch => '切换';

  @override
  String get firewall_resetRules => '重置规则';

  @override
  String get firewall_resetRulesMessage => '将重置面板管理的防火墙规则，是否继续？';

  @override
  String get firewall_restoreBackup => '恢复备份';

  @override
  String firewall_restoreBackupMessage(String name) {
    return '将从备份 $name 恢复规则，是否继续？';
  }

  @override
  String get firewall_nativeDetail => '原生规则详情';

  @override
  String get firewall_nativeDetailHint => '读取 firewalld 或 ufw 的原生规则定义';

  @override
  String get firewall_ruleBackups => '规则备份';

  @override
  String get firewall_noBackups => '暂无规则备份';

  @override
  String get firewall_nativeNameRequired => '请输入原生规则名称';

  @override
  String get firewall_nativeKind => '原生类型';

  @override
  String get firewall_nativeZoneService => '区域服务';

  @override
  String get firewall_nativeUfwApplication => 'UFW 应用';

  @override
  String get firewall_nativeName => '原生名称';

  @override
  String get firewall_nativePermanent => '永久生效';

  @override
  String get firewall_nativeLoad => '读取原生详情';

  @override
  String get firewall_settingsBackendHint => '点击切换面板管理的防火墙后端';

  @override
  String get firewall_backendSystem => '系统规则';

  @override
  String get firewall_backendForwarding => '端口转发';

  @override
  String get firewall_backendDocker => 'Docker 规则';

  @override
  String get firewall_advanced => '高级操作';

  @override
  String get firewall_familyOperation => '初始化或修复防火墙族';

  @override
  String get firewall_familyOperationHint => '对指定子系统和 IPv4/IPv6 族执行初始化、修复或绑定';

  @override
  String get firewall_filterChain => '基础链操作';

  @override
  String get firewall_filterChainHint => '初始化、绑定或解绑 1PANEL_BASIC 基础链';

  @override
  String get firewall_subsystem => '子系统';

  @override
  String get firewall_family => '协议族';

  @override
  String get firewall_operation => '操作';

  @override
  String get firewall_subsystemSystem => '系统规则';

  @override
  String get firewall_subsystemForwarding => '端口转发';

  @override
  String get firewall_subsystemDocker => 'Docker 规则';

  @override
  String get firewall_operationInitialize => '初始化';

  @override
  String get firewall_operationRepair => '修复';

  @override
  String get firewall_operationBind => '绑定';

  @override
  String get firewall_filterInit => '初始化基础链';

  @override
  String get firewall_filterBind => '绑定基础链';

  @override
  String get firewall_filterUnbind => '解绑基础链';

  @override
  String get firewall_dockerPolicy => '端口防护策略';

  @override
  String get firewall_dockerPolicyHint => '为容器发布端口设置来源限制';

  @override
  String get firewall_dockerMode => '策略模式';

  @override
  String get firewall_dockerSources => '来源地址';

  @override
  String get firewall_dockerSourcesHint => '多个地址用逗号分隔';

  @override
  String get firewall_dockerPolicySaved => '端口防护策略已保存';

  @override
  String get firewall_dockerPolicyDeleted => '端口防护策略已删除';

  @override
  String get firewall_dockerModeDenySources => '拒绝指定来源';

  @override
  String get firewall_dockerModeAllowSources => '仅允许指定来源';

  @override
  String get firewall_dockerModeDenyAll => '拒绝全部来源';

  @override
  String get firewall_dockerModeAcceptSources => '接受指定来源';

  @override
  String get firewall_dockerModeAcceptAll => '接受全部来源';

  @override
  String get host_sshCheckFailed => '本地 SSH 连通性检查失败，已取消保存。';

  @override
  String get host_sshCheckAfterSave => 'SSH 端口已保存，但本地连通性检查仍未通过，请确认新端口。';

  @override
  String get containers_creating => '正在创建容器…';

  @override
  String get host_sshValueOn => '开启';

  @override
  String get host_sshValueOff => '关闭';

  @override
  String get host_sshValueKeyOnly => '仅密钥';

  @override
  String get host_sshValuePasswordForbidden => '禁止密码';

  @override
  String get toolbox_stopped => '已停止';

  @override
  String get toolbox_notInstalledHint => '尚未安装 Fail2ban，请先在面板应用商店完成安装。';

  @override
  String get dashboard_networkTrend => '网络趋势（近 5 分钟）';

  @override
  String get dashboard_networkCollectHint => '采集 3 个采样点后显示曲线';

  @override
  String get websites_openFailed => '打开网站失败';

  @override
  String get task_failedTitle => '任务执行失败';

  @override
  String get task_timeoutTitle => '任务超时';

  @override
  String get task_failedNoDetail => '请查看面板日志。';

  @override
  String get task_timeoutMessage => '任务仍在执行，请稍后刷新列表。';

  @override
  String get firewall_whitelist => '白名单';

  @override
  String get containers_continueInBackground => '转到后台继续';

  @override
  String get files_folder => '文件夹';

  @override
  String get task_runningHint => '正在执行…';

  @override
  String get containers_groupMaintenance => '运维维护';

  @override
  String get containers_viewLogs => '查看日志';

  @override
  String get containers_liveMonitor => '实时监控';

  @override
  String get containers_groupLifecycle => '生命周期';

  @override
  String get containers_resume => '恢复';

  @override
  String get containers_kill => '强制停止';

  @override
  String get containers_groupConfig => '配置';

  @override
  String get containers_edit => '编辑容器';

  @override
  String get containers_editSubtitle => '修改镜像、端口、挂载与资源限制';

  @override
  String get containers_upgrade => '升级容器';

  @override
  String get containers_upgradeSubtitle => '使用新镜像重建容器';

  @override
  String get containers_commit => '制作镜像';

  @override
  String get containers_commitSubtitle => '把当前容器保存为镜像';

  @override
  String get containers_groupDanger => '危险区域';

  @override
  String get containers_remove => '删除容器';

  @override
  String get containers_removeSubtitle => '停止并移除该容器';

  @override
  String get containers_forcePull => '始终拉取最新镜像';

  @override
  String get containers_newImageName => '新镜像名称';

  @override
  String get containers_commitComment => '备注';

  @override
  String get containers_commitAuthor => '作者';

  @override
  String get containers_pauseDuringCommit => '制作镜像时暂停容器';

  @override
  String get containers_logsEmpty => '最近一小时没有日志';

  @override
  String get containers_cache => '缓存';

  @override
  String get containers_diskRead => '磁盘读取';

  @override
  String get containers_diskWrite => '磁盘写入';

  @override
  String get containers_networkRX => '网络接收';

  @override
  String get containers_networkTX => '网络发送';

  @override
  String get containers_updated => '容器已更新';

  @override
  String get containers_saving => '正在保存…';

  @override
  String get containers_prune => '清理未使用容器';

  @override
  String get containers_pruneConfirm => '将清理未使用的已停止容器与构建缓存，运行中的容器不受影响。';

  @override
  String get containers_removeTitle => '删除容器';

  @override
  String containers_removeMessage(String name) {
    return '将永久删除 $name 及其可写层，挂载的数据仍保留在磁盘上。';
  }

  @override
  String get cronjobs_create => '新建计划任务';

  @override
  String get cronjobs_edit => '编辑计划任务';

  @override
  String get cronjobs_updated => '计划任务已更新';

  @override
  String get cronjobs_created => '计划任务已创建';

  @override
  String get cronjobs_saving => '正在保存…';

  @override
  String get cronjobs_name => '任务名称';

  @override
  String get cronjobs_type => '任务类型';

  @override
  String get cronjobs_spec => '执行周期';

  @override
  String get cronjobs_specHint => '五段 cron 表达式，或 @every 10m';

  @override
  String get cronjobs_basic => '基础信息';

  @override
  String get cronjobs_taskConfig => '任务配置';

  @override
  String get cronjobs_execution => '执行策略';

  @override
  String get cronjobs_script => 'Shell 脚本';

  @override
  String get cronjobs_logFiles => '日志文件';

  @override
  String get cronjobs_logFilesHint => '多个绝对路径用逗号分隔';

  @override
  String get cronjobs_url => '请求地址';

  @override
  String get cronjobs_urlHeader => 'User-Agent';

  @override
  String get cronjobs_website => '网站';

  @override
  String get cronjobs_databaseType => '数据库类型';

  @override
  String get cronjobs_databaseName => '数据库名称';

  @override
  String get cronjobs_directory => '目录';

  @override
  String get cronjobs_files => '文件';

  @override
  String get cronjobs_backupDirectory => '备份整个目录';

  @override
  String get cronjobs_app => '应用安装 ID';

  @override
  String get cronjobs_withImage => '包含容器镜像';

  @override
  String get cronjobs_scopes => '日志范围';

  @override
  String get cronjobs_scopesHint => '逗号分隔，例如 system,ssh';

  @override
  String get cronjobs_ntpHint => '按面板配置的时间源同步系统时钟。';

  @override
  String get cronjobs_cleanHint => '清理面板产生的临时文件与缓存。';

  @override
  String get cronjobs_retainCopies => '保留份数';

  @override
  String get cronjobs_retryTimes => '重试次数';

  @override
  String get cronjobs_timeout => '超时时间（秒）';

  @override
  String get cronjobs_timeoutHint => '0 表示不限制';

  @override
  String get cronjobs_nameRequired => '请输入任务名称';

  @override
  String get cronjobs_specRequired => '请输入执行周期';

  @override
  String get cronjobs_scriptRequired => '请输入 Shell 脚本';

  @override
  String get cronjobs_urlRequired => '请输入请求地址';

  @override
  String get cronjobs_enabled => '已启用';

  @override
  String get cronjobs_disabled => '已停用';

  @override
  String get cronjobs_actions => '任务操作';

  @override
  String get cronjobs_stopRunning => '停止正在执行';

  @override
  String get cronjobs_records => '执行记录';

  @override
  String get cronjobs_cleanRecords => '清理记录';

  @override
  String cronjobs_cleanRecordsConfirm(String name) {
    return '确定清理 $name 的全部执行记录吗？';
  }

  @override
  String cronjobs_recordsRange(int days) {
    return '最近 $days 天';
  }

  @override
  String cronjobs_recordsTotal(int count) {
    return '共 $count 条';
  }

  @override
  String get containers_diskStatsUnsupported => '当前面板版本不支持磁盘统计';

  @override
  String get cronjobs_noRecords => '暂无执行记录';

  @override
  String get cronjobs_noRecordsHint => '任务执行后会在这里显示记录。';

  @override
  String get cronjobs_recordLog => '执行日志';

  @override
  String get cronjobs_recordLogEmpty => '该记录没有日志输出。';

  @override
  String cronjobs_deleteTitle(String name) {
    return '删除 $name';
  }

  @override
  String get cronjobs_deleteMessage => '计划任务及其执行记录将被删除。';

  @override
  String get cronjobs_typeShell => 'Shell 脚本';

  @override
  String get cronjobs_typeLog => '日志切割';

  @override
  String get cronjobs_typeCurl => '访问 URL';

  @override
  String get cronjobs_typeWebsite => '备份网站';

  @override
  String get cronjobs_typeDatabase => '备份数据库';

  @override
  String get cronjobs_typeDirectory => '备份目录';

  @override
  String get cronjobs_typeApp => '备份应用';

  @override
  String get cronjobs_typeSnapshot => '快照';

  @override
  String get cronjobs_typeCleanLog => '清理面板日志';

  @override
  String get cronjobs_typeClean => '清理垃圾';

  @override
  String get cronjobs_typeNtp => '同步时间';

  @override
  String get alerts_create => '新建告警规则';

  @override
  String get alerts_edit => '编辑告警规则';

  @override
  String get alerts_updated => '告警规则已更新';

  @override
  String get alerts_created => '告警规则已创建';

  @override
  String get alerts_saving => '正在保存…';

  @override
  String get alerts_rule => '规则';

  @override
  String get alerts_type => '告警类型';

  @override
  String get alerts_title => '标题';

  @override
  String get alerts_titleHint => '留空时使用类型名称';

  @override
  String get alerts_project => '目标';

  @override
  String get alerts_projectHint => '网站 ID、磁盘路径或 all';

  @override
  String get alerts_threshold => '阈值';

  @override
  String get alerts_count => '触发值';

  @override
  String get alerts_countHint => 'CPU、内存或负载百分比';

  @override
  String get alerts_cycle => '周期（天）';

  @override
  String get alerts_sendCount => '每日发送上限';

  @override
  String get alerts_sendCountHint => '范围 1-30';

  @override
  String get alerts_advancedParams => '高级参数';

  @override
  String get alerts_advancedParamsHint => '可选 JSON 或触发模式';

  @override
  String get alerts_notification => '通知方式';

  @override
  String get alerts_noConfigs => '没有已启用的通知配置，请先在面板添加。';

  @override
  String get alerts_method => '通知配置 ID';

  @override
  String get alerts_methodHint => '多个配置 ID 用逗号分隔';

  @override
  String get alerts_methodRequired => '请至少选择一种通知方式';

  @override
  String get alerts_typeCpu => 'CPU 使用率';

  @override
  String get alerts_typeMemory => '内存使用率';

  @override
  String get alerts_typeDisk => '磁盘使用率';

  @override
  String get alerts_typeLoad => '负载';

  @override
  String get alerts_typeSshLogin => 'SSH 登录';

  @override
  String get alerts_typePanelLogin => '面板登录';

  @override
  String get alerts_typeSsl => '证书到期';

  @override
  String get alerts_typeSiteEndTime => '网站到期';

  @override
  String get alerts_typePanelUpdate => '面板更新';

  @override
  String get containers_resources => '镜像与网络';

  @override
  String get containers_pullImage => '拉取镜像';

  @override
  String get containers_createNetwork => '新建网络';

  @override
  String get containers_tagImage => '重设标签';

  @override
  String get containers_inUse => '使用中';

  @override
  String get containers_unused => '未使用';

  @override
  String get containers_imageInUseHint => '请先删除使用该镜像的容器';

  @override
  String get containers_removeImage => '删除镜像';

  @override
  String containers_removeImageConfirm(String name) {
    return '确定删除镜像 $name 吗？';
  }

  @override
  String get containers_pullImageHint => '按名称拉取镜像，或创建容器时自动拉取。';

  @override
  String get containers_noNetworks => '暂无网络';

  @override
  String get containers_createNetworkHint => '为容器创建桥接网络。';

  @override
  String get containers_removeNetwork => '删除网络';

  @override
  String containers_removeNetworkConfirm(String name) {
    return '确定删除网络 $name 吗？';
  }

  @override
  String get containers_system => '系统';

  @override
  String get containers_driver => '驱动';

  @override
  String get containers_subnet => '子网';

  @override
  String get containers_gateway => '网关';

  @override
  String get containers_up => '启动';

  @override
  String get containers_down => '停止并移除';

  @override
  String get containers_rebuild => '重新构建';

  @override
  String get containers_createCompose => '新建编排';

  @override
  String get containers_updateCompose => '编辑编排';

  @override
  String get containers_composeLogs => '编排日志';

  @override
  String get containers_cleanComposeLogs => '清空编排日志';

  @override
  String get containers_deleteCompose => '删除编排';

  @override
  String containers_deleteComposeConfirm(String name) {
    return '确定删除编排项目 $name 吗？';
  }

  @override
  String get containers_testCompose => '校验编排文件';

  @override
  String get containers_composeValid => '编排文件校验通过';

  @override
  String get containers_composeInvalid => '编排文件校验未通过';

  @override
  String get containers_composeContentRequired => '请输入编排文件内容';

  @override
  String get containers_dockerfileRequired => '请输入 Dockerfile 内容';

  @override
  String get containers_dockerSettings => 'Docker 设置';

  @override
  String get containers_dockerService => 'Docker 服务';

  @override
  String get containers_dockerRunning => 'Docker 正在运行';

  @override
  String get containers_dockerStopped => 'Docker 已停止';

  @override
  String get containers_logSettings => '日志切割';

  @override
  String get containers_logMaxSize => '单个日志大小';

  @override
  String get containers_logMaxFile => '保留文件数';

  @override
  String get containers_ipv6 => 'IPv6';

  @override
  String get containers_fixedCidrV6 => '固定 CIDR';

  @override
  String get containers_ip6Tables => '管理 ip6tables';

  @override
  String get containers_experimental => '实验特性';

  @override
  String get cronjobs_notFound => '计划任务不存在';

  @override
  String get files_tools => '文件工具';

  @override
  String get files_favorites => '收藏';

  @override
  String get files_recycleBin => '回收站';

  @override
  String get files_shares => '分享管理';

  @override
  String get files_remoteDownload => '远程下载';

  @override
  String get files_noFavorites => '暂无收藏';

  @override
  String get files_noFavoritesHint => '在文件操作面板中收藏文件或目录。';

  @override
  String get files_removeFavorite => '取消收藏';

  @override
  String get files_addFavorite => '添加到收藏';

  @override
  String get files_favoriteAdded => '已添加到收藏';

  @override
  String get files_clearRecycleBin => '清空回收站';

  @override
  String get files_clearRecycleBinConfirm => '回收站中的全部文件将被永久删除。';

  @override
  String get files_recycleEmpty => '回收站为空';

  @override
  String get files_recycleEmptyHint => '删除的文件会显示在这里。';

  @override
  String get files_restore => '还原';

  @override
  String get files_noShares => '暂无分享';

  @override
  String get files_noSharesHint => '在文件操作面板中创建分享。';

  @override
  String get files_permanentShare => '永久';

  @override
  String files_shareCode(String code) {
    return '分享码 $code';
  }

  @override
  String get files_cancelShare => '取消分享';

  @override
  String files_cancelShareConfirm(String name) {
    return '确定取消 $name 的分享吗？';
  }

  @override
  String get files_shareDetail => '分享详情';

  @override
  String get files_name => '名称';

  @override
  String get files_nameRequired => '请输入文件名';

  @override
  String get files_path => '路径';

  @override
  String get files_pathRequired => '请输入路径';

  @override
  String get files_shareCodeLabel => '分享码';

  @override
  String get files_sharePassword => '密码';

  @override
  String get files_shareExpire => '有效期';

  @override
  String get files_copyShareCode => '复制分享码';

  @override
  String get files_remoteDownloadStarted => '远程下载已开始';

  @override
  String get files_noRemoteDownloads => '暂无下载任务';

  @override
  String get files_noRemoteDownloadsHint => '正在进行的远程下载会显示在这里。';

  @override
  String get files_url => '链接';

  @override
  String get files_targetDirectory => '目标目录';

  @override
  String get files_ignoreCertificate => '忽略证书错误';

  @override
  String get files_startDownload => '开始下载';

  @override
  String get files_moveCopy => '移动或复制';

  @override
  String get files_batchPermission => '批量权限';

  @override
  String get files_convert => '格式转换';

  @override
  String get files_convertFormat => '输出格式';

  @override
  String get files_convertOutput => '输出目录';

  @override
  String get files_convertDeleteSource => '转换后删除源文件';

  @override
  String get files_convertStarted => '转换任务已提交';

  @override
  String get files_convertOnlyFiles => '只能转换文件，不能转换目录';

  @override
  String get files_convertNoFile => '请先选择要转换的文件';

  @override
  String get files_uploadRecords => '上传记录';

  @override
  String get files_noUploadRecords => '暂无上传记录';

  @override
  String get files_noUploadRecordsHint => '当前目录中的上传文件会显示在这里。';

  @override
  String get files_convertLogs => '转换记录';

  @override
  String get files_noConvertLogs => '暂无转换记录';

  @override
  String get files_noConvertLogsHint => '文件格式转换完成后会显示在这里。';

  @override
  String get files_removeDownloadRecord => '移除记录';

  @override
  String get files_copyMode => '复制而非移动';

  @override
  String get files_overwrite => '覆盖同名文件';

  @override
  String get files_copy => '复制';

  @override
  String get files_move => '移动';

  @override
  String get files_recursive => '应用到子目录';

  @override
  String get action_stop => '停止';

  @override
  String get websites_advanced => '高级设置';

  @override
  String get websites_security => '安全';

  @override
  String get websites_rewrite => '伪静态';

  @override
  String get websites_redirect => '重定向';

  @override
  String get websites_editInfo => '编辑网站信息';

  @override
  String get websites_favorite => '添加到收藏';

  @override
  String get websites_indexConfig => '默认文档';

  @override
  String get websites_indexConfigHint => '设置目录请求的默认文件';

  @override
  String get websites_limitConfig => '流量限制';

  @override
  String get websites_limitConfigHint => '限制并发连接与速率';

  @override
  String get websites_dirPermission => '目录权限';

  @override
  String get websites_dirPermissionHint => '修改运行用户与用户组';

  @override
  String get action_enable => '启用';

  @override
  String get action_disable => '停用';

  @override
  String get websites_enabled => '已启用';

  @override
  String get websites_disabled => '已停用';

  @override
  String get websites_indexFiles => '默认文档列表';

  @override
  String get websites_perServer => '全站并发';

  @override
  String get websites_perIp => '单 IP 并发';

  @override
  String get websites_rateKb => '限速（KB/s）';

  @override
  String get websites_owner => '用户';

  @override
  String get websites_batchActions => '批量操作';

  @override
  String get websites_batchSuccess => '批量操作已完成';

  @override
  String get websites_changeGroup => '修改分组';

  @override
  String get websites_bindSsl => '绑定证书';

  @override
  String get websites_selectGroup => '选择分组';

  @override
  String get websites_selectSsl => '选择证书';

  @override
  String get websites_defaultSite => '默认站点';

  @override
  String get websites_crossSite => '跨站访问';

  @override
  String get websites_proxyCache => '代理缓存';

  @override
  String get websites_cacheLimit => '缓存上限';

  @override
  String get websites_cacheShare => '共享缓存';

  @override
  String get websites_cacheExpire => '缓存过期';

  @override
  String get websites_clearProxyCache => '清理代理缓存';

  @override
  String get websites_composer => 'Composer';

  @override
  String get websites_composerCommand => '命令';

  @override
  String get websites_composerMirror => '镜像地址';

  @override
  String get websites_composerDir => '执行目录';

  @override
  String get websites_composerUser => '运行用户';

  @override
  String get websites_cacheCleared => '代理缓存已清理';

  @override
  String get websites_pushSsl => '推送到从节点';

  @override
  String get websites_nodes => '节点列表';

  @override
  String get websites_mergeGroup => '迁移到分组';

  @override
  String get websites_defaultHtml => '默认页面';

  @override
  String get websites_htmlType => '页面类型';

  @override
  String get websites_htmlContent => 'HTML 内容';

  @override
  String get websites_htmlSaved => '默认页面已保存';

  @override
  String get websites_htmlIndex => 'index.html';

  @override
  String get websites_html404 => '404.html';

  @override
  String get websites_htmlPhp => 'index.php';

  @override
  String get websites_htmlDomain404 => 'domain404.html';

  @override
  String get websites_htmlStop => 'stop/index.html';

  @override
  String get websites_group => '用户组';

  @override
  String get websites_accessAuth => '访问认证';

  @override
  String get websites_username => '用户名';

  @override
  String get websites_password => '密码';

  @override
  String get websites_allowOrigins => '允许来源';

  @override
  String get websites_allowMethods => '允许方法';

  @override
  String get websites_allowHeaders => '允许请求头';

  @override
  String get websites_allowCredentials => '允许携带凭据';

  @override
  String get websites_preflight => '预检缓存';

  @override
  String get websites_leech => '防盗链';

  @override
  String get websites_allowedExtensions => '允许的扩展名';

  @override
  String get websites_returnCode => '拦截响应码';

  @override
  String get websites_blocked => '拦截盗链';

  @override
  String get websites_logEnabled => '记录拦截日志';

  @override
  String get websites_realIp => '真实 IP';

  @override
  String get websites_ipFrom => '可信代理';

  @override
  String get websites_ipHeader => 'IP 请求头';

  @override
  String get websites_ipOther => '其他代理';

  @override
  String get websites_rewriteTemplates => '模板';

  @override
  String get websites_rewriteName => '规则名称';

  @override
  String get websites_rewriteContent => '伪静态规则';

  @override
  String get websites_addRedirect => '新增重定向';

  @override
  String get websites_editRedirect => '编辑重定向';

  @override
  String get websites_deleteRedirect => '删除重定向';

  @override
  String get websites_redirectDeleted => '重定向已删除';

  @override
  String get websites_redirectType => '类型';

  @override
  String get websites_redirectDomain => '域名';

  @override
  String get websites_redirectPath => '路径';

  @override
  String get websites_redirectTarget => '目标地址';

  @override
  String get websites_redirectCode => '状态码';

  @override
  String get websites_keepPath => '保留路径';

  @override
  String get websites_redirectRoot => '重定向根路径';

  @override
  String get websites_noRedirects => '暂无重定向';

  @override
  String get websites_noRedirectsHint => '为该网站添加重定向规则。';

  @override
  String get websites_addProxy => '新增反向代理';

  @override
  String get websites_editProxy => '编辑反向代理';

  @override
  String get websites_proxyName => '代理名称';

  @override
  String get websites_proxyMatch => '匹配路径';

  @override
  String get websites_proxyPass => '上游地址';

  @override
  String get websites_proxyHost => '代理 Host';

  @override
  String get websites_sni => 'SNI';

  @override
  String get websites_sslVerify => '校验上游证书';

  @override
  String get action_saved => '已保存';

  @override
  String get action_loading => '加载中…';

  @override
  String get websites_sslManage => '证书管理';

  @override
  String get websites_sslManageHint => '在这里申请、上传和删除证书，在 SSL 页签绑定。';

  @override
  String websites_sslFallbackName(int id) {
    return '证书 #$id';
  }

  @override
  String get websites_uploadSsl => '上传证书';

  @override
  String get websites_applySsl => '申请证书';

  @override
  String get websites_certificatePem => '证书 PEM';

  @override
  String get websites_privateKeyPem => '私钥 PEM';

  @override
  String get websites_sslUploaded => '证书已上传';

  @override
  String get websites_sslRequested => '证书申请已提交';

  @override
  String get websites_noAcmeAccount => '请先在面板创建 ACME 账号';

  @override
  String get websites_acmeAccount => 'ACME 账号';

  @override
  String get websites_autoRenew => '自动续签';

  @override
  String get websites_deleteSsl => '删除证书';

  @override
  String websites_deleteSslConfirm(String name) {
    return '确定删除 $name 的证书吗？';
  }

  @override
  String get action_upload => '上传';

  @override
  String get websites_changeDatabase => '更换数据库';

  @override
  String websites_currentDatabase(String names) {
    return '当前：$names';
  }

  @override
  String get websites_database => '数据库';

  @override
  String get websites_unbindDatabase => '解除数据库关联';

  @override
  String get apps_upgrade => '升级';

  @override
  String get apps_editParams => '修改参数';

  @override
  String get apps_changePort => '修改端口';

  @override
  String get apps_connInfo => '连接信息';

  @override
  String get apps_ignoreUpdate => '忽略更新';

  @override
  String get apps_uninstall => '卸载';

  @override
  String apps_uninstallHint(String name) {
    return '确定卸载 $name 吗？将停止并移除应用容器。';
  }

  @override
  String get apps_deleteDatabase => '删除数据库';

  @override
  String get apps_deleteBackup => '删除备份';

  @override
  String get apps_deleteImage => '删除镜像';

  @override
  String get apps_forceDelete => '强制删除';

  @override
  String get apps_latestVersion => '已是最新版本';

  @override
  String get apps_backupBeforeUpgrade => '升级前备份';

  @override
  String get apps_pullImage => '拉取最新镜像';

  @override
  String get apps_advancedParams => '高级参数';

  @override
  String get apps_containerName => '容器名称';

  @override
  String get apps_port => '端口';

  @override
  String get databases_advanced => '高级';

  @override
  String get databases_configFile => '配置文件';

  @override
  String get databases_configFileHint => '读取并修改数据库配置';

  @override
  String get databases_slowLog => '慢查询日志';

  @override
  String get databases_slowLogHint => '查看最近的慢查询日志';

  @override
  String get databases_slowLogEmpty => '暂无慢查询日志';

  @override
  String get databases_redis => 'Redis';

  @override
  String get databases_redisConfig => 'Redis 配置';

  @override
  String get databases_redisPassword => 'Redis 密码';

  @override
  String get databases_redisPersistence => 'Redis 持久化';

  @override
  String get backups_create => '新建备份';

  @override
  String get backups_type => '备份类型';

  @override
  String get backups_dbPassword => '数据库密码';

  @override
  String get backups_description => '备注';

  @override
  String get backups_stopBefore => '备份前停止容器';

  @override
  String get backups_startBackup => '开始备份';

  @override
  String get backups_accounts => '备份账号';

  @override
  String get backups_addAccount => '新建备份账号';

  @override
  String get backups_editAccount => '编辑备份账号';

  @override
  String get backups_noAccounts => '暂无备份账号';

  @override
  String get backups_noAccountsHint => '添加账号以远程保存备份。';

  @override
  String get backups_testConnection => '测试连接';

  @override
  String get backups_accountName => '账号名称';

  @override
  String get backups_accountType => '账号类型';

  @override
  String get backups_accessKey => 'Access Key';

  @override
  String get backups_credential => 'Secret Key';

  @override
  String get backups_bucket => 'Bucket';

  @override
  String get backups_backupPath => '备份路径';

  @override
  String get backups_vars => '账号变量';

  @override
  String get backups_rememberAuth => '记住凭据';

  @override
  String get backups_connectionOk => '连接成功';

  @override
  String get backups_connectionFailed => '连接失败';

  @override
  String backups_deleteAccountConfirm(String name) {
    return '确定删除备份账号 $name 吗？';
  }

  @override
  String get runtimes_sync => '同步运行环境';

  @override
  String get runtimes_delete => '删除运行环境';

  @override
  String runtimes_deleteConfirm(String name) {
    return '确定删除运行环境 $name 吗？';
  }

  @override
  String get host_syncKeys => '同步 SSH 密钥';

  @override
  String get panelSettings_oldPassword => '当前密码';

  @override
  String get panelSettings_newPassword => '新密码';

  @override
  String get panelSettings_confirmPassword => '确认密码';

  @override
  String get panelSettings_passwordMismatch => '两次输入的密码不一致';

  @override
  String get panelSettings_portChangeWarning => '修改面板端口会断开当前会话，请确保新端口已在防火墙放行。';

  @override
  String panelSettings_portChanged(int port) {
    return '面板端口已改为 $port';
  }

  @override
  String get panelSettings_apiKeyCopied => 'API Key 已生成并复制';

  @override
  String get panelSettings_snapshots => '快照';

  @override
  String get panelSettings_snapshotsHint => '创建、重建和删除面板快照';

  @override
  String get panelSettings_createSnapshot => '创建快照';

  @override
  String get panelSettings_noSnapshots => '暂无快照';

  @override
  String get panelSettings_noSnapshotsHint => '创建快照以备份面板数据。';

  @override
  String get panelSettings_snapshotName => '快照名称';

  @override
  String get panelSettings_snapshotDescription => '描述';

  @override
  String get panelSettings_recreateSnapshot => '重建快照';

  @override
  String get panelSettings_recreateSnapshotHint => '确定使用当前面板数据重建该快照吗？';

  @override
  String get panelSettings_deleteSnapshotHint => '确定删除该快照及其文件吗？';

  @override
  String get panelSettings_snapshotCreated => '快照任务已提交';

  @override
  String get panelSettings_withDockerConf => '包含 Docker 配置';

  @override
  String get panelSettings_withMonitorData => '包含监控数据';

  @override
  String get panelSettings_withLoginLog => '包含登录日志';

  @override
  String get panelSettings_withOperationLog => '包含操作日志';

  @override
  String get panelSettings_withSystemLog => '包含系统日志';

  @override
  String get panelSettings_withTaskLog => '包含任务日志';

  @override
  String get websites_openRestyPerformance => 'OpenResty 性能';

  @override
  String get websites_openRestyConfig => 'OpenResty 主配置';

  @override
  String get websites_loadConfig => '读取配置';

  @override
  String get apps_syncRemote => '同步远程应用';

  @override
  String get apps_syncLocal => '同步本地应用';

  @override
  String get websites_pathAuth => '路径认证';

  @override
  String get websites_noPathAuth => '暂无路径认证';

  @override
  String get websites_addPathAuth => '新增路径认证';

  @override
  String get websites_editPathAuth => '编辑路径认证';

  @override
  String websites_deletePathAuth(String path) {
    return '确定删除 $path 的认证吗？';
  }

  @override
  String get containers_imageRepos => '镜像仓库';

  @override
  String get containers_addRepo => '新建仓库';

  @override
  String get containers_editRepo => '编辑仓库';

  @override
  String get containers_noRepos => '暂无镜像仓库';

  @override
  String get containers_noReposHint => '添加镜像仓库以拉取和推送镜像。';

  @override
  String get containers_repoUrl => '仓库地址';

  @override
  String get containers_protocol => '协议';

  @override
  String get containers_repoAuth => '需要认证';

  @override
  String get containers_repoPasswordRequired => '请输入仓库密码';

  @override
  String get containers_repoPasswordEditHint => '编辑认证仓库时需要重新输入密码。';

  @override
  String get containers_repoId => '仓库 ID';

  @override
  String get containers_buildImage => '构建镜像';

  @override
  String get containers_exportImage => '导出镜像';

  @override
  String get containers_importImage => '导入镜像';

  @override
  String get containers_pushImage => '推送镜像';

  @override
  String get containers_baseImage => '基础镜像';

  @override
  String get containers_imageArchive => '镜像归档路径';

  @override
  String get databases_variables => '性能变量';

  @override
  String get databases_variablesHint => '读取并修改 MySQL 运行变量';

  @override
  String get databases_redisStatus => 'Redis 状态';

  @override
  String get databases_installRedisCli => '安装 Redis CLI';

  @override
  String get host_terminalSessions => '终端会话';

  @override
  String get host_terminalSessionsHint => '查看并关闭活动 SSH 会话';

  @override
  String get host_closeAllSessions => '全部关闭';

  @override
  String get websites_certificateAccounts => '证书账号';

  @override
  String get websites_addAcme => '新增 ACME 账号';

  @override
  String get websites_email => '邮箱';

  @override
  String get websites_acmeType => 'ACME 类型';

  @override
  String get websites_caDirUrl => 'CA 目录地址';

  @override
  String get websites_useProxy => '使用代理';

  @override
  String get websites_eabKid => 'EAB Kid';

  @override
  String get websites_eabHmacKey => 'EAB HmacKey';

  @override
  String get websites_useEab => '使用 EAB';

  @override
  String get websites_noAcme => '暂无 ACME 账号';

  @override
  String get websites_noAcmeHint => '添加 ACME 账号以申请证书。';

  @override
  String get websites_addDns => '新增 DNS 账号';

  @override
  String get websites_dnsType => 'DNS 服务商';

  @override
  String get websites_authorization => '授权 JSON';

  @override
  String get websites_noDns => '暂无 DNS 账号';

  @override
  String get websites_noDnsHint => '添加 DNS 账号用于 DNS 验证。';

  @override
  String get websites_addCa => '新建 CA';

  @override
  String get websites_commonName => '通用名称';

  @override
  String get websites_country => '国家';

  @override
  String get websites_organization => '组织';

  @override
  String get websites_noCa => '暂无 CA';

  @override
  String get websites_noCaHint => '创建自签 CA 并从中签发证书。';

  @override
  String get websites_obtainCa => '签发证书';

  @override
  String get websites_renewCa => '续签';

  @override
  String get apps_cancelIgnore => '取消忽略更新';

  @override
  String get apps_notIgnored => '该应用未被忽略';

  @override
  String get files_exactSize => '计算精确大小';

  @override
  String get containers_rename => '重命名';

  @override
  String get containers_newName => '新名称';

  @override
  String get containers_checkImageUpdates => '检查镜像更新';

  @override
  String get containers_imageUpdatesDone => '镜像更新检查已启动';

  @override
  String get containers_searchRemote => '搜索远程镜像';

  @override
  String get containers_scheduleImageUpdates => '定时检查镜像更新';

  @override
  String get containers_downloadLog => '下载日志';

  @override
  String get containers_fileBrowser => '容器文件';

  @override
  String get containers_uploadFile => '上传文件';

  @override
  String get containers_fileContent => '文件内容';

  @override
  String get containers_binaryFile => '二进制文件，无法预览';

  @override
  String get containers_parentDir => '上级目录';

  @override
  String get containers_fileDeleted => '文件已删除';

  @override
  String get containers_fileEmpty => '目录为空';

  @override
  String get containers_composeEnv => '编排环境变量';

  @override
  String get containers_pinCompose => '置顶编排';

  @override
  String get containers_unpinCompose => '取消置顶';

  @override
  String get containers_cleanLogs => '清空容器日志';

  @override
  String containers_cleanLogsConfirm(String name) {
    return '确定清空 $name 的日志吗？';
  }

  @override
  String get backups_listBuckets => '列出存储桶';

  @override
  String get backups_refreshToken => '刷新 Token';

  @override
  String get backups_buckets => '存储桶';

  @override
  String get websites_switchPhp => '切换 PHP 版本';

  @override
  String get websites_switchPhpHint => '切换 PHP 运行环境，或改为静态网站';

  @override
  String get websites_staticSite => '静态网站';

  @override
  String get websites_editSsl => '编辑证书';

  @override
  String get logs_clean => '清理日志';

  @override
  String get logs_cleanOperation => '清理操作日志';

  @override
  String get logs_cleanLogin => '清理登录日志';

  @override
  String get logs_cleanConfirm => '选中的日志将被永久清空。';

  @override
  String get logs_exportSsh => '导出 SSH 日志';

  @override
  String get panelSettings_memo => '面板备忘录';

  @override
  String get panelSettings_memoHint => '暂无备忘录';

  @override
  String get panelSettings_memoContentHint => '填写面板备忘录';

  @override
  String logs_exported(String path) {
    return '已导出到 $path';
  }

  @override
  String get websites_saveAsCustomRewrite => '保存为自定义模板';

  @override
  String get websites_checkDns => '检查 DNS';

  @override
  String get alerts_addNotification => '添加通知方式';

  @override
  String get alerts_editNotification => '编辑通知方式';

  @override
  String get alerts_testNotification => '发送测试通知';

  @override
  String get alerts_configContent => '配置内容（JSON）';

  @override
  String get alerts_configInvalid => '配置内容不是合法的 JSON';

  @override
  String get alerts_testSent => '测试通知已发送';

  @override
  String get alerts_testFailed => '测试通知发送失败';

  @override
  String get backups_calculateSizes => '统计备份大小';

  @override
  String get backups_recordCount => '记录数';

  @override
  String get backups_totalSize => '总大小';

  @override
  String get backups_containerHint => '容器名称';

  @override
  String get files_websiteRoot => '网站根目录';

  @override
  String get files_pickOwner => '选择用户或用户组';

  @override
  String get panelSettings_apiConfigUnavailable =>
      '当前 API Key 模式无法安全读取接口白名单，请到面板 Web 端修改。';

  @override
  String get panelSettings_apiInterfaceToggleHint => '允许通过 API 访问面板';

  @override
  String get panelSettings_restoreSnapshot => '恢复快照';

  @override
  String get panelSettings_rollbackSnapshot => '回滚快照';

  @override
  String get panelSettings_snapshotSecret => '备份密码（可选）';

  @override
  String get panelSettings_snapshotRestoreSubmitted => '恢复任务已提交';

  @override
  String get action_continue => '继续';

  @override
  String get panelSettings_importSnapshot => '导入快照';

  @override
  String get panelSettings_snapshotJson => '快照 JSON';

  @override
  String get panelSettings_snapshotJsonInvalid => '快照 JSON 格式无效';

  @override
  String get action_import => '导入';

  @override
  String get databases_status => '运行状态';

  @override
  String files_alreadyExists(String name) {
    return '$name 已存在';
  }

  @override
  String get runtime_extensionPresets => '扩展预设';

  @override
  String get containers_containersUsingImage => '使用此镜像的容器';

  @override
  String get containers_diskUsage => 'Docker 磁盘占用';

  @override
  String get containers_usageContainers => '容器';

  @override
  String get containers_usageImages => '镜像';

  @override
  String get containers_usageVolumes => '数据卷';

  @override
  String get containers_usageBuildCache => '构建缓存';

  @override
  String get databases_remoteInstances => '远程实例';

  @override
  String get databases_addRemote => '添加远程实例';

  @override
  String get databases_editRemote => '编辑远程实例';

  @override
  String get databases_loadDatabases => '加载数据库';

  @override
  String get databases_testConnection => '测试连接';

  @override
  String get databases_connectionOk => '连接成功';

  @override
  String get databases_connectionFailed => '连接失败';

  @override
  String get databases_ssl => '使用 SSL';

  @override
  String get files_checkExistence => '检查是否存在';

  @override
  String get panelSettings_closeMfa => '关闭双因素认证';

  @override
  String get panelSettings_mfaClosed => '双因素认证已关闭';

  @override
  String get panelSettings_resetExpiredPassword => '密码过期重置';

  @override
  String get panelSettings_passwordReset => '密码已重置';

  @override
  String get panelSettings_commandLibrary => '命令库';

  @override
  String get commandLibrary_add => '新建命令';

  @override
  String get commandLibrary_name => '命令名称';

  @override
  String get commandLibrary_command => '命令内容';

  @override
  String get commandLibrary_empty => '暂无命令';

  @override
  String get commandLibrary_tree => '命令树';

  @override
  String get commandLibrary_import => '导入命令';

  @override
  String get commandLibrary_export => '导出命令';

  @override
  String get commandLibrary_imported => '命令已导入';

  @override
  String get commandLibrary_exported => '命令已导出';

  @override
  String get commandLibrary_importEmpty => 'CSV 中没有可导入的命令';

  @override
  String get commandLibrary_copied => '命令已复制';

  @override
  String get scriptLibrary_run => '运行脚本';

  @override
  String get panelSettings_groupManagement => '分组管理';

  @override
  String get group_add => '新建分组';

  @override
  String get group_name => '分组名称';

  @override
  String get group_empty => '暂无分组';

  @override
  String get group_typeScript => '脚本';

  @override
  String get group_typeCommand => '命令';

  @override
  String get group_typeCronjob => '计划任务';

  @override
  String get panelSettings_scriptLibrary => '脚本库';

  @override
  String get scriptLibrary_add => '新建脚本';

  @override
  String get scriptLibrary_name => '脚本名称';

  @override
  String get scriptLibrary_description => '描述';

  @override
  String get scriptLibrary_content => '脚本内容';

  @override
  String get scriptLibrary_interactive => '交互式脚本';

  @override
  String get scriptLibrary_sync => '同步脚本库';

  @override
  String get scriptLibrary_syncStarted => '同步任务已启动';

  @override
  String get scriptLibrary_empty => '暂无脚本';

  @override
  String get panelSettings_mfa => '双因素认证';

  @override
  String get panelSettings_mfaHint => '绑定认证器应用';

  @override
  String get panelSettings_mfaCode => '验证码';

  @override
  String get panelSettings_bindMfa => '绑定';

  @override
  String get panelSettings_passkeys => '通行密钥';

  @override
  String get panelSettings_passkeysHint => '管理已注册的通行密钥';

  @override
  String get panelSettings_noPasskeys => '尚未注册通行密钥';

  @override
  String get websites_downloadSsl => '下载证书';

  @override
  String get websites_downloadCa => '下载 CA';

  @override
  String websites_downloaded(String path) {
    return '已保存到 $path';
  }

  @override
  String get apps_storeSettings => '应用商店设置';

  @override
  String get apps_uninstallDeleteImage => '卸载时删除镜像';

  @override
  String get apps_upgradeBackup => '升级前备份';

  @override
  String get apps_uninstallDeleteBackup => '卸载时删除备份';

  @override
  String get apps_installAllowPort => '安装时检查端口';

  @override
  String get containers_users => '容器用户';

  @override
  String get runtime_scripts => 'package.json 脚本';

  @override
  String get runtime_codeDir => '代码目录';

  @override
  String get supervisor_configFile => 'Supervisor 配置';

  @override
  String get containers_composeTemplates => '编排模板';

  @override
  String get containers_importTemplates => '导入模板';

  @override
  String get containers_templateJsonInvalid => '模板 JSON 必须是数组';

  @override
  String get containers_daemonKeyValue => 'Daemon 键值';

  @override
  String get containers_daemonKey => '键';

  @override
  String get containers_daemonValue => '值';

  @override
  String get runtime_name => '运行环境名称';

  @override
  String get runtime_port => '端口';

  @override
  String get runtime_portInvalid => '请输入有效端口';

  @override
  String get runtime_remark => '备注';

  @override
  String get host_sshConfigFile => 'SSH 配置文件';

  @override
  String get host_sshConfigFileHint => '直接编辑 sshd_config';

  @override
  String get host_sshConfigNotFound => '未找到 SSH 配置文件';

  @override
  String get host_sshConfigWarning => '保存无效配置可能导致 SSH 无法连接。';

  @override
  String get host_sshConfigSaved => 'SSH 配置已保存';

  @override
  String get host_testSsh => '测试 SSH 连接';

  @override
  String get host_testSshHint => '验证地址、端口与凭据';

  @override
  String get websites_viewAccessLog => '查看访问日志';

  @override
  String get websites_viewErrorLog => '查看错误日志';

  @override
  String get websites_liveLogHint => '在应用内查看最新日志';

  @override
  String get websites_descriptionPin => '描述与置顶';

  @override
  String get websites_descriptionPinHint => '设置面板描述与置顶状态';

  @override
  String get websites_description => '描述';

  @override
  String get websites_pin => '置顶';

  @override
  String get websites_copyFromExisting => '从现有网站复制';

  @override
  String get panelSettings_panelSsl => '面板 HTTPS';

  @override
  String get panelSettings_panelSslHint => '配置面板入口的 HTTPS';

  @override
  String get panelSettings_panelSslWarning => '修改面板 HTTPS 可能中断当前会话。';

  @override
  String get panelSettings_panelSslMode => 'SSL 模式';

  @override
  String get panelSettings_panelSslType => '证书来源';

  @override
  String get supervisor_editConfig => '编辑进程配置';

  @override
  String get supervisor_viewOutLog => '查看标准输出日志';

  @override
  String get supervisor_viewErrLog => '查看错误日志';

  @override
  String get backups_restoreFromFile => '从服务器文件恢复';

  @override
  String get backups_restoreFromFileHint => '上传服务器上已有的备份文件后执行恢复。';

  @override
  String get backups_serverFilePath => '服务器文件路径';

  @override
  String get websites_editSource => '编辑源文件';

  @override
  String get runtime_create => '新建运行环境';

  @override
  String get runtime_typeLabel => '类型';

  @override
  String get runtime_image => '镜像';

  @override
  String get runtime_appDetailId => '应用详情 ID';

  @override
  String get runtime_resource => '资源规格';

  @override
  String get runtime_version => '版本';

  @override
  String get runtime_paramsJson => '参数（JSON）';

  @override
  String get runtime_paramsInvalid => '参数必须是 JSON 对象';

  @override
  String get apps_alreadyInstalled => '该应用已安装，请到已安装列表操作。';

  @override
  String common_errorLine(String title, String message) {
    return '$title：$message';
  }

  @override
  String get websites_ssl => 'SSL';

  @override
  String get websites_proxyDeleted => '反向代理已删除';

  @override
  String get websites_proxyRequired => '请填写代理名称和上游地址。';

  @override
  String get websites_requiredFields => '请填写所有必填项。';

  @override
  String get websites_usernameRequired => '启用访问认证时必须填写用户名。';

  @override
  String get apps_cancelIgnoreUpdate => '恢复更新提醒';

  @override
  String get more_runtimesSubtitle => 'PHP / Node / Python';

  @override
  String get more_composeSubtitle => 'docker compose';

  @override
  String get firewall_noMatchingRules => '没有匹配的规则';

  @override
  String get firewall_clearFiltersHint => '调整关键字或清除筛选条件。';

  @override
  String get panelSettings_apiKeyRow => 'API 密钥';

  @override
  String get panelSettings_sslModeEnable => '启用';

  @override
  String get panelSettings_sslModeDisable => '停用';

  @override
  String get panelSettings_sslModeMux => 'Mux';

  @override
  String get panelSettings_sslPaste => '粘贴证书';

  @override
  String get panelSettings_sslSelectExisting => '选择已有证书';

  @override
  String get panelSettings_sslSelfSigned => '自签名';

  @override
  String get panelSettings_languageEn => 'English';

  @override
  String get backups_typeLocal => '本地';

  @override
  String get backups_typeSftp => 'SFTP';

  @override
  String get backups_typeS3 => 'S3';

  @override
  String get backups_typeOss => '阿里云 OSS';

  @override
  String get backups_typeCos => '腾讯云 COS';

  @override
  String get backups_typeMinio => 'MinIO';

  @override
  String get backups_typeOneDrive => 'OneDrive';

  @override
  String get backups_typeWebdav => 'WebDAV';

  @override
  String get backups_typeKodo => '七牛云 Kodo';

  @override
  String get backups_typeUpyun => '又拍云';

  @override
  String get backups_typeAliyun => '阿里云盘';

  @override
  String get backups_typeGoogleDrive => 'Google 云端硬盘';

  @override
  String get runtimes_emptyTitle => '暂无已安装运行时';

  @override
  String get runtime_extensionsEmptyTitle => '暂无可用扩展';

  @override
  String get runtime_modulesEmptyTitle => '暂无已安装模块';

  @override
  String get websites_templatesEmptyTitle => '还没有网站模板';

  @override
  String get websites_templateOutputsEmptyTitle => '暂无生成网站';

  @override
  String get host_sshUnavailableTitle => 'SSH 服务不可用';

  @override
  String get host_disksEmptyTitle => '未检测到磁盘';

  @override
  String get host_diagnosticsEmptyTitle => '暂无诊断数据';

  @override
  String get host_diagSnapshotEmptyTitle => '暂无快照';

  @override
  String get toolbox_ftpEmptyTitle => '暂无 FTP 账号';

  @override
  String get toolbox_sshBanEmptyTitle => '暂无被封禁 IP';

  @override
  String get toolbox_clamScanEmptyTitle => '暂无扫描记录';

  @override
  String get panelSettings_notificationMethodsEmptyTitle => '尚未配置通知方式';

  @override
  String get process_title => '进程管理';

  @override
  String get process_stopRequested => '已发送停止请求';

  @override
  String get process_stopFailed => '停止失败';

  @override
  String get process_searchNamePlaceholder => '搜索进程名';

  @override
  String get process_searchNameOrPortPlaceholder => '搜索进程名或端口';

  @override
  String get process_connectionFailed => '连接失败';

  @override
  String get process_noResults => '无匹配结果';

  @override
  String get process_noData => '暂无数据';

  @override
  String get process_noResultsSubtitle => '尝试修改搜索关键词';

  @override
  String get process_waitingData => '等待数据加载';

  @override
  String get process_connecting => '正在连接进程服务';

  @override
  String get process_readingDetail => '正在读取进程详情';

  @override
  String get process_readFailed => '读取失败';

  @override
  String get process_basicInfo => '基本信息';

  @override
  String get process_user => '用户';

  @override
  String get process_status => '状态';

  @override
  String get process_startTime => '启动时间';

  @override
  String process_threads(int count) {
    return '$count 线程';
  }

  @override
  String get process_threadCount => '线程数';

  @override
  String process_connections(int count) {
    return '$count 连接';
  }

  @override
  String get process_connectionCount => '连接数';

  @override
  String get process_commandLine => '命令行';

  @override
  String get process_cpuDisk => 'CPU / 磁盘';

  @override
  String get process_memory => '内存';

  @override
  String get process_diskRead => '磁盘读取';

  @override
  String get process_diskWrite => '磁盘写入';

  @override
  String get process_memoryDetails => '内存详情';

  @override
  String get process_openFiles => '打开文件';

  @override
  String get process_networkConnections => '网络连接';

  @override
  String get process_environmentVariables => '环境变量';

  @override
  String get process_sort => '排序';

  @override
  String get process_sortCpu => 'CPU 使用率';

  @override
  String get process_sortMemory => '内存';

  @override
  String get process_sortConnections => '连接数';

  @override
  String get process_emptyTitle => '暂无进程';

  @override
  String get terminal_emptySessionsTitle => '暂无终端会话';

  @override
  String get files_historyEmptyTitle => '暂无文件历史';

  @override
  String get files_aiHitsEmptyTitle => '没有匹配文件';

  @override
  String get websites_loadBalanceEmptyTitle => '暂无上游节点';

  @override
  String servers_count(int count) {
    return '$count 个面板';
  }

  @override
  String get servers_sectionConnected => '已连接面板';

  @override
  String get supervisor_sectionProcesses => '守护进程';

  @override
  String get toolbox_timeSection => '时区与时间';

  @override
  String more_appsCount(int count) {
    return '$count 个应用';
  }

  @override
  String more_databasesCount(int count) {
    return '$count 个数据库';
  }

  @override
  String more_cronjobsCount(int count) {
    return '$count 个计划任务';
  }

  @override
  String websites_templateVariableCount(int count) {
    return '$count 个变量';
  }

  @override
  String get log_emptyMessage => '该分类暂时没有日志记录。';

  @override
  String get process_emptyMessage => '服务器当前没有可显示的进程。';

  @override
  String get runtimes_emptyMessage => '从应用商店安装运行时后会显示在这里。';

  @override
  String get logs_searchHint => '搜索日志行';

  @override
  String get logs_raw => '原文';

  @override
  String get logs_rawData => '原始数据';

  @override
  String get logs_structured => '结构化';

  @override
  String get logs_time => '时间';

  @override
  String get logs_startOfFile => '已到文件开头';

  @override
  String logs_exportLoadedCount(int count) {
    return '导出当前已加载 $count 行';
  }

  @override
  String get logs_copyRaw => '复制原始行';

  @override
  String get logs_copied => '已复制';

  @override
  String get logs_status => '状态码';

  @override
  String get logs_method => '方法';

  @override
  String get logs_path => '路径';

  @override
  String get logs_ip => '客户端 IP';

  @override
  String get logs_userAgent => 'User-Agent';

  @override
  String get logs_referer => 'Referer';

  @override
  String get logs_bytes => '响应字节';

  @override
  String get logs_upstream => '上游';

  @override
  String get logs_duration => '耗时';

  @override
  String get logs_follow => '跟随';

  @override
  String get logs_stopFollow => '停止跟随';

  @override
  String get logs_loadEarlier => '加载更早的行';

  @override
  String get logs_noMatches => '没有匹配的日志行';

  @override
  String logs_lineCount(int count) {
    return '$count 行';
  }

  @override
  String logs_matchCount(int count) {
    return '匹配 $count 行';
  }

  @override
  String get logs_following => '跟随中';

  @override
  String get apps_upgradable => '可升级';

  @override
  String get apps_allApps => '全部应用';

  @override
  String get apps_upgradableEmptyTitle => '暂无可用更新';

  @override
  String get apps_upgradableEmptyMessage => '所有已安装应用均为最新版本。';

  @override
  String get logs_system => '系统日志';

  @override
  String get websites_sslStatusReady => '已签发';

  @override
  String get websites_sslStatusApplied => '已部署';

  @override
  String get websites_sslStatusPending => '处理中';

  @override
  String get websites_sslStatusError => '异常';

  @override
  String get app_detail_arch => '架构';

  @override
  String get app_detail_gpu => '显卡支持';

  @override
  String get app_detail_latestVersion => '最新版本';

  @override
  String get app_detail_website => '官网';

  @override
  String get app_detail_github => 'GitHub';

  @override
  String get app_detail_docs => '文档';

  @override
  String get app_detail_intro => '应用介绍';

  @override
  String get logs_cards => '卡片';

  @override
  String get containers_overview_resources => '资源';

  @override
  String get containers_overview_disk => '磁盘占用';

  @override
  String containers_overview_reclaimable(String size) {
    return '可释放 $size';
  }

  @override
  String containers_overview_runningCount(int count) {
    return '运行 $count';
  }

  @override
  String get apps_rebuild => '重建';

  @override
  String get apps_reload => '重载';

  @override
  String get apps_rebuildConfirm => '重建会重新创建容器，未持久化的运行时数据可能丢失。';

  @override
  String get apps_installLog => '安装日志';

  @override
  String get apps_installLogEmpty => '该应用暂无安装日志。';

  @override
  String get host_subtitleOps => 'SSH · 磁盘 · 诊断';

  @override
  String get toolbox_timeSwapDns => '时区 · Swap · DNS';

  @override
  String get supervisor_titleLong => 'Supervisor 守护';

  @override
  String get containers_volumesEmpty => '暂无存储卷';

  @override
  String get containers_volumesEmptyHint => '容器创建的存储卷会显示在这里。';

  @override
  String containers_volumeDeleteConfirm(String name) {
    return '删除存储卷 $name？其中的数据将丢失。';
  }

  @override
  String get files_recycleEnabled => '回收站已开启';

  @override
  String get files_recycleDisabled => '回收站已关闭';

  @override
  String get dashboard_resourceUsage => '资源占用';

  @override
  String get dashboard_swap => 'Swap';

  @override
  String get dashboard_realtimeSpeed => '实时速率';

  @override
  String get dashboard_chartNow => '现在';

  @override
  String dashboard_chartSecondsAgo(int seconds) {
    return '$seconds 秒前';
  }

  @override
  String get dashboard_diskIo => '磁盘 I/O';

  @override
  String get dashboard_read => '读取';

  @override
  String get dashboard_write => '写入';

  @override
  String get dashboard_latency => '延迟';

  @override
  String get dashboard_partitions => '磁盘分区';

  @override
  String get dashboard_hostDetails => '主机详情';

  @override
  String dashboard_coreThreads(int physical, int logical) {
    return '$physical 核 / $logical 线程';
  }

  @override
  String dashboard_latencyValue(String value) {
    return '$value ms/op';
  }

  @override
  String get dashboard_monitorOptions => '监控设备';

  @override
  String get dashboard_monitorDisk => '磁盘 IO';

  @override
  String get dashboard_monitorNetwork => '网络接口';

  @override
  String containers_limitAvailable(int cpu, int memory) {
    return '宿主上限：$cpu 核 · $memory MB';
  }

  @override
  String get alerts_disk => '监控磁盘';

  @override
  String get alerts_diskHint => '选择要监控的挂载路径';

  @override
  String get backups_localDir => '本地目录';

  @override
  String get panelSettings_bindAddress => '网卡地址';

  @override
  String get apps_filterTags => '标签';

  @override
  String get dashboard_monitorAll => '全部';

  @override
  String get toolbox_ftpSystemUser => '系统用户';

  @override
  String get websites_uploadSslFile => '从文件上传';

  @override
  String get websites_uploadSslPaste => '粘贴 PEM';

  @override
  String get websites_selectCertificateFile => '选择证书文件';

  @override
  String get websites_selectPrivateKeyFile => '选择私钥文件';

  @override
  String get websites_openRestyStatus => 'OpenResty 运行状态';

  @override
  String get websites_openRestyActive => '活动连接';

  @override
  String get websites_openRestyRequests => '请求总数';

  @override
  String get websites_openRestyAcceptsHandled => '接收 / 处理';

  @override
  String get panelSettings_previewSnapshot => '预览';

  @override
  String get panelSettings_snapshotContent => '快照内容';

  @override
  String get servers_reorder => '排序';

  @override
  String get servers_reorderHint => '拖动调整服务器顺序';

  @override
  String get websites_organizationUnit => '组织单位';

  @override
  String get websites_province => '省份';

  @override
  String get websites_city => '城市';

  @override
  String get websites_keyType => '密钥类型';

  @override
  String get websites_certPath => '证书路径';

  @override
  String get websites_privateKeyPath => '私钥路径';

  @override
  String get websites_status => '状态';

  @override
  String get ai_title => 'AI 工具';

  @override
  String get ai_models => '模型';

  @override
  String get ai_gpu => 'GPU';

  @override
  String get ai_mcp => 'MCP 服务';

  @override
  String get ai_models_empty => '暂无模型';

  @override
  String get ai_models_empty_hint => '添加 Ollama 模型后显示在这里。';

  @override
  String get ai_gpu_empty => '未检测到 GPU';

  @override
  String get ai_gpu_empty_hint => '检测到支持的设备后会显示 GPU 信息。';

  @override
  String get ai_mcp_empty => '暂无 MCP 服务';

  @override
  String get ai_mcp_empty_hint => '添加 MCP 服务以对外提供工具。';

  @override
  String get ai_model_add => '添加模型';

  @override
  String get ai_model_name => '模型名称';

  @override
  String get ai_model_size => '大小';

  @override
  String get ai_model_status => '状态';

  @override
  String get ai_model_from => '来源';

  @override
  String get ai_model_load => '加载';

  @override
  String get ai_model_unload => '卸载';

  @override
  String get ai_mcp_add => '添加 MCP 服务';

  @override
  String get ai_mcp_name => '服务名称';

  @override
  String get ai_mcp_type => '运行类型';

  @override
  String get ai_mcp_command => '启动命令';

  @override
  String get ai_mcp_container => '容器名称';

  @override
  String get ai_mcp_port => '端口';

  @override
  String get ai_mcp_sse_path => 'SSE 路径';

  @override
  String get ai_mcp_url => '基础 URL';

  @override
  String get ai_mcp_protocol => '输出协议';

  @override
  String get ai_mcp_transport => '传输方式';

  @override
  String get ai_mcp_running => '运行中';

  @override
  String get ai_mcp_stopped => '已停止';

  @override
  String get ai_mcp_start => '启动';

  @override
  String get ai_mcp_stop => '停止';

  @override
  String get ai_mcp_restart => '重启';

  @override
  String get ai_mcp_test => '测试连接';

  @override
  String ai_mcp_delete_confirm(String name) {
    return '删除 MCP 服务 $name？';
  }

  @override
  String get ai_gpu_driver => '驱动';

  @override
  String get ai_gpu_cuda => 'CUDA';

  @override
  String get ai_gpu_memory => '显存';

  @override
  String get ai_gpu_utilization => '利用率';

  @override
  String get ai_gpu_temperature => '温度';

  @override
  String get ai_gpu_processes => '进程';

  @override
  String get ai_mcp_connection_ok => '连接正常';

  @override
  String get ai_mcp_connection_failed => '连接失败';

  @override
  String get databases_redisCommand => 'Redis 命令行';

  @override
  String get ai_subtitle => '模型 · GPU · MCP';

  @override
  String get ai_mcp_detail => '详情';

  @override
  String get ai_mcp_environments => '环境变量';

  @override
  String get ai_mcp_volumes => '存储卷';

  @override
  String get ai_mcp_env_hint => '每行一个 KEY=VALUE';

  @override
  String get ai_mcp_volume_hint => '每行一个 source:target';

  @override
  String get ai_mcp_domain => 'MCP 域名';

  @override
  String get ai_mcp_bind_domain => '绑定域名';

  @override
  String get ai_mcp_update_domain => '更新域名';

  @override
  String get ai_mcp_ssl_id => 'SSL ID';

  @override
  String get ai_mcp_ip_list => '允许的 IP';

  @override
  String get ai_mcp_conn_url => '连接地址';

  @override
  String get ai_mcp_sync_status => '同步状态';

  @override
  String get ai_accounts => '模型账户';

  @override
  String get ai_agents => 'Agent';

  @override
  String get ai_accounts_empty => '暂无模型账户';

  @override
  String get ai_accounts_empty_hint => '添加模型提供商账户后即可使用。';

  @override
  String get ai_agents_empty => '暂无 Agent';

  @override
  String get ai_agents_empty_hint => '安装后的 Agent 会显示在这里。';

  @override
  String get ai_account_provider => '提供商';

  @override
  String get ai_account_verified => '已验证';

  @override
  String get ai_account_unverified => '未验证';

  @override
  String get ai_agent_status => '状态';

  @override
  String get ai_agent_model => '模型';

  @override
  String get ai_agent_website => '网站';

  @override
  String get ai_agent_token_reset => '重置 Token';

  @override
  String get ai_agent_remark => '备注';

  @override
  String ai_agent_delete_confirm(String name) {
    return '删除 Agent $name？';
  }

  @override
  String get ai_agent_upgradable => '可升级';

  @override
  String get ai_account_add => '添加模型账户';

  @override
  String get ai_account_models => '模型管理';

  @override
  String get ai_model_id => '模型 ID';

  @override
  String get ai_model_verify => '设为验证模型';

  @override
  String get ai_model_verified => '验证模型';

  @override
  String get ai_account_verify => '验证账号';

  @override
  String get ai_account_edit => '编辑模型账户';

  @override
  String get ai_account_name => '账户名称';

  @override
  String get ai_account_api_key => 'API Key';

  @override
  String get ai_account_base_url => '基础 URL';

  @override
  String get ai_account_api_type => 'API 类型';

  @override
  String get ai_account_verify_model => '验证模型';

  @override
  String get ai_account_validate => '校验可用性';

  @override
  String get ai_account_remember_key => '记住 API Key';

  @override
  String get ai_account_remark => '备注';

  @override
  String get ai_agent_model_config => '模型配置';

  @override
  String get ai_agent_fallbacks => '备用模型';

  @override
  String get ai_agent_add => '添加 Agent';

  @override
  String get ai_agent_type => 'Agent 类型';

  @override
  String get ai_agent_version => '版本';

  @override
  String get ai_agent_port => 'WebUI 端口';

  @override
  String get ai_agent_access_host => '访问地址';

  @override
  String get ai_agent_username => '面板用户名';

  @override
  String get ai_agent_password => '面板密码';

  @override
  String get ai_agent_bind_website => '绑定网站';

  @override
  String get ai_agent_unbind_website => '解绑网站';

  @override
  String get ai_agent_select_website => '选择网站';

  @override
  String get ai_agent_roles => '角色';

  @override
  String get ai_agent_channels => '渠道';

  @override
  String get ai_agent_roles_empty => '暂无角色';

  @override
  String get ai_agent_channels_empty => '暂无渠道';

  @override
  String ai_agent_delete_role_confirm(String name) {
    return '删除角色 $name？';
  }

  @override
  String get ai_agent_bound => '已绑定';

  @override
  String get ai_agent_unbound => '未绑定';

  @override
  String get ai_agent_role_add => '添加角色';

  @override
  String get ai_agent_binding_channel => '渠道';

  @override
  String get ai_agent_account_id => '账户 ID';

  @override
  String get ai_agent_role_name => '角色名称';

  @override
  String get ai_agent_bind_channel => '绑定渠道';

  @override
  String get ai_agent_unbind_channel => '解绑渠道';

  @override
  String get ai_agent_feishu => '飞书渠道';

  @override
  String get ai_agent_channel_enabled => '启用';

  @override
  String get ai_agent_group_policy => '群组策略';

  @override
  String get ai_agent_require_mention => '需要 @ 提及';

  @override
  String get ai_agent_streaming => '流式回复';

  @override
  String get ai_agent_thread_session => '话题会话';

  @override
  String get ai_agent_connection_mode => '连接方式';

  @override
  String get ai_agent_bots => '机器人';

  @override
  String get ai_agent_channel_saved => '渠道设置已保存';

  @override
  String get ai_agent_channel_config => '渠道配置';

  @override
  String get ai_agent_channel_json => '渠道 JSON';

  @override
  String get ai_agent_channel_json_invalid => '渠道 JSON 格式错误';

  @override
  String get ai_agent_channel_json_hint => '编辑面板返回的 JSON，保存时会自动补上 agentId。';

  @override
  String get ai_agent_channel_delete => '删除渠道配置';

  @override
  String ai_agent_channel_delete_confirm(String channel) {
    return '删除该 Agent 的 $channel 配置？';
  }

  @override
  String get databases_redisKeys => '键浏览';

  @override
  String get ai_agent_weixin_login => '微信扫码登录';

  @override
  String get ai_agent_weixin_login_hint => '扫描任务日志中的二维码完成微信连接。';

  @override
  String get websites_basicConfigHint => '域名、目录、端口、默认文档';

  @override
  String get websites_securityHint => '认证、CORS、防盗链、真实 IP';

  @override
  String get websites_rewriteHint => '伪静态规则';

  @override
  String get websites_redirectHint => '跳转规则';

  @override
  String get websites_proxyHint => '把域名转发到已有服务';

  @override
  String get websites_staticHint => 'HTML / CSS / JS 直接托管';

  @override
  String get websites_runtimeHint =>
      'PHP / Java / Node.js / Go / Python / .NET';

  @override
  String get websites_tunnel => 'TCP/UDP 代理';

  @override
  String get websites_tunnelHint => '四层转发，不走 HTTP';

  @override
  String get websites_port => '端口';

  @override
  String get websites_protocol => '协议';

  @override
  String get websites_enableSsl => '启用 SSL';

  @override
  String get websites_ipv6 => 'IPv6';

  @override
  String websites_relativeDir(Object path) {
    return '相对主目录：$path';
  }

  @override
  String get websites_createSuccess => '网站创建成功';

  @override
  String get websites_sslRequired => '请选择证书';

  @override
  String get websites_menu => '菜单';

  @override
  String get websites_openRestyNotInstalled => 'OpenResty 未安装';

  @override
  String get websites_openRestyStopped => 'OpenResty 已停止';

  @override
  String get websites_openRestyInstall => '前往应用商店安装';

  @override
  String get websites_openRestyService => '服务';

  @override
  String get websites_openRestyStart => '启动';

  @override
  String get websites_openRestyStop => '停止';

  @override
  String get websites_openRestyRestart => '重启';

  @override
  String get websites_openRestyReload => '重载';

  @override
  String get websites_serverNamesHash => '服务器名称哈希桶大小';

  @override
  String get websites_clientHeaderBuffer => '客户端请求头缓冲区';

  @override
  String get websites_maxBodySize => '最大上传文件';

  @override
  String get websites_keepaliveTimeout => '长连接超时';

  @override
  String get websites_gzip => '启用压缩';

  @override
  String get websites_gzipMinLength => '最小压缩文件';

  @override
  String get websites_gzipCompLevel => '压缩级别';

  @override
  String get websites_openRestyLogs => 'OpenResty 日志';

  @override
  String get websites_openRestyConfigFile => '主配置';

  @override
  String get websites_openRestyPerformanceTitle => '性能调整';

  @override
  String get websites_createProxyTitle => '新建反向代理';

  @override
  String get websites_createStaticTitle => '新建静态网站';

  @override
  String get websites_createRuntimeTitle => '新建运行环境';

  @override
  String get websites_createStreamTitle => '新建 TCP-UDP 代理';

  @override
  String get websites_openRestyReading => '正在读取';

  @override
  String get websites_openRestyWriting => '正在写入';

  @override
  String get websites_openRestyWaiting => '等待中';

  @override
  String get websites_openRestyServiceHint => '请先到服务菜单启动 OpenResty。';

  @override
  String get websites_openRestyInstallHint => '请先安装 OpenResty 后再使用全局配置。';

  @override
  String websites_openRestyServiceConfirm(Object action) {
    return '确认对 OpenResty 执行「$action」？';
  }

  @override
  String get websites_createDb => '创建数据库';

  @override
  String get websites_dbName => '数据库名';

  @override
  String get websites_enableFtp => '创建 FTP';

  @override
  String get websites_ftpUser => 'FTP 用户名';

  @override
  String get websites_ftpPassword => 'FTP 密码';

  @override
  String get common_success => '成功';

  @override
  String get common_failed => '失败';

  @override
  String get common_unknown => '未知';

  @override
  String get logs_source => '模块';

  @override
  String get logs_address => '归属地';

  @override
  String get logs_device => '设备';

  @override
  String get taskLog_copy => '复制日志';

  @override
  String get taskLog_copied => '已复制';

  @override
  String get taskLog_emptyTitle => '暂无日志';

  @override
  String get taskLog_readFailedTitle => '读取任务日志失败';

  @override
  String get taskLog_executing => '执行中';

  @override
  String get taskLog_expired => '该任务的日志已被清理';

  @override
  String taskLog_lines(int count) {
    return '$count 行';
  }

  @override
  String get common_custom => '自定义';

  @override
  String get ai_channel_qqBot => 'QQ 机器人';

  @override
  String get ai_channel_weixin => '微信';

  @override
  String get error_wsPreflightFailed => '实时连接建立失败';

  @override
  String get error_wsPreflightTimeout => '实时连接超时';

  @override
  String get runtimes_packageManager => '包管理器';

  @override
  String get websites_sslId => 'SSL ID';

  @override
  String get ai_mcp_gatewayImage => '网关镜像';

  @override
  String get common_installing => '安装中';

  @override
  String get common_restarting => '重启中';

  @override
  String get common_paused => '已暂停';

  @override
  String get common_abnormal => '异常';

  @override
  String get logs_authMode => '认证方式';

  @override
  String get logs_user => '用户';

  @override
  String get logs_apiKey => 'API Key';

  @override
  String get logs_message => '错误信息';

  @override
  String get common_removing => '删除中';

  @override
  String get logs_result => '结果';

  @override
  String get ai_agent_plugins => '插件管理';

  @override
  String get ai_agent_skills => '技能管理';

  @override
  String get ai_plugin_installed => '已安装插件';

  @override
  String get ai_plugin_market => '插件市场';

  @override
  String get ai_plugin_searchHint => '搜索插件';

  @override
  String get ai_plugin_enable => '启用';

  @override
  String get ai_plugin_disable => '停用';

  @override
  String get ai_plugin_version => '版本';

  @override
  String get ai_plugin_install => '安装';

  @override
  String get ai_plugin_empty => '暂无已安装插件';

  @override
  String get ai_plugin_noResults => '没有匹配的插件';

  @override
  String get ai_skill_installed => '已安装技能';

  @override
  String get ai_skill_market => '技能市场';

  @override
  String get ai_skill_searchHint => '搜索技能';

  @override
  String get ai_skill_source => '来源';

  @override
  String get ai_skill_install => '安装';

  @override
  String get ai_skill_uninstall => '卸载';

  @override
  String get ai_skill_empty => '暂无已安装技能';

  @override
  String get ai_skill_noResults => '没有匹配的技能';

  @override
  String get ai_model_syncAccount => '同步到账号';

  @override
  String get ai_model_recreate => '重新创建';

  @override
  String get ai_model_baseUrlType => '地址类型';

  @override
  String get ai_model_baseUrl => '基础地址';

  @override
  String get ai_gpu_monitor => 'GPU 监控';

  @override
  String get ai_gpu_benchmark => '基准来源';

  @override
  String get ai_gpu_benchmarkEmpty => '暂无基准来源';

  @override
  String get ai_gpu_utilizationChart => 'GPU 使用率';

  @override
  String get ai_gpu_memoryChart => '显存使用';

  @override
  String get ai_model_baseUrlContainer => '容器地址';

  @override
  String get ai_model_baseUrlLocalhost => '本机地址';

  @override
  String get ai_model_baseUrlSystemIp => '面板 IP';

  @override
  String get ai_model_baseUrlCustom => '自定义';

  @override
  String get ai_skill_sourceOfficial => '官方';

  @override
  String get ai_skill_sourceClawhubGlobal => 'ClawHub 全球';

  @override
  String get ai_skill_sourceClawhubCn => 'ClawHub 中国';

  @override
  String get ai_skill_sourceSkillhub => 'SkillHub';

  @override
  String get ai_skill_sourceSkillsSh => 'skills.sh';

  @override
  String get ai_skill_sourceLocalHub => '本地技能库';

  @override
  String get ai_vllm_monitor => 'vLLM 监控';

  @override
  String get ai_vllm_app => 'vLLM 应用';

  @override
  String get ai_vllm_noApps => '未找到 vLLM 应用';

  @override
  String get ai_vllm_samples => '样本数';

  @override
  String get ai_vllm_running => '运行中请求';

  @override
  String get ai_vllm_waiting => '等待请求';

  @override
  String get ai_vllm_cache => '缓存使用率';

  @override
  String get ai_agent_sessions => '对话会话';

  @override
  String get ai_session_rename => '重命名会话';

  @override
  String get ai_session_delete => '删除会话';

  @override
  String get ai_agent_batch => '批量操作';

  @override
  String get ai_batch_type => '应用类型';

  @override
  String get ai_batch_operate => '操作';

  @override
  String get ai_batch_start => '启动';

  @override
  String get ai_batch_stop => '停止';

  @override
  String get ai_batch_restart => '重启';

  @override
  String get ai_batch_delete => '删除';

  @override
  String get ai_batch_force => '强制删除';

  @override
  String ai_batch_result(int success, int skipped) {
    return '成功 $success 个，跳过 $skipped 个';
  }

  @override
  String get ai_agent_overview => '智能体概览';

  @override
  String get ai_vllm_clean => '清理监控数据';

  @override
  String get dashboard_nodeInfo => '节点信息';

  @override
  String get dashboard_quickJumps => '快速跳转';

  @override
  String get dashboard_manageQuick => '管理快速跳转与目录';

  @override
  String get dashboard_quickDirectories => '快捷目录';

  @override
  String get dashboard_quickDirectoryPath => '目录路径';

  @override
  String get dashboard_quickDirectoryAlias => '别名';

  @override
  String get dashboard_launcher => '应用启动器';

  @override
  String get dashboard_manageLauncher => '管理启动器';

  @override
  String get dashboard_topCpu => 'CPU 占用排行';

  @override
  String get dashboard_topMem => '内存占用排行';

  @override
  String get dashboard_noData => '暂无数据';

  @override
  String get dashboard_appInstalled => '已安装';

  @override
  String get dashboard_appNotInstalled => '未安装';

  @override
  String get dashboard_addQuickDirectory => '添加快捷目录';

  @override
  String get dashboard_editQuickDirectory => '编辑快捷目录';

  @override
  String get files_openShare => '打开分享';

  @override
  String get backups_editDescription => '编辑描述';

  @override
  String get backups_snapshotFiles => '快照文件';

  @override
  String get backups_noSnapshotFiles => '暂无快照文件';

  @override
  String get cronjobs_nextRun => '下次执行';

  @override
  String get cronjobs_updateGroup => '修改分组';

  @override
  String get apps_checkUpdates => '检查商店更新';

  @override
  String get apps_storeCanUpdate => '应用商店有可用更新';

  @override
  String get apps_storeLatest => '应用商店已是最新';

  @override
  String get apps_editWebUi => '编辑 WebUI 地址';

  @override
  String get apps_webUi => 'WebUI 地址';

  @override
  String get alerts_clamScans => 'Clam 扫描';

  @override
  String get alerts_cronjobTargets => '计划任务';

  @override
  String get alerts_targetsEmpty => '暂无可关联的告警对象';

  @override
  String alerts_targetPath(String path) {
    return '路径：$path';
  }

  @override
  String alerts_targetType(String type) {
    return '类型：$type';
  }

  @override
  String get host_sshLogs => 'SSH 登录日志';

  @override
  String get host_sshLogsHint => '查看并筛选 SSH 登录记录';

  @override
  String get host_sshLogInfo => '关键词';

  @override
  String get host_sshLogInfoHint => '用户名、IP 或消息';

  @override
  String get host_sshLogStatus => '状态';

  @override
  String get host_sshLogAll => '全部';

  @override
  String get host_sshLogSuccess => '成功';

  @override
  String get host_sshLogFailed => '失败';

  @override
  String get host_sshLogRange => '时间范围';

  @override
  String host_sshLogDays(String days) {
    return '$days 天';
  }

  @override
  String get host_sshLogEmpty => '没有符合条件的 SSH 登录日志';

  @override
  String get host_sshLogExport => '导出日志';

  @override
  String host_sshLogExported(String path) {
    return '日志已导出到 $path';
  }

  @override
  String get host_sshLogSearch => '查询';

  @override
  String get ai_batch_operation => '批量启停';

  @override
  String get ai_batch_install => '批量安装';

  @override
  String get ai_batch_upgrade => '批量升级';

  @override
  String get ai_batch_version => '目标版本';

  @override
  String get ai_batch_backup => '升级前备份';

  @override
  String get ai_batch_pullImage => '拉取镜像';

  @override
  String get ai_batch_port => 'WebUI 端口';

  @override
  String get ai_batch_name => '名称（留空自动生成）';

  @override
  String get ai_agent_security => '安全配置';

  @override
  String get ai_agent_security_origins => '允许来源';

  @override
  String get ai_agent_security_hint => '多个来源用逗号分隔';

  @override
  String get ai_agent_config_file => 'Agent 配置文件';

  @override
  String get ai_agent_config_file_hint => '直接编辑渠道配置文件';

  @override
  String get ai_domain => 'AI 域名绑定';

  @override
  String get ai_domain_name => '域名';

  @override
  String get ai_domain_ssl => 'SSL ID';

  @override
  String get ai_domain_website => '网站 ID';

  @override
  String get ai_domain_ipList => '允许 IP';

  @override
  String get ai_domain_hint => '多个 IP 用逗号分隔';

  @override
  String get ai_domain_noApp => '未找到已安装的 Ollama 应用';

  @override
  String ai_domain_bound(String domain) {
    return '已绑定域名：$domain';
  }

  @override
  String get ai_domain_saved => '域名配置已保存';

  @override
  String get files_batchMove => '批量移动/复制';

  @override
  String get files_pickFromTree => '从目录树选择';

  @override
  String get vm_title => '虚拟机';

  @override
  String get vm_subtitle => 'KVM 虚拟机管理';

  @override
  String get vm_environment => '运行环境';

  @override
  String get vm_envReady => '运行环境就绪';

  @override
  String get vm_envNotReady => '运行环境未就绪';

  @override
  String get vm_enable => '启用运行环境';

  @override
  String get vm_enabled => '运行环境已启用';

  @override
  String get vm_arch => '架构';

  @override
  String get vm_kvm => 'KVM';

  @override
  String get vm_libvirt => 'libvirt';

  @override
  String get vm_storage => '存储';

  @override
  String get vm_empty => '暂无虚拟机';

  @override
  String get vm_emptyHint => '创建虚拟机需要先启用 KVM 运行环境';

  @override
  String get vm_create => '新建虚拟机';

  @override
  String get vm_update => '编辑虚拟机';

  @override
  String get vm_name => '名称';

  @override
  String get vm_cpu => 'CPU 核心';

  @override
  String get vm_memory => '内存（MB）';

  @override
  String get vm_disk => '磁盘（GB）';

  @override
  String get vm_network => '网络';

  @override
  String get vm_osType => '系统类型';

  @override
  String get vm_description => '描述';

  @override
  String get vm_start => '启动';

  @override
  String get vm_shutdown => '关机';

  @override
  String get vm_reboot => '重启';

  @override
  String get vm_destroy => '强制停止';

  @override
  String get vm_suspend => '挂起';

  @override
  String get vm_resume => '恢复';

  @override
  String get vm_delete => '删除虚拟机';

  @override
  String get vm_rename => '重命名';

  @override
  String get vm_newName => '新名称';

  @override
  String get vm_stats => '运行状态';

  @override
  String get vm_snapshots => '快照';

  @override
  String get vm_snapshotCreate => '创建快照';

  @override
  String get vm_snapshotName => '快照名称';

  @override
  String get vm_snapshotRecover => '恢复快照';

  @override
  String get vm_snapshotDelete => '删除快照';

  @override
  String get vm_snapshotEmpty => '暂无快照';

  @override
  String get vm_needEnv => '请先启用虚拟机运行环境';

  @override
  String vm_confirmDelete(String name) {
    return '删除虚拟机 $name？';
  }

  @override
  String get vm_forceDelete => '强制删除';

  @override
  String get vm_startAfterCreate => '创建后启动';

  @override
  String get vm_autoStart => '开机自启';

  @override
  String vm_limit(String limit) {
    return '配额 $limit 台';
  }

  @override
  String get vm_osOther => '其他';

  @override
  String get vm_sync => '同步虚拟机';

  @override
  String get vm_storagePool => '存储池';

  @override
  String get vm_template => '模板（可选）';

  @override
  String get vm_osLinux => 'Linux';

  @override
  String get vm_osWindows => 'Windows';

  @override
  String get ai_account_discover => '发现模型';

  @override
  String get ai_account_discover_empty => '未发现可用模型';

  @override
  String ai_account_discover_result(String count) {
    return '发现 $count 个模型';
  }

  @override
  String get ai_channel_plugins => '渠道插件';

  @override
  String get ai_channel_installed => '已安装';

  @override
  String get ai_channel_notInstalled => '未安装';

  @override
  String ai_channel_upgradable(String version) {
    return '可升级到 $version';
  }

  @override
  String get ai_channel_install => '安装插件';

  @override
  String get ai_channel_upgrade => '升级插件';

  @override
  String get ai_channel_uninstall => '卸载插件';

  @override
  String get vm_resources => '资源管理';

  @override
  String get vm_networks => '网络';

  @override
  String get vm_storages => '存储';

  @override
  String get vm_templates => '模板';

  @override
  String get vm_isos => 'ISO 镜像';

  @override
  String get vm_type => '类型';

  @override
  String get vm_path => '路径';

  @override
  String get vm_cidr => '网段';

  @override
  String get vm_gateway => '网关';

  @override
  String get vm_sourceInterface => '源网卡';

  @override
  String get vm_templateName => '模板名称';

  @override
  String get vm_sourceVm => '源虚拟机';

  @override
  String get vm_isoType => '镜像类型';

  @override
  String get vm_resourceEmpty => '暂无资源';

  @override
  String vm_deleteResource(String name) {
    return '删除 $name？';
  }

  @override
  String get vm_deleteFile => '同时删除文件';

  @override
  String get vm_isoImage => 'ISO 镜像';

  @override
  String get vm_isoDisk => '磁盘';

  @override
  String get vm_netNat => 'NAT';

  @override
  String get vm_netBridge => '桥接';

  @override
  String get vm_netMacvtap => 'Macvtap';

  @override
  String get ai_channel_pairing => '配对审批';

  @override
  String get ai_channel_pairingCode => '配对码';

  @override
  String get ai_channel_pairingAccount => '账号 ID（可选）';

  @override
  String get ai_channel_pairingApproved => '配对已通过';

  @override
  String get ai_channel_feishu => '飞书';

  @override
  String get ai_channel_telegram => 'Telegram';

  @override
  String get ai_channel_discord => 'Discord';

  @override
  String get ai_channel_wecom => '企业微信';

  @override
  String get ai_channel_qqbot => 'QQ 机器人';

  @override
  String get ai_channel_dingtalk => '钉钉';

  @override
  String get vm_console => '控制台';

  @override
  String get vm_consoleConnecting => '正在连接控制台…';

  @override
  String get vm_consoleFailed => '控制台连接失败';

  @override
  String get vm_consoleHint => '拖动操作鼠标，使用键盘输入';

  @override
  String get vm_consoleDisconnected => '控制台连接已断开';

  @override
  String get websites_clearLog => '清空日志';

  @override
  String get websites_logType => '日志类型';

  @override
  String get websites_lbEditFile => '编辑源文件';

  @override
  String get websites_lbFileHint => '直接编辑负载均衡配置内容';

  @override
  String get websites_streamPorts => '监听端口';

  @override
  String get websites_streamName => '上游名称';

  @override
  String get websites_streamAlgorithm => '调度算法';

  @override
  String get websites_streamServer => '后端地址';

  @override
  String get websites_streamUdp => 'UDP 转发';

  @override
  String get websites_lbRoundRobin => '轮询';

  @override
  String get websites_lbLeastConnections => '最少连接';

  @override
  String get websites_lbIpHashShort => 'IP 哈希';

  @override
  String get websites_parentWebsite => '父站点';

  @override
  String get websites_subsitePath => '子站目录';

  @override
  String get websites_deploymentApp => '部署应用';

  @override
  String get websites_templatePreview => '预览模板';

  @override
  String get websites_deploymentRunning => '应用运行正常，可创建站点';

  @override
  String get websites_deploymentStopped => '应用未运行，建议先启动应用';

  @override
  String get websites_templatePreviewResult => '预览结果';

  @override
  String get websites_templatePreviewFailed => '暂无预览结果';

  @override
  String get websites_templateOutputDetail => '输出详情';

  @override
  String get websites_templateOutputTemplate => '来源模板';

  @override
  String get websites_templateOutputVariables => '变量值';

  @override
  String get websites_templateOutputCreatedAt => '创建时间';

  @override
  String get websites_templateOutputPath => '输出路径';

  @override
  String get panelSettings_aiSettings => 'AI 设置';

  @override
  String get panelSettings_aiSettingsHint => '终端与文件管理 AI 助手';

  @override
  String get panelSettings_terminalAi => '终端 AI';

  @override
  String get panelSettings_fileAi => '文件管理 AI';

  @override
  String get panelSettings_aiEnabled => '启用 AI';

  @override
  String get panelSettings_aiPrefix => '触发前缀';

  @override
  String get panelSettings_aiAccount => 'AI 账号 ID';

  @override
  String get panelSettings_aiAccountHint => '输入已配置的 AI 账号 ID';

  @override
  String get panelSettings_aiRiskCommands => '风险命令提示词';

  @override
  String get panelSettings_aiRiskCommandsHint => '描述需要拦截的高风险命令';

  @override
  String get panelSettings_fileHistory => '文件历史';

  @override
  String get panelSettings_fileHistoryHint => '配置文件修改的历史版本与配额';

  @override
  String get panelSettings_fileHistoryEnable => '启用文件历史';

  @override
  String get panelSettings_fileHistoryMaxPerPath => '每路径保留数量';

  @override
  String get panelSettings_fileHistoryQuota => '磁盘配额（MB）';

  @override
  String get panelSettings_localSsh => '本地 SSH 连接';

  @override
  String get panelSettings_localSshHint => '面板所在主机的 SSH 登录信息';

  @override
  String get panelSettings_testConnection => '测试连接';

  @override
  String get panelSettings_sshCheckOk => 'SSH 连接正常';

  @override
  String get panelSettings_sshRequired => '请填写地址和用户名';

  @override
  String get panelSettings_sshAddress => '地址';

  @override
  String get panelSettings_sshPort => '端口';

  @override
  String get panelSettings_sshUser => '用户名';

  @override
  String get panelSettings_sshAuthMode => '认证方式';

  @override
  String get panelSettings_sshAuthPassword => '密码';

  @override
  String get panelSettings_sshAuthKey => '密钥';

  @override
  String get panelSettings_sshPassword => '密码';

  @override
  String get panelSettings_sshPrivateKey => '私钥';

  @override
  String get panelSettings_sshPassPhrase => '私钥口令';

  @override
  String get panelSettings_defaultSshConn => '默认终端连接';

  @override
  String get panelSettings_defaultSshConnHint => '打开终端时默认使用的连接';

  @override
  String get panelSettings_defaultSshConnPlaceholder => '输入连接名称或地址';

  @override
  String get panelSettings_resetMenu => '恢复默认菜单';

  @override
  String get panelSettings_resetMenuHint => '将面板菜单恢复为默认显示';

  @override
  String get panelSettings_resetMenuConfirm => '确定要恢复默认菜单吗？';

  @override
  String get websites_openRestyModules => 'OpenResty 模块';

  @override
  String get websites_openRestyModuleAdd => '添加模块';

  @override
  String get websites_openRestyModuleDelete => '删除模块';

  @override
  String websites_openRestyModuleDeleteConfirm(Object name) {
    return '确定删除模块 $name 吗？';
  }

  @override
  String get websites_openRestyModuleEmpty => '暂无自定义模块';

  @override
  String get websites_openRestyModuleName => '模块名称';

  @override
  String get websites_openRestyModuleProvider => '来源';

  @override
  String get websites_openRestyModuleBuildMode => '构建方式';

  @override
  String get websites_openRestyModuleLoadOrder => '加载顺序';

  @override
  String get websites_openRestyModulePackages => '依赖包';

  @override
  String get websites_openRestyModuleParams => '编译参数';

  @override
  String get websites_openRestyModuleScript => '构建脚本';

  @override
  String get websites_openRestyBuild => '构建 OpenResty';

  @override
  String get websites_openRestyBuildHint => '选择模块并触发重新编译，任务在后台执行';

  @override
  String get websites_openRestyBuildModules => '参与构建的模块';

  @override
  String get websites_openRestyMirror => '下载镜像地址';

  @override
  String get websites_openRestyForce => '强制重新构建';

  @override
  String get websites_openRestyBuildSubmitted => '构建任务已提交';

  @override
  String get websites_openRestyHttps => '默认 HTTPS';

  @override
  String get websites_openRestyHttpsHint => '控制 OpenResty 默认站点的 HTTPS 行为';

  @override
  String get websites_openRestyHttpsReject => '拒绝未匹配的 SSL 握手';

  @override
  String get logs_systemServices => '系统服务日志';

  @override
  String get logs_systemFiles => '日志文件';

  @override
  String get logs_service => '服务';

  @override
  String get logs_serviceAll => '全部服务';

  @override
  String get logs_priority => '日志级别';

  @override
  String get logs_priorityAll => '全部级别';

  @override
  String get logs_keyword => '关键词';

  @override
  String get logs_loadMore => '加载更多';

  @override
  String get logs_noSystemLog => '暂无系统日志';

  @override
  String get toolbox_updateVirusDatabase => '更新病毒库';

  @override
  String get toolbox_updateVirusDatabaseHint => '获取最新的 ClamAV 病毒特征库';

  @override
  String get toolbox_enableScan => '启用扫描规则';

  @override
  String get toolbox_disableScan => '停用扫描规则';

  @override
  String get toolbox_clamConfigFile => '扫描配置文件';

  @override
  String get toolbox_ftpEdit => '编辑 FTP 账户';

  @override
  String get toolbox_ftpPasswordKeep => '留空表示不修改密码';

  @override
  String get toolbox_ftpStatus => '状态';

  @override
  String get toolbox_ftpService => 'FTP 服务操作';

  @override
  String get toolbox_ftpStart => '启动';

  @override
  String get toolbox_ftpStop => '停止';

  @override
  String get toolbox_ftpRestart => '重启';

  @override
  String get toolbox_ftpReload => '重载';

  @override
  String get toolbox_ftpSync => '同步 FTP 账户';

  @override
  String get toolbox_ftpSyncDone => 'FTP 账户已同步';

  @override
  String get toolbox_ftpLogs => 'FTP 操作日志';

  @override
  String get toolbox_ftpLogEmpty => '暂无操作日志';

  @override
  String get toolbox_fail2banConfFile => 'Fail2ban 配置文件';

  @override
  String get toolbox_fail2banConfFileHint => '按 jail 配置查看与整文件更新';

  @override
  String get panelSettings_panelUpgrade => '面板升级';

  @override
  String get panelSettings_panelUpgradeHint => '检查并安装 1Panel 新版本';

  @override
  String get panelSettings_upgradeAvailable => '发现新版本';

  @override
  String get panelSettings_upToDate => '已是最新版本';

  @override
  String panelSettings_upgradeTo(Object version) {
    return '升级到 $version';
  }

  @override
  String panelSettings_upgradeConfirm(Object version) {
    return '面板将升级到 $version，升级期间服务会短暂中断。';
  }

  @override
  String get panelSettings_upgradeSubmitted => '升级任务已提交';

  @override
  String get panelSettings_latestVersion => '最新版本';

  @override
  String get panelSettings_testVersion => '测试版本';

  @override
  String get panelSettings_releaseNotesTitle => '版本记录';

  @override
  String panelSettings_newCount(Object count) {
    return '新增 $count';
  }

  @override
  String panelSettings_fixCount(Object count) {
    return '修复 $count';
  }

  @override
  String panelSettings_optimizationCount(Object count) {
    return '优化 $count';
  }

  @override
  String get backups_publicAccount => '面板级备份账号';

  @override
  String get backups_publicAccountHint => '账号保存在面板侧，可跨节点共享';

  @override
  String get panelSettings_sshCheckFailed => 'SSH 连接失败';

  @override
  String get panelSettings_loadFailed => '设置加载失败，请重试';

  @override
  String get panelSettings_noReleaseNotes => '暂无版本说明';

  @override
  String get toolbox_ftpPasswordRequired => '请输入新的 FTP 密码';

  @override
  String get toolbox_loadFailed => '加载失败，请重试';

  @override
  String get toolbox_clamAdd => '新建扫描任务';

  @override
  String get websites_groupCreate => '新建分组';

  @override
  String get websites_groupMergeEmpty => '没有可合并的其他分组';

  @override
  String get websites_templateNameRequired => '请输入模板名称';

  @override
  String get websites_templateFileRequired => '请上传模板文件';

  @override
  String get websites_templateOutputNameRequired => '请输入输出名称';

  @override
  String get logs_loadFailed => '日志加载失败，请重试';

  @override
  String get host_sshLogLoadFailed => 'SSH 日志加载失败';

  @override
  String vm_forceStopConfirm(Object name) {
    return '强制停止 $name？可能导致数据丢失。';
  }

  @override
  String vm_snapshotRecoverConfirm(Object name) {
    return '恢复到快照 $name？当前状态将被替换。';
  }

  @override
  String vm_snapshotDeleteConfirm(Object name) {
    return '删除快照 $name？';
  }

  @override
  String get vm_statsCpu => 'CPU';

  @override
  String get vm_statsMemory => '内存';

  @override
  String get vm_statsDisk => '磁盘读写';

  @override
  String get vm_statsNetwork => '网络收发';

  @override
  String get websites_openRestyHttpsLoadFailed => 'HTTPS 配置加载失败';

  @override
  String get toolbox_ftpServiceConfirm => '操作会中断当前 FTP 连接，确定继续？';

  @override
  String get toolbox_fail2banStop => '停止 Fail2ban';

  @override
  String get toolbox_fail2banStopConfirm => '停止后将暂时失去暴力破解防护，确定继续？';

  @override
  String get panelMcp_title => 'MCP';

  @override
  String get panelMcp_subtitle => '面板 MCP 服务、凭据与调用记录';

  @override
  String get panelMcp_service => 'MCP 服务';

  @override
  String get panelMcp_notInstalled => '未安装';

  @override
  String get panelMcp_installed => '已安装';

  @override
  String get panelMcp_ready => '就绪';

  @override
  String get panelMcp_serviceRunning => '服务运行中';

  @override
  String get panelMcp_serviceStopped => '服务已停止';

  @override
  String get panelMcp_install => '安装 MCP 服务';

  @override
  String get panelMcp_start => '启动';

  @override
  String get panelMcp_stop => '停止';

  @override
  String get panelMcp_restart => '重启';

  @override
  String get panelMcp_logs => '服务日志';

  @override
  String get panelMcp_settings => '运行设置';

  @override
  String get panelMcp_endpoint => '访问端点';

  @override
  String get panelMcp_runtimeType => '运行类型';

  @override
  String get panelMcp_dockerImage => 'Docker 镜像';

  @override
  String get panelMcp_listenPort => '监听端口';

  @override
  String get panelMcp_externalUrl => '外部地址';

  @override
  String get panelMcp_accessPolicy => '访问策略';

  @override
  String get panelMcp_allowedIPs => '允许的 IP';

  @override
  String get panelMcp_allowedIPsHint => '每行一个 IP 或 CIDR';

  @override
  String get panelMcp_saveSettings => '保存设置';

  @override
  String get panelMcp_website => '网站绑定';

  @override
  String get panelMcp_unbound => '未绑定';

  @override
  String get panelMcp_bound => '已绑定';

  @override
  String get panelMcp_domain => '域名';

  @override
  String get panelMcp_enableSsl => '启用 SSL';

  @override
  String get panelMcp_sslId => 'SSL ID';

  @override
  String get panelMcp_bindWebsite => '绑定网站';

  @override
  String get panelMcp_updateWebsite => '更新绑定';

  @override
  String get panelMcp_unbindWebsite => '解绑网站';

  @override
  String get panelMcp_deleteWebsite => '同时删除关联网站';

  @override
  String panelMcp_unbindConfirm(String domain) {
    return '解绑 MCP 网站 $domain？';
  }

  @override
  String get panelMcp_credentials => '访问凭据';

  @override
  String get panelMcp_createCredential => '创建凭据';

  @override
  String get panelMcp_editCredential => '编辑凭据';

  @override
  String get panelMcp_credentialName => '凭据名称';

  @override
  String get panelMcp_credentialDescription => '描述';

  @override
  String get panelMcp_expiresAt => '过期时间（ISO 8601，可留空）';

  @override
  String get panelMcp_tools => '允许的工具';

  @override
  String get panelMcp_nodes => '节点';

  @override
  String get panelMcp_noCredentials => '暂无 MCP 凭据';

  @override
  String get panelMcp_noInvocations => '暂无 MCP 调用记录';

  @override
  String get panelMcp_invocations => '调用记录';

  @override
  String get panelMcp_tool => '工具';

  @override
  String get panelMcp_credential => '凭据';

  @override
  String get panelMcp_revealToken => '查看令牌';

  @override
  String get panelMcp_rotateToken => '轮换令牌';

  @override
  String get panelMcp_exportCredential => '导出接入文档';

  @override
  String get panelMcp_revoke => '撤销';

  @override
  String panelMcp_revokeConfirm(String name) {
    return '撤销凭据 $name？';
  }

  @override
  String panelMcp_deleteConfirm(String name) {
    return '删除凭据 $name？';
  }

  @override
  String get panelMcp_tokenTitle => 'MCP 令牌';

  @override
  String get panelMcp_tokenHint => '请立即复制令牌，之后不会再次显示。';

  @override
  String get panelMcp_exportTitle => '接入文档';

  @override
  String get panelMcp_exportClient => '客户端';

  @override
  String get panelMcp_exportClientHint => '例如 claude、cursor、vscode';

  @override
  String get panelMcp_catalog => '工具目录';

  @override
  String get panelMcp_catalogHint => '当前面板可用的工具';

  @override
  String panelMcp_serviceConfirm(String operation) {
    return '操作 MCP 服务：$operation？';
  }

  @override
  String get panelMcp_requiredFields => '请填写必填项';

  @override
  String get panelMcp_status => '状态';

  @override
  String get panelMcp_reason => '原因';

  @override
  String get panelMcp_noNodes => '暂无节点';

  @override
  String get panelMcp_operationCompleted => '操作完成';

  @override
  String get panelMcp_loadFailed => 'MCP 数据加载失败';

  @override
  String get panelMcp_createSuccess => '凭据已创建';

  @override
  String get panelMcp_revision => '版本';

  @override
  String panelMcp_pending(String operation) {
    return '待处理请求：$operation';
  }

  @override
  String get panelMcp_sslHint => '启用 SSL 时必填';

  @override
  String get panelMcp_websiteState => '网站状态';

  @override
  String get panelMcp_installing => '正在安装 MCP 服务';

  @override
  String get panelMcp_taskId => '任务 ID';

  @override
  String get panelMcp_saved => 'MCP 设置已保存';

  @override
  String panelMcp_toolsCount(int count) {
    return '$count 个工具';
  }

  @override
  String get panelMcp_tokenCopied => '令牌已复制';

  @override
  String get ai_gpuGroups => 'GPU 分组';

  @override
  String get ai_gpuGroupsEmpty => '暂无 GPU 分组';

  @override
  String get ai_gpuGroupAdd => '添加 GPU 分组';

  @override
  String get ai_gpuGroupEdit => '编辑 GPU 分组';

  @override
  String get ai_gpuGroupName => '分组名称';

  @override
  String get ai_gpuGroupDescription => '描述';

  @override
  String get ai_gpuGroupImageType => 'GPU 类型';

  @override
  String get ai_gpuGroupDevices => 'GPU 设备';

  @override
  String get ai_gpuGroupCapabilities => '能力（逗号分隔）';

  @override
  String ai_gpuGroupDeleteConfirm(String name) {
    return '删除 GPU 分组 $name？';
  }

  @override
  String get ai_gpuUsage => 'GPU 占用检查';

  @override
  String get ai_gpuUsageCompose => 'Docker Compose';

  @override
  String get ai_gpuUsageEnv => '环境变量';

  @override
  String get ai_gpuUsageResult => 'GPU 占用结果';

  @override
  String get ai_gpuUsageWarnings => '警告';

  @override
  String get ai_gpuUsagePossible => '可部署方案';

  @override
  String get ai_chat_title => '模型对话';

  @override
  String get ai_chat_model => '模型';

  @override
  String get ai_chat_input => '消息';

  @override
  String get ai_chat_send => '发送';

  @override
  String get ai_chat_empty => '发送消息测试该模型';

  @override
  String get ai_chat_failed => '对话失败';

  @override
  String get ai_chat_stop => '停止';

  @override
  String get ai_chat_noModels => '该账号未配置模型';

  @override
  String get ai_agent_otherConfig => '其他配置';

  @override
  String get ai_agent_otherTimezone => '用户时区';

  @override
  String get ai_agent_otherBrowser => '启用浏览器';

  @override
  String get ai_agent_otherNpm => 'NPM 源';

  @override
  String get ai_agent_otherUsername => '面板用户名';

  @override
  String get ai_agent_otherPassword => '面板密码';

  @override
  String get ai_agent_markdown => 'Markdown 文件';

  @override
  String get ai_agent_markdownEmpty => '暂无 Markdown 文件';

  @override
  String get ai_agent_markdownContent => '内容';

  @override
  String get ai_agent_batchSkill => '批量安装技能';

  @override
  String get ai_agent_skillName => '技能名称';

  @override
  String get ai_agent_skillPackage => '安装包路径';

  @override
  String get ai_agent_feishuSwitch => '切换飞书插件';

  @override
  String get ai_agent_groupScope => '群会话范围';

  @override
  String get ai_agent_requireMention => '需要提及';

  @override
  String get ai_agent_deleteResources => '与该智能体关联的资源';

  @override
  String get ai_agent_noDeleteResources => '无关联资源';

  @override
  String get databases_editUser => '编辑用户';

  @override
  String get databases_savePassword => '仅保存密码';

  @override
  String get databases_grantsSummary => '授权汇总';

  @override
  String get databases_commonInfo => '实例信息';

  @override
  String get databases_editDescription => '编辑描述';

  @override
  String get databases_rootPassword => 'Root 密码';

  @override
  String get vm_resizeDisk => '扩容磁盘';

  @override
  String get vm_diskTarget => '磁盘标识';

  @override
  String get vm_diskSizeNew => '新容量（GiB）';

  @override
  String get vm_healthCheck => '健康检查';

  @override
  String get vm_healthPass => '通过';

  @override
  String get vm_healthWarn => '警告';

  @override
  String get vm_healthFail => '失败';

  @override
  String get vm_orphans => '孤立资源';

  @override
  String get vm_orphansEmpty => '暂无孤立资源';

  @override
  String get vm_orphansScan => '扫描孤立资源';

  @override
  String get vm_orphansClean => '清理所选';

  @override
  String vm_cleanConfirm(int count) {
    return '删除 $count 个孤立资源？';
  }

  @override
  String get runtime_phpConfig => 'PHP 配置';

  @override
  String get runtime_phpParams => 'PHP 参数（JSON）';

  @override
  String get runtime_disableFunctions => '禁用函数';

  @override
  String get runtime_uploadMaxSize => '上传限制';

  @override
  String get runtime_maxExecutionTime => '最大执行时间';

  @override
  String get runtime_container => 'PHP 容器';

  @override
  String get runtime_containerName => '容器名称';

  @override
  String get runtime_exposedPorts => '暴露端口（JSON）';

  @override
  String get runtime_environments => '环境变量（JSON）';

  @override
  String get runtime_volumes => '挂载卷（JSON）';

  @override
  String get runtime_extraHosts => '额外主机（JSON）';

  @override
  String get runtime_jsonHint => '请输入有效的 JSON 数组';

  @override
  String get toolbox_hosts => 'Hosts 文件';

  @override
  String get toolbox_hostsEdit => '编辑 Hosts 文件';

  @override
  String get toolbox_password => 'Root 密码';

  @override
  String get toolbox_passwordChanged => 'Root 密码已更新';

  @override
  String get toolbox_dnsCheck => '测试 DNS 解析';

  @override
  String get toolbox_dnsOk => 'DNS 解析正常';

  @override
  String get toolbox_dnsFail => 'DNS 解析失败';

  @override
  String get toolbox_systemClean => '清理系统垃圾';

  @override
  String get toolbox_systemCleanConfirm => '清理扫描到的垃圾文件？';

  @override
  String get toolbox_users => '系统用户';

  @override
  String get toolbox_addHost => '添加 Host 记录';

  @override
  String get panelMcp_accessInherit => '继承';

  @override
  String get panelMcp_accessAll => '全部';

  @override
  String get panelMcp_accessRestricted => '受限';

  @override
  String get ai_gpuTypeNvidia => 'NVIDIA';

  @override
  String get ai_gpuTypeIntel => 'Intel';

  @override
  String get ai_gpuTypeAscend => 'Ascend';

  @override
  String get apps_linkedResources => '关联资源';

  @override
  String get files_wgetDetails => '下载详情';

  @override
  String files_wgetProgress(Object percent) {
    return '进度：$percent%';
  }

  @override
  String get files_wgetWaiting => '等待下载进度...';

  @override
  String get runtime_presetNew => '新建扩展预设';

  @override
  String get runtime_presetName => '预设名称';

  @override
  String get runtime_presetExtensions => '扩展列表';

  @override
  String get runtime_presetExtensionsHint => '多个扩展用逗号分隔，例如 redis,opcache';

  @override
  String get runtime_presetImport => '导入扩展预设';

  @override
  String get runtime_presetImported => '扩展预设已导入';

  @override
  String get runtime_presetSkipped => '预设已存在且内容一致，已跳过';

  @override
  String get runtime_presetPush => '推送预设';

  @override
  String get runtime_presetSourceNode => '源节点';

  @override
  String get runtime_presetTargetNodes => '目标节点';

  @override
  String get runtime_presetNodesHint => '多个节点用逗号分隔';

  @override
  String runtime_presetDeleteConfirm(Object name) {
    return '删除扩展预设“$name”？';
  }

  @override
  String get runtime_presetPushed => '推送任务已提交';

  @override
  String get runtime_supervisor => '进程守护';

  @override
  String get vm_isoSearch => '搜索 ISO';

  @override
  String get vm_isoSearchHint => '名称关键字';

  @override
  String get vm_isoCreateRecord => '新增镜像记录';

  @override
  String get vm_isoImport => '从路径导入';

  @override
  String get vm_networkInterfaces => '网络接口';

  @override
  String get apps_sort => '已安装应用排序';

  @override
  String get apps_sortHint => '数值越小越靠前';

  @override
  String get apps_defaultConfig => '默认配置';

  @override
  String get apps_defaultConfigEmpty => '暂无默认配置';

  @override
  String get databases_redisCliInstalled => 'redis-cli 已安装';

  @override
  String get databases_redisCliMissing => 'redis-cli 未安装，远程 Redis 终端不可用';

  @override
  String get cronjobs_export => '导出计划任务';

  @override
  String get cronjobs_import => '导入计划任务';

  @override
  String get cronjobs_exported => '计划任务已导出';

  @override
  String get cronjobs_imported => '计划任务已导入';

  @override
  String get cronjobs_importEmpty => '文件中没有可导入的计划任务';

  @override
  String get websites_importCa => '导入 CA';

  @override
  String get websites_uploadCa => '上传 CA 压缩包';

  @override
  String get websites_caName => 'CA 名称';

  @override
  String get websites_importType => '导入方式';

  @override
  String get websites_importPaste => '粘贴证书';

  @override
  String get websites_importLocal => '服务器文件';

  @override
  String get websites_certificatePath => '证书路径';

  @override
  String ai_accountCountLabel(String name, int count) {
    return '$name：$count';
  }

  @override
  String get panelSettings_proxy => '服务器代理';

  @override
  String get panelSettings_proxyHint => '配置面板访问外网使用的 HTTP/HTTPS/SOCKS5 代理';

  @override
  String get panelSettings_proxyType => '代理类型';

  @override
  String get panelSettings_proxyHttp => 'HTTP';

  @override
  String get panelSettings_proxyHttps => 'HTTPS';

  @override
  String get panelSettings_proxySocks5 => 'SOCKS5';

  @override
  String get panelSettings_proxyClose => '关闭代理';

  @override
  String get panelSettings_proxyUrl => '代理地址';

  @override
  String get panelSettings_proxyUrlHint => '例如 127.0.0.1 或 proxy.example.com';

  @override
  String get panelSettings_proxyPort => '代理端口';

  @override
  String get panelSettings_proxyUser => '代理用户名';

  @override
  String get panelSettings_proxyPassword => '代理密码';

  @override
  String get panelSettings_proxyPasswordHint => '留空会清除已保存的代理密码';

  @override
  String get panelSettings_proxyDocker => '同时代理 Docker';

  @override
  String get panelSettings_proxyRestartDocker => '应用后重启 Docker';

  @override
  String get panelSettings_proxyRequired => '请填写代理地址和端口';

  @override
  String get panelSettings_downloadPreference => '下载偏好';

  @override
  String get panelSettings_downloadPreferenceHint => '选择下载文件时使用的文件名';

  @override
  String get panelSettings_useServerFilename => '使用服务器文件名';

  @override
  String get panelSettings_useServerFilenameHint => '开启后优先使用服务器返回的原始文件名';

  @override
  String get panelSettings_downloadSsl => '下载面板证书';

  @override
  String get panelSettings_downloadSslHint => '导出面板自签 SSL 证书以便信任';

  @override
  String get panelSettings_terminalAppearance => '终端外观';

  @override
  String get panelSettings_terminalAppearanceHint => '调整面板 Web 终端的字体、颜色与光标';

  @override
  String get panelSettings_terminalBehavior => '终端行为';

  @override
  String get panelSettings_showTerminalButton => '显示终端按钮';

  @override
  String get panelSettings_showTerminalButtonHint => '在面板中显示快速打开终端的入口';

  @override
  String get panelSettings_cursorBlink => '光标闪烁';

  @override
  String get panelSettings_cursorStyle => '光标样式';

  @override
  String get panelSettings_cursorBlock => '方块';

  @override
  String get panelSettings_cursorUnderline => '下划线';

  @override
  String get panelSettings_cursorBar => '竖线';

  @override
  String get panelSettings_scrollback => '回滚行数';

  @override
  String get panelSettings_scrollSensitivity => '滚动灵敏度';

  @override
  String get panelSettings_terminalTypography => '字体排版';

  @override
  String get panelSettings_fontFamily => '字体';

  @override
  String get panelSettings_fontFamilyHint => '留空使用面板默认字体';

  @override
  String get panelSettings_fontSize => '字号';

  @override
  String get panelSettings_lineHeight => '行高';

  @override
  String get panelSettings_letterSpacing => '字间距';

  @override
  String get panelSettings_terminalColors => '颜色';

  @override
  String get panelSettings_backgroundColor => '背景色';

  @override
  String get panelSettings_foregroundColor => '前景色';

  @override
  String get panelSettings_colorHint => '支持十六进制颜色，如 #1e1e1e';

  @override
  String get panelSettings_registerPasskey => '在浏览器中注册';

  @override
  String get panelSettings_registerPasskeyHint => '在浏览器中注册同样需要 HTTPS 访问绑定域名';

  @override
  String get host_sshTerminal => 'SSH 终端';

  @override
  String get websites_editStream => '编辑隧道';

  @override
  String get cronjobs_pickScript => '从脚本库选择';

  @override
  String get containers_createVolume => '创建存储卷';

  @override
  String get containers_volumeName => '存储卷名称';

  @override
  String get containers_volumeDriver => '驱动';

  @override
  String get containers_volumeOptions => '驱动参数';

  @override
  String get containers_volumeLabels => '标签';

  @override
  String get containers_volumeKeyValueHint => '每行一个 key=value';

  @override
  String get panelSettings_menuSettings => '菜单设置';

  @override
  String get panelSettings_menuSettingsHint => '选择面板菜单中显示的功能入口';

  @override
  String get panelSettings_menuSaveConfirm => '保存当前的菜单显示设置？';

  @override
  String get panelSettings_menuUpdated => '菜单已更新';

  @override
  String get panelSettings_menuEmpty => '暂无菜单项';

  @override
  String get websites_importMasterSsl => '导入主节点证书';

  @override
  String get websites_sslStart => '生效时间';

  @override
  String get websites_masterSslId => '主证书 ID';

  @override
  String get websites_domainsHint => '逗号分隔的域名，留空则使用主域名';

  @override
  String get ai_agent_dm_policy => '私聊策略';

  @override
  String get ai_agent_policy_pairing => '配对';

  @override
  String get ai_agent_policy_open => '开放';

  @override
  String get ai_agent_policy_allowlist => '白名单';

  @override
  String get ai_agent_policy_disabled => '禁用';

  @override
  String get ai_agent_allow_from => '允许的发送者';

  @override
  String get ai_agent_allow_from_hint => '多个 ID 用逗号分隔';

  @override
  String get ai_agent_group_allow_from => '允许的群成员';

  @override
  String get ai_agent_proxy => '代理';

  @override
  String get ai_agent_default_account => '默认账号';

  @override
  String get ai_agent_streaming_off => '关闭';

  @override
  String get ai_agent_streaming_partial => '部分';

  @override
  String get ai_agent_streaming_block => '分段';

  @override
  String get ai_agent_streaming_progress => '进度';

  @override
  String get ai_agent_group_session_scope => '群会话范围';

  @override
  String get ai_agent_group_scope_group => '按群';

  @override
  String get ai_agent_group_scope_sender => '按群和发送者';

  @override
  String get ai_agent_group_scope_topic => '群和话题';

  @override
  String get ai_agent_group_scope_topic_sender => '群、话题和发送者';

  @override
  String get ai_agent_separate_session => '按会话独立会话';

  @override
  String get ai_agent_shared_memory => '跨会话共享记忆';

  @override
  String get ai_agent_async_mode => '异步模式';

  @override
  String get ai_agent_ack_text => '确认回复文本';

  @override
  String get ai_agent_bot_id => '机器人 ID';

  @override
  String get ai_agent_bot_secret => '机器人密钥';

  @override
  String get ai_agent_bot_token => '机器人 Token';

  @override
  String get ai_agent_bot_app_id => 'App ID';

  @override
  String get ai_agent_bot_client_id => 'Client ID';

  @override
  String get ai_agent_bot_client_secret => 'Client Secret';

  @override
  String get ai_agent_bot_system_prompt => '系统提示词';

  @override
  String get ai_agent_bot_name => '机器人名称';

  @override
  String get ai_agent_bot_default => '默认机器人';

  @override
  String get ai_agent_add_bot => '添加机器人';

  @override
  String get ai_agent_remove_bot => '移除机器人';

  @override
  String get vm_bridgeName => '网桥名称';

  @override
  String get vm_noBridges => '未发现主机网桥';

  @override
  String get panelSettings_usePasskey => '使用通行密钥登录';

  @override
  String get panelSettings_passkeyLoginHint => '使用绑定面板域名保存的通行密钥';

  @override
  String get panelSettings_registerPasskeyDevice => '在此设备注册';

  @override
  String get panelSettings_passkeyName => '通行密钥名称';

  @override
  String get panelSettings_passkeyPrereq =>
      '需通过 HTTPS 访问绑定域名，并在该域名提供 Android assetlinks.json';

  @override
  String get websites_sort => '网站排序';

  @override
  String get websites_sortHint => '拖动调整顺序，已收藏的网站保持在普通网站之前。';

  @override
  String get websites_sortSaved => '排序已保存';

  @override
  String get websites_unfavorite => '取消收藏';

  @override
  String get websites_selectPhp => '选择 PHP 运行环境';

  @override
  String get websites_noPhpRuntime => '没有运行中的 PHP 运行环境';

  @override
  String get websites_phpVersionChanged => 'PHP 版本已更新';

  @override
  String websites_phpVersionFailed(int count) {
    return 'PHP 版本已更新，$count 个网站失败';
  }

  @override
  String websites_phpVersionSkipped(int count) {
    return '$count 个网站已跳过（不是 PHP 站点或已使用该版本）';
  }

  @override
  String get websites_dnsRecords => 'DNS 解析';

  @override
  String get websites_dnsZone => '域名';

  @override
  String get websites_dnsRecordAdd => '添加解析';

  @override
  String get websites_dnsRecordEdit => '编辑解析';

  @override
  String get websites_dnsRecordDelete => '删除解析';

  @override
  String websites_dnsRecordDeleteConfirm(String name) {
    return '确定删除解析 $name？';
  }

  @override
  String get websites_dnsRecordName => '主机记录';

  @override
  String get websites_dnsRecordType => '记录类型';

  @override
  String get websites_dnsRecordValue => '记录值';

  @override
  String get websites_dnsRecordTtl => 'TTL';

  @override
  String get websites_dnsRecordPriority => '优先级';

  @override
  String get websites_dnsRecordRemark => '备注';

  @override
  String get websites_dnsProxied => '代理（CDN）';

  @override
  String get websites_dnsNoZones => '该 DNS 账号下没有可管理的域名';

  @override
  String get websites_dnsSaved => '解析已保存';

  @override
  String get websites_dnsDeleted => '解析已删除';

  @override
  String get websites_dnsReadOnly => '该记录为只读';

  @override
  String get websites_dnsDeleteProtected => '该记录受保护，无法删除';

  @override
  String get field_required => '必填';

  @override
  String databases_passwordInUse(String apps) {
    return '以下应用正在使用该用户：$apps，仍要继续？';
  }

  @override
  String get host_network => '网络';

  @override
  String get host_networkAddresses => '地址';

  @override
  String get host_networkAddAddress => '添加地址';

  @override
  String get host_networkDeleteAddress => '删除地址';

  @override
  String get host_networkRoutes => '路由';

  @override
  String get host_networkAddRoute => '添加路由';

  @override
  String get host_networkDeleteRoute => '删除路由';

  @override
  String get host_networkCheckAll => '检测全部路由';

  @override
  String get host_networkCheck => '检测路由';

  @override
  String get host_networkReachable => '可达';

  @override
  String get host_networkUnreachable => '不可达';

  @override
  String host_networkConfirm(Object name) {
    return '网络变更存在风险，请输入 $name 确认。';
  }

  @override
  String get host_networkDestination => '目标网段';

  @override
  String get host_networkGateway => '网关';

  @override
  String get host_networkInterface => '网卡';

  @override
  String get host_networkFamily => '协议族';

  @override
  String get host_networkMetric => '跃点数';

  @override
  String host_networkPersistenceUnsupported(Object reason) {
    return '当前系统不支持持久化网络修改：$reason';
  }

  @override
  String get host_networkReadOnly => '只读';

  @override
  String get host_networkManaged => '面板托管';

  @override
  String get host_networkState => '状态';

  @override
  String get host_networkMac => 'MAC';

  @override
  String get host_networkMtu => 'MTU';

  @override
  String get host_networkNoInterfaces => '没有网卡';

  @override
  String get host_networkNoRoutes => '没有路由';

  @override
  String host_networkDeleteConfirm(Object value) {
    return '确定删除 $value？';
  }

  @override
  String get host_networkRouteAdded => '路由已添加';

  @override
  String get host_networkAddressAdded => '地址已添加';

  @override
  String get host_networkAddressDeleted => '地址已删除';

  @override
  String get host_networkRouteDeleted => '路由已删除';

  @override
  String get host_networkAdd => '添加';

  @override
  String get host_networkInterfaceEditable => '可编辑';

  @override
  String get host_networkApplied => '已应用';

  @override
  String get host_networkPending => '待应用';

  @override
  String get host_networkStored => '已保存';

  @override
  String get host_networkNoCheck => '暂无路由检测结果';

  @override
  String host_networkRouteCheckFailed(Object message) {
    return '路由检测失败：$message';
  }

  @override
  String get host_diskToolsMissing => '分区工具不可用';

  @override
  String get host_diskToolsMissingHint => '请先在服务器安装 fdisk 与 parted，再进行分区或挂载磁盘。';

  @override
  String get host_userSuggestions => '建议用户';

  @override
  String get files_shareTargetPath => '分享目标';

  @override
  String get files_shareTargetConfirm => '该分享将指向解析后的目标路径，请确认：';

  @override
  String get ai_model_description => '模型描述';

  @override
  String get cronjobs_importUnsupported => '当前面板版本不支持网站分组或全部网站规则。';

  @override
  String get host_diagScopeHost => '主机运行时';

  @override
  String get host_diagScopeCore => '面板运行时';

  @override
  String get panelMcp_sessionRequired => '需要登录面板';

  @override
  String get panelMcp_sessionRequiredHint =>
      'MCP 管理接口需要 1Panel 面板会话，请先打开面板设置并登录。';

  @override
  String get panelMcp_openPanelSettings => '打开面板设置';

  @override
  String get websites_dnsNoRecords => '没有 DNS 解析记录';

  @override
  String get more_migration => '应用迁移';

  @override
  String get more_migrationSubtitle => '在面板之间迁移应用和关联数据';

  @override
  String get migration_centerTitle => '迁移中心';

  @override
  String get migration_centerSubtitle => '在面板之间迁移应用、网站、容器和数据库';

  @override
  String get overview_migrate => '迁移应用';

  @override
  String get migration_title => '应用迁移';

  @override
  String get migration_subtitle => '在面板之间迁移应用和关联数据';

  @override
  String get migration_sourceServer => '源面板';

  @override
  String get migration_targetServer => '目标面板';

  @override
  String get migration_targetHint => '选择目标面板';

  @override
  String get migration_scan => '扫描应用';

  @override
  String get migration_rescan => '重新扫描';

  @override
  String get migration_scanning => '正在扫描应用...';

  @override
  String get migration_selectAll => '全选可迁移';

  @override
  String migration_selectedCount(int count) {
    return '已选择 $count 个';
  }

  @override
  String get migration_run => '开始迁移';

  @override
  String get migration_running => '正在迁移...';

  @override
  String get migration_noApps => '没有找到已安装应用';

  @override
  String get migration_noTarget => '请选择目标面板后扫描';

  @override
  String migration_planSummary(int ready, int blocked) {
    return '$ready 个可迁移，$blocked 个受阻';
  }

  @override
  String get migration_appPath => '应用文件';

  @override
  String get migration_databases => '关联数据库';

  @override
  String get migration_redis => 'Redis';

  @override
  String get migration_externalVolumes => '外部卷';

  @override
  String get migration_stage_installingTarget => '正在安装目标应用';

  @override
  String get migration_stage_installingTargetDatabase => '正在安装目标数据库服务';

  @override
  String get migration_stage_backingUp => '正在备份源应用';

  @override
  String get migration_stage_backingUpTargetDatabase => '正在备份目标数据库';

  @override
  String get migration_stage_downloading => '正在下载备份';

  @override
  String get migration_stage_uploading => '正在上传备份到目标';

  @override
  String get migration_stage_recovering => '正在恢复目标应用';

  @override
  String get migration_stage_verifying => '正在校验目标应用';

  @override
  String get migration_stage_cleaning => '正在清理';

  @override
  String get migration_stage_done => '已完成';

  @override
  String get migration_stage_failed => '失败';

  @override
  String get migration_completed => '迁移完成';

  @override
  String get migration_failed => '迁移失败';

  @override
  String get migration_confirmTitle => '开始迁移？';

  @override
  String get migration_confirmBody =>
      '选中的应用会先在目标面板安装，然后备份源数据并恢复。不会覆盖目标面板已有的应用。';

  @override
  String get migration_advanced => '高级模式';

  @override
  String get migration_advancedHint =>
      '允许跨版本迁移、处理目标端口冲突、自动安装缺失的目标数据库服务、在覆盖同名目标数据库前自动备份目标数据库，并替换目标同名应用（保留其数据库用于备份和恢复）。';

  @override
  String get migration_advancedConfirmBody =>
      '高级模式可能调整目标端口、自动安装缺失的目标数据库服务、覆盖目标面板已有的数据库，并卸载目标同名应用（保留其数据库用于备份和恢复）。OneDash 会先备份目标数据库。是否继续？';

  @override
  String get migration_consistency => '一致性模式';

  @override
  String get migration_consistencyHint => '备份期间停止源应用，备份完成后立即重新启动。源服务会短暂中断。';

  @override
  String get migration_consistencyConfirmBody =>
      '一致性模式会在备份期间停止所选源应用，并在备份后重新启动。是否继续？';

  @override
  String get migration_cancel => '取消';

  @override
  String get migration_issues => '问题';

  @override
  String get migration_ready => '可迁移';

  @override
  String get migration_blocked => '受阻';

  @override
  String get migration_targetRequired => '请先选择目标面板';

  @override
  String get migration_noSelection => '请至少选择一个可迁移应用';

  @override
  String migration_issue_targetAppMissing(String app) {
    return '目标应用商店没有 $app';
  }

  @override
  String migration_issue_versionMismatch(String version) {
    return '目标应用商店没有版本 $version';
  }

  @override
  String migration_issue_targetNameConflict(String name) {
    return '目标面板已有同名应用 $name，高级模式会先卸载它并保留数据库';
  }

  @override
  String get migration_issue_sourceInfoUnavailable => '无法读取源应用配置';

  @override
  String get migration_issue_sourceParamsUnavailable => '无法读取源应用参数';

  @override
  String get migration_issue_targetInstallConfigMissing => '无法读取目标安装配置';

  @override
  String migration_issue_missingRequiredParam(String name) {
    return '缺少必填参数 $name';
  }

  @override
  String migration_issue_targetDatabaseMissing(String name) {
    return '目标面板未安装数据库服务 $name，高级模式可自动安装';
  }

  @override
  String migration_issue_targetDatabaseInstallUnavailable(String name) {
    return '无法自动安装目标数据库服务 $name';
  }

  @override
  String migration_issue_targetDatabaseConflict(String name) {
    return '目标数据库 $name 已存在，高级模式会先备份再覆盖';
  }

  @override
  String migration_issue_targetDatabaseCheckFailed(String name) {
    return '无法检查目标数据库 $name，为安全起见已阻断迁移';
  }

  @override
  String get migration_issue_targetRedisMissing => '目标面板未安装 Redis 服务';

  @override
  String get migration_issue_databaseServerUnsupported => '数据库服务应用不能作为普通应用迁移';

  @override
  String migration_issue_externalDatabaseUnsupported(String name) {
    return '数据库配置 $name 未关联到该应用，外部数据库不会迁移';
  }

  @override
  String get migration_issue_sourceDatabaseNameMissing =>
      '源应用声明了已链接数据库，但缺少数据库名';

  @override
  String get migration_issue_hostNetworkUnsupported => '第一阶段迁移不支持 host 网络模式';

  @override
  String get migration_issue_gpuUnsupported => '第一阶段迁移不支持 GPU 应用';

  @override
  String get migration_issue_customComposeUnsupported =>
      '第一阶段迁移不支持自定义 Compose 文件';

  @override
  String get migration_issue_externalVolumesMayBeSkipped => '备份不包含外部卷';

  @override
  String get migration_issue_redisDataNotBackedUp => '应用备份不包含 Redis 数据';

  @override
  String migration_issue_portConflict(String port) {
    return '目标面板端口 $port 已被占用';
  }

  @override
  String get migration_issue_unknown => '迁移预检问题';

  @override
  String get more_websiteMigration => '网站迁移';

  @override
  String get more_websiteMigrationSubtitle => '在两个面板之间迁移网站及其文件';

  @override
  String get more_containerMigration => '容器迁移';

  @override
  String get more_containerMigrationSubtitle => '在两个面板之间迁移独立容器';

  @override
  String get migration_websiteTitle => '网站迁移';

  @override
  String get migration_websiteSubtitle => '在两个面板之间迁移网站及其文件';

  @override
  String get migration_containerTitle => '容器迁移';

  @override
  String get migration_containerSubtitle => '在两个面板之间迁移独立容器';

  @override
  String get migration_scanWebsites => '扫描网站';

  @override
  String get migration_scanningWebsites => '正在扫描网站...';

  @override
  String get migration_scanContainers => '扫描容器';

  @override
  String get migration_scanningContainers => '正在扫描容器...';

  @override
  String get migration_noWebsites => '未发现网站';

  @override
  String get migration_noContainers => '未发现独立容器';

  @override
  String get migration_issue_sourceAliasMissing => '源网站别名为空';

  @override
  String get migration_issue_sourceDetailUnavailable => '无法读取源网站配置';

  @override
  String migration_issue_targetRuntimeMissing(String name) {
    return '目标面板未安装运行时 $name';
  }

  @override
  String get migration_issue_sourceRuntimeUnknown => '无法确定源网站运行时';

  @override
  String get migration_issue_sourceAppUnknown => '无法确定源网站应用';

  @override
  String get migration_issue_sourceParentWebsiteMissing => '子站缺少源面板中的父站点';

  @override
  String migration_issue_targetParentWebsiteMissing(String name) {
    return '目标面板缺少父站点 $name';
  }

  @override
  String get migration_issue_sourceProxyMissing => '反向代理网站缺少上游地址';

  @override
  String get migration_issue_sourceStreamPortsMissing => '流网站缺少流端口';

  @override
  String get migration_issue_sourceStreamNameMissing => '流网站缺少流名称';

  @override
  String get migration_issue_targetGroupMissing => '目标面板网站分组不可用';

  @override
  String migration_issue_websiteTypeUnsupported(String type) {
    return '不支持网站类型 $type';
  }

  @override
  String get migration_issue_websiteDeploymentUnsupported =>
      '暂不支持部署网站，因为应用 ID 尚未重映射';

  @override
  String get migration_issue_websiteRuntimeUnsupported =>
      '暂不支持运行时网站，因为运行时 ID 尚未重映射';

  @override
  String get migration_issue_websiteDatabaseUnsupported => '无法解析源面板中关联的数据库记录';

  @override
  String migration_issue_targetDatabaseRecordMissing(String name) {
    return '目标面板缺少数据库 $name，请先在目标面板创建';
  }

  @override
  String get migration_issue_websiteSslUnsupported =>
      'HTTPS 网站需要降级为 HTTP，因为 SSL 证书不会迁移';

  @override
  String get migration_issue_sourceNameMissing => '源容器名称为空';

  @override
  String get migration_issue_sourceAppContainerUnsupported => '应用创建的容器不能作为容器迁移';

  @override
  String get migration_issue_sourceComposeContainerUnsupported =>
      'Compose 创建的容器不能作为容器迁移';

  @override
  String migration_issue_targetWebsiteNameConflict(String name) {
    return '目标面板已存在网站 $name；高级模式会先删除它';
  }

  @override
  String migration_issue_targetContainerNameConflict(String name) {
    return '目标面板已存在容器 $name；高级模式会替换它';
  }

  @override
  String migration_issue_targetAppContainerConflict(String name) {
    return '目标容器 $name 属于应用，不能替换';
  }

  @override
  String migration_issue_targetComposeContainerConflict(String name) {
    return '目标容器 $name 属于 Compose 项目，不能替换';
  }

  @override
  String get migration_websiteAdvancedHint =>
      '允许在恢复前删除目标面板中同名的网站，自动安装缺失的目标应用/运行时依赖，并创建缺失的目标数据库。';

  @override
  String get migration_containerAdvancedHint => '允许替换目标面板中同名的容器。';

  @override
  String get migration_websiteAdvancedConfirmBody =>
      '高级模式可能会在恢复前删除目标面板中同名的网站，自动安装缺失的目标应用/运行时依赖，并创建缺失的目标数据库。继续？';

  @override
  String get migration_containerAdvancedConfirmBody =>
      '高级模式可能会替换目标面板中同名的容器。继续？';

  @override
  String get migration_websiteConsistencyHint => '备份期间停止源网站，完成后重新启动。会短暂中断源服务。';

  @override
  String get migration_containerConsistencyHint =>
      '备份期间停止源容器，完成后重新启动。会短暂中断源服务。';

  @override
  String get migration_websiteConsistencyConfirmBody =>
      '一致性模式会在备份期间停止选中的源网站，完成后重新启动。继续？';

  @override
  String get migration_websiteSslDowngrade => '将 HTTPS 网站降级为 HTTP 迁移';

  @override
  String get migration_websiteSslDowngradeHint =>
      'SSL 证书不会迁移。目标网站将不启用 HTTPS，使用 HTTP。';

  @override
  String get migration_websiteSslDowngradeConfirmBody =>
      'HTTPS 网站会以 HTTP 方式迁移，证书不会复制。继续？';

  @override
  String get migration_containerConsistencyConfirmBody =>
      '一致性模式会在备份期间停止选中的源容器，完成后重新启动。继续？';

  @override
  String get migration_websiteConfirmBody => '选中的网站会在目标面板创建，然后执行备份和恢复。';

  @override
  String get migration_containerConfirmBody => '选中的容器会在目标面板执行备份和恢复。';

  @override
  String get migration_websiteNoSelection => '请至少选择一个可迁移的网站';

  @override
  String get migration_containerNoSelection => '请至少选择一个可迁移的容器';

  @override
  String get more_composeMigration => 'Compose 迁移';

  @override
  String get more_composeMigrationSubtitle => '在两个面板之间迁移 Compose 项目';

  @override
  String get migration_composeTitle => 'Compose 迁移';

  @override
  String get migration_composeSubtitle => '迁移 Compose 项目及其容器';

  @override
  String get migration_scanCompose => '扫描 Compose 项目';

  @override
  String get migration_scanningCompose => '正在扫描 Compose 项目…';

  @override
  String get migration_noComposes => '未找到 Compose 项目';

  @override
  String get migration_composeConfirmBody => '所选 Compose 项目将被备份并恢复到目标面板。';

  @override
  String get migration_composeNoSelection => '请至少选择一个可迁移的 Compose 项目';

  @override
  String get migration_composeAdvancedHint => '高级模式允许替换目标面板上同名的 Compose 项目。';

  @override
  String get migration_composeAdvancedConfirmBody =>
      '高级模式可能替换目标面板上同名的 Compose 项目，是否继续？';

  @override
  String get migration_composeConsistencyHint =>
      '备份期间停止源 Compose 项目，备份完成后重新启动。';

  @override
  String get migration_composeConsistencyConfirmBody =>
      '一致性模式会在备份期间停止所选源 Compose 项目，并在完成后重新启动，是否继续？';

  @override
  String get migration_issue_sourceComposeNameMissing => '源 Compose 名称为空';

  @override
  String get migration_issue_sourceComposePathMissing => '源 Compose 路径缺失';

  @override
  String migration_issue_targetComposeNameConflict(String name) {
    return '目标已存在同名 Compose 项目 $name，高级模式会替换它';
  }

  @override
  String migration_issue_targetContainerConflict(String name) {
    return '目标容器 $name 已存在，无法安全替换';
  }

  @override
  String migration_issue_targetComposePathMismatch(String path) {
    return '目标 Compose 项目使用了不同路径 $path，已禁止高级替换';
  }

  @override
  String get migration_stage_creatingTargetDatabase => '正在创建目标数据库';

  @override
  String get migration_databaseTitle => '数据库迁移';

  @override
  String get migration_databaseSubtitle => '在面板之间迁移独立数据库';

  @override
  String get migration_scanDatabases => '扫描数据库';

  @override
  String get migration_scanningDatabases => '正在扫描数据库...';

  @override
  String get migration_noDatabases => '未找到数据库';

  @override
  String get migration_databaseConfirmBody => '所选数据库将在目标面板备份并恢复。';

  @override
  String get migration_databaseNoSelection => '请选择至少一个可迁移的数据库';

  @override
  String get migration_databaseAdvancedHint =>
      '允许覆盖数据库、创建缺失数据库，并在目标数据库服务缺失时自动安装。';

  @override
  String get migration_databaseAdvancedConfirmBody =>
      '高级模式可能覆盖现有目标数据库、创建缺失数据库，或安装缺失的目标数据库服务，是否继续？';

  @override
  String get migration_databaseOverwrite => '覆盖现有目标数据库';

  @override
  String get migration_databaseOverwriteHint => '覆盖前会先备份目标数据库。';

  @override
  String get migration_databaseCreate => '创建缺失的目标数据库/服务';

  @override
  String get migration_databaseCreateHint =>
      '目标数据库缺失时会创建数据库；目标数据库服务缺失时会先安装同类数据库应用。';

  @override
  String get migration_databaseOverwriteConfirmBody => '现有目标数据库将先备份再覆盖，是否继续？';

  @override
  String get migration_databaseCreateConfirmBody =>
      '缺失的目标数据库将使用生成的凭据创建，必要时会安装目标数据库服务，是否继续？';

  @override
  String migration_issue_targetDatabaseInstanceMissing(String name) {
    return '目标面板未安装数据库服务 $name';
  }

  @override
  String migration_issue_targetDatabaseRecordMissingAdvanced(String name) {
    return '目标数据库 $name 缺失，高级模式可以创建它';
  }

  @override
  String get migration_issue_targetDatabaseCredentialsGenerated =>
      '源数据库凭据不可用，将生成新的目标数据库凭据';

  @override
  String get migration_issue_redisUploadUnsupported =>
      'Redis 无法使用 1Panel 的上传恢复接口，请通过备份记录恢复';

  @override
  String migration_issue_databaseTypeUnsupported(String type) {
    return '不支持数据库类型 $type';
  }

  @override
  String get more_databaseMigration => '数据库迁移';

  @override
  String get more_databaseMigrationSubtitle => '在面板之间迁移独立数据库';

  @override
  String get backups_tabCompose => 'Compose';

  @override
  String get backups_composeNameHint => 'Compose 项目名';

  @override
  String get backups_restoreWebsiteHint => '目标面板中必须已存在同别名的网站。';

  @override
  String get backups_restoreComposeHint => '目标面板中同名的 Compose 项目将被替换。';
}
