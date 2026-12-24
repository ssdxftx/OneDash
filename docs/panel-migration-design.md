# 1Panel 跨面板迁移系统设计（OneDash 客户端）

> 状态：设计已确认；Phase 1 已实现（应用商店应用 + 已链接数据库，客户端中转）；Phase 2 已部分实现（网站含反向代理/流媒体/子站、独立容器与 Compose 迁移）。
> 目标：在 A、B 两个 1Panel 面板之间迁移“应用商店应用 + 应用数据”，尽量复用 1Panel 官方能力，OneDash 只做编排和传输。

## 1. 结论

1. **1Panel 没有官方跨面板迁移 API**。开源版没有“应用迁移/面板迁移”接口，商业版相关字符串也未形成可调用的迁移能力。
2. **默认方案是 OneDash 客户端中转**：
   - 在 B 面板应用商店安装同 key、同版本、同名称、同端口配置的应用；
   - 在 A 面板用官方“应用备份”生成备份；
   - OneDash 把备份从 A 下载到客户端，再上传到 B；
   - 在 B 面板用官方“导入并恢复”恢复应用和数据。
3. **共享备份账号直传暂不实现**。1Panel 的应用备份 API 只写本地，云上传依赖计划任务；该模式需要一次性 cronjob，复杂度和副作用更大，用户已确认当前阶段不需要，保留为未来备选。
4. **必须做预检和分级处理**。1Panel 的应用恢复会覆盖目标应用配置、重建目标数据库，且不迁移 Redis/外部卷；这些限制不能靠“智能”自动绕过，冲突分为“阻断 / 需用户确认 / 高级模式”。

## 2. 范围

### 2.1 MVP 范围

- 1Panel 应用商店安装的应用；
- 应用自身目录；
- 应用通过 1Panel 资源链接绑定的 MySQL / MariaDB / PostgreSQL 数据；
- 目标面板已有，或经用户确认后自动安装兼容的数据库服务；
- 目标应用与源应用同 `appKey`、同 `name`；默认同版本、同端口/容器配置，跨版本或冲突按高级模式处理；
- 客户端中转传输；
- 单应用迁移，按依赖顺序串行执行。

### 2.2 非 MVP

- 数据库服务型应用（MySQL/PostgreSQL/Redis/MongoDB 自身）的整库迁移；
- Redis 数据；
- 应用目录之外的 Docker named volume / host bind mount；
- host network、GPU、自定义 compose 的完整迁移；
- 网站、容器、Compose、系统设置的迁移；
- 应用版本不一致时的自动升级/降级（允许用户确认后的跨版本迁移，不自动升降级）；
- 目标端口/名称/数据库冲突的全自动处理（高级模式需用户确认；应用名不自动改名）；
- 共享备份账号直传（暂不实现）。

## 3. 1Panel 官方能力边界

| 能力 | 1Panel API | 用途 | 关键限制 |
| --- | --- | --- | --- |
| 应用商店搜索/详情/版本 | `POST /api/v2/apps/search`、`GET /api/v2/apps/:key`、`GET /api/v2/apps/detail/:appId/:version/:type` | 解析目标应用版本和 `appDetailId` | 源/目标应用商店版本可能不同；目标必须存在同 key 同版本 |
| 已安装应用信息 | `POST /api/v2/apps/installed/search`、`GET /api/v2/apps/installed/info/:id` | 读取名称、版本、端口、容器、路径、`env`、`appPorts`、`resourceKeys`、`linkDB` | 现有 OneDash DTO 需要补齐字段 |
| 安装参数 | `GET /api/v2/apps/installed/params/:id` | 读取源应用安装参数/Compose/容器配置 | 需要把数据库 host 字段映射到目标数据库服务 |
| 安装应用 | `POST /api/v2/apps/install` | 在 B 安装同配置应用 | 目标应用名/端口/容器/数据库冲突会失败；目标应用必须先存在才能恢复 |
| 启动/停止/重建 | `POST /api/v2/apps/installed/op` | 一致性模式停源、恢复前停目标、恢复后启动 | 停源会造成源应用停机 |
| 应用备份 | `POST /api/v2/backups/backup`，`type=app` | 生成应用备份 | 只写源面板本地（内部 account 1）；归档包含应用目录和已链接 MySQL/MariaDB/PostgreSQL 的 dump；不含 Redis、外部卷 |
| 备份记录 | `POST /api/v2/backups/record/search`、`record/size`、`record/download` | 查状态、查大小、获取源面板本地路径 | `backupApp` 返回 record 才能可靠跟踪；现有 OneDash 方法返回 void |
| 备份账号 | `GET /api/v2/backups/options`、`POST /api/v2/backups/search` | 选择共享备份账号 | 不返回账号密钥；不能把本地备份直接上传到账号 |
| 计划任务备份 | `POST /api/v2/cronjobs`、`POST /api/v2/cronjobs/handle` | 把应用备份上传到备份账号 | 需要临时创建/删除任务，副作用大；当前阶段不实现 |
| 从账号恢复 | `POST /api/v2/backups/recover` | B 从共享账号下载并恢复 | 依赖 B 配置同一备份账号 |
| 本机文件恢复 | `POST /api/v2/backups/recover/byupload` | B 用已上传到本地的文件恢复 | 不要求 B 有备份记录；必须传 `downloadAccountID`（本地账号 1）和同一 `secret` |
| 文件传输 | `/api/v2/files/download`、`chunkdownload`、`upload`、`chunkupload`、`create`、`delete` | 客户端中转、断点续传、临时目录清理 | 大文件需要客户端临时空间；需要校验大小/哈希 |
| 任务日志 | 任务日志接口 | 等待备份/恢复任务 | 现有 30 秒 TaskWaiter 不够，需长任务轮询 |

### 3.1 应用恢复的硬约束

`AppRecover` 的约束必须在预检阶段处理：

- 目标面板必须已有 **同 `appKey`、同 `name`** 的已安装应用；`app.json` 中 key/name 不匹配会失败。
- MVP 默认同版本；版本不一致时应用文件和数据库结构可能不兼容，必须由用户明确确认后跨版本迁移，不自动升级/降级。
- 恢复会停止目标应用、创建回滚备份、解压、重建数据库、恢复 SQL、替换应用目录、合并 env、启动；失败时尝试回滚。
- `buildRecoverEnv` 只保留目标环境的 `PANEL_DB_HOST`（以及由此派生的 Casdoor 数据源），其余 env 基本来自源备份。也就是说：
  - 目标端口、域名、容器名、数据库用户密码等会回到源配置；
  - 目标安装时必须使用与源相同的端口/容器名等配置，否则恢复后配置会被源覆盖；
  - 目标域名/WebUI 的差异只能在恢复后做“目标覆盖”步骤。
- `reCreateDB` / `reCreatePostgresqlDB` 会删除并重建备份 env 中的数据库和用户；目标同名数据库/用户是破坏性冲突，必须由用户确认覆盖，建议恢复前先做目标库备份。
- 应用备份只对已链接的 MySQL/MariaDB/PostgreSQL 资源做 dump；Redis 不包含；应用目录之外的 Docker named volume / host bind mount 不保证包含。
- 如果应用使用数据库但 `linkDB=false`，或数据库在 1Panel 之外（远程数据库/手工配置），应用备份不会带上该数据库，必须阻断或要求人工迁移。

## 4. 总体架构

```
OneDash Client
├── MigrationController        # 迁移运行状态机、持久化、恢复
├── CapabilityProbe            # 面板版本/API/应用商店/备份/文件能力
├── SourcePanelClient          # A 面板 DioClient（复用现有 server/dio provider）
├── TargetPanelClient          # B 面板 DioClient
├── AppScanner                 # 已安装应用 + 参数 + 依赖扫描
├── MigrationPlanner           # 目标匹配、配置映射、冲突检测、迁移计划
├── TransferService            # 客户端中转 / 共享账号模式
├── MigrationExecutor          # 步骤执行、重试、取消、回滚提示
├── VerificationService        # 恢复后状态校验
└── MigrationStore             # 本地持久化：运行 ID、步骤、记录 ID、临时路径、加密 secret
```

不新增服务端组件，不修改 1Panel。所有面板侧操作使用官方 API；OneDash 只负责“扫描 → 计划 → 调用官方 API → 传输 → 验证”。

### 4.1 迁移单元

以“一个已安装应用”为一个迁移单元，附带：

- `appKey`、`name`、`version`、`appDetailId`；
- 源 `AppInstall` 的 `params`、`env`、`appPorts`、`container`、`path`；
- 资源依赖：`linkDB`、`resourceKeys`、数据库类型/名称/用户；
- 数据范围：应用目录 / MySQL / MariaDB / PostgreSQL / Redis（是否支持）/ 外部卷（是否支持）；
- 目标解析结果：目标 `appDetailId`、目标数据库服务、目标端口/容器、冲突列表。

### 4.2 支持矩阵

| 对象 | 官方能力 | MVP 策略 |
| --- | --- | --- |
| 应用商店普通应用 | 应用备份/恢复 | 支持 |
| 应用 + 已链接 MySQL/MariaDB/PostgreSQL | 应用备份包含 dump | 支持，目标需数据库服务 |
| 应用 + Redis | 应用备份不含 Redis | 标记“不迁移 Redis”，用户确认；持久数据场景阻断 |
| 应用 + 外部 named volume / host path | 应用备份不含 | 检测后阻断或人工处理 |
| 数据库服务应用（MySQL/PostgreSQL/Redis/MongoDB） | 应用备份不含数据库自身数据 | 第二阶段，用数据库备份/恢复适配器 |
| 网站/容器/Compose | 独立备份/恢复 API | 第二阶段，已实现网站（部分）、独立容器、Compose |
| host network / GPU / 自定义 compose | 部分支持 | 检测并阻断，第二阶段再支持 |

## 5. 智能规划

### 5.1 扫描

对源面板：

1. `POST /apps/installed/search` 获取全部已安装应用；
2. 对每个应用取 `GET /apps/installed/info/:id` 和 `GET /apps/installed/params/:id`；
3. 记录 `appKey`、`name`、`version`、`appDetailId`、端口、容器、路径、`env`、`appPorts`、`linkDB`、`resourceKeys`；
4. 从 `params`/`env`/`rawCompose` 提取：
   - HTTP/HTTPS 端口；
   - 数据库类型、数据库名、用户名；
   - Redis 依赖；
   - compose 中的 volume/bind mount；
   - host network、GPU、自定义 compose。

对目标面板：

1. 查应用商店中同 `appKey` 的应用和版本；
2. 查目标已安装数据库服务（MySQL/MariaDB/PostgreSQL 等）；
3. 查目标应用名/容器名/端口/数据库名/用户是否冲突；
4. 检查目标 Docker、磁盘空间、应用商店同步状态、面板版本/API 能力。

### 5.2 目标应用匹配

- 以 `appKey` 匹配目标应用商店；
- 优先精确匹配 `version`；
- 目标无同 key：阻断；
- 目标无同版本：默认阻断；用户明确确认后允许“跨版本迁移”，不自动升级/降级；
- 目标 `appDetailId` 必须由目标面板解析，不能复用源面板的数字 ID；
- 目标安装名必须等于源 `name`，因为 `AppRecover` 会校验 `app.json` 的 name；目标同名冲突不自动改名（1Panel 无改名 API）。默认阻断；高级模式经用户确认后，由 OneDash 先卸载目标同名应用并保留其数据库，再按正常流程安装源应用并恢复。

### 5.3 配置映射

默认“同配置迁移”：

- 应用名：源 `name`；
- 版本：源 `version`；
- 应用商店详情：目标面板解析的 `appDetailId`；
- 参数：以源 `GET /apps/installed/params/:id` 的 `params` 为基线，保留端口、数据库名、数据库用户、密码、应用配置；
- 容器配置：源 `containerName`、`allowPort`、`restartPolicy`、`editCompose`、`dockerCompose`、`cpuQuota`、`memoryLimit`、`specifyIP`、`hostMode`、`webUI`、`type`、`gpu`；
- 数据库 host 字段：替换为目标数据库服务/数据库记录名（`PANEL_DB_HOST_NAME`、`PANEL_DB_HOST` 等按目标环境映射）；
- 端口：默认保持源端口。目标端口被占用时进入高级模式：用户确认后由 OneDash 选择下一个可用端口并写入安装参数，应用按新端口启动；不自动停止其他应用。

**OneDash 当前 DTO 缺口**（实现前需补）：

- `AppInstalledDto`：`env`、`linkDB`、`resourceKeys`、`isEdit`、`webUI`、`dockerCompose`；
- `AppInstalledInfoDto`：`env`、`appPorts`、`recoveryRequired`、`recoveryTaskID`、`restorePending`；
- `AppInstalledParamsDto`：`hostMode`、`webUI`、`type`、`advanced`；
- `AppInstallReq`：`hostMode`、`webUI`、`type`、`gpu`（以及 1Panel 的 `services` 如实际使用）；
- `BackupRecordDto`：`type`、`name`、`detailName`、`from`、`sourceAccountIDs`、`status` 等用于按 task/记录定位；
- `BackupApi.backupApp`：返回 `BackupRecordDto`，支持 `isImmediate`；
- `BackupApi.recoverApp`：`backupRecordID` 改为可选/可为 0，用于模式 B 的跨面板恢复（模式 A 用 `recoverByUpload`）；
- 长任务等待器：替换/扩展 30 秒 `TaskWaiter`。

### 5.4 依赖图

- 节点：应用、数据库服务（MySQL/MariaDB/PostgreSQL）、Redis、其他应用依赖；
- 边：应用 → 数据库服务；应用 → Redis；应用 → 其他应用；
- 拓扑排序：先数据库服务/依赖，再应用；
- 如果数据库服务在目标已存在：复用，不重复安装；
- 如果不存在：向用户推荐安装同款数据库应用（例如目标安装 MySQL app），或要求用户先手动安装；
- 目标数据库服务安装属于有状态操作，默认不静默执行，必须用户确认。

### 5.5 冲突与分级处理

预检至少检查：

- 目标应用名冲突（高级模式：用户确认后由 OneDash 卸载目标同名应用并保留数据库；否则阻断）；
- 目标容器名冲突（高级模式：用户确认后可更换容器名/端口，默认阻断）；
- 目标 HTTP/HTTPS 端口占用（高级模式：用户确认后释放端口/临时停止冲突应用；否则阻断）；
- 目标数据库名/用户名已存在（破坏性冲突，用户确认覆盖；恢复前自动做目标同名数据库备份，备份失败默认阻断，用户确认后可继续）；
- 目标数据库服务缺失或不兼容（用户确认后可自动安装同款数据库应用，或要求手动安装）；
- 目标无同版本但存在其他版本（默认阻断；用户确认后允许跨版本迁移）；目标无该 `appKey` 则阻断；
- 源应用未链接数据库但 env 中存在数据库配置（外部数据库，阻断/人工）；
- Redis 依赖（不迁移数据，阻断或确认）；
- compose 外部卷 / named volume（阻断或人工）；
- host network / GPU / 自定义 compose（不支持则阻断）；
- 目标磁盘空间（如能获取）不足；
- 目标面板 API/版本不支持所需接口；
- 目标已安装同名应用但版本/配置不同（默认阻断；高级模式经用户确认后卸载目标同名应用并保留数据库，再安装源应用；数据库覆盖仍需单独确认）。

### 5.6 迁移计划输出

每个应用生成：

- `status`: `ready` / `needs_decision` / `blocked` / `unsupported`；
- 目标应用版本和 `appDetailId`；
- 目标数据库服务；
- 目标端口/容器/应用名；
- 数据范围：应用目录 + 数据库 dump；Redis/外部卷是否缺失；
- 需要用户确认的事项；
- 预估备份大小（备份完成后通过 record/size 获取）；
- 依赖顺序；
- 传输模式：client relay / shared account。

## 6. 传输方案

### 6.1 模式 A：客户端中转（MVP 默认）

链路：

```
A: POST /backups/backup (type=app, name=appKey, detailName=installName, secret, taskID)
   → 拿 BackupRecord（id/status/taskID）
   → 轮询 record/search + 任务日志，直到 Success
   → POST /backups/record/download (downloadAccountID=1, fileDir, fileName)
   → 得到 A 本地路径
   → GET /files/download（大文件用 /files/chunkdownload）下载到 OneDash 客户端
B: GET /backups/local → 得到 B 本地备份目录
   → 创建临时目录（/files/create）
   → /files/upload 或 /files/chunkupload 上传到 B 临时路径
   → POST /backups/recover/byupload
       type=app, name=appKey, detailName=installName,
       file=B 临时路径, secret=同一 secret, downloadAccountID=1, taskID
   → 轮询 B 任务日志/应用状态
   → 删除 B 临时文件；按用户选择保留/删除 A 备份记录
```

优点：

- 只使用官方备份、文件、恢复 API；
- 不要求 A/B 共享备份账号；
- 不需要创建 cronjob；
- 可在客户端显示进度、断点续传、失败重试。

代价：

- 大备份需要客户端临时空间和带宽；
- 移动端需要后台任务/前台服务，客户端被杀后需要恢复；
- 源备份文件经过客户端，需确保客户端本地临时文件加密/清理。

### 6.2 模式 B：共享备份账号（暂不实现）

> 用户已确认当前阶段不需要共享备份账号；以下仅保留为未来技术备选。

1. A、B 都配置同一个备份账号（或同一对象存储桶）；
2. A 创建一次性 cronjob：
   - `type=app`
   - `AppID` = 源应用 install id
   - `SourceAccountIDs` = A 的备份账号 ID
   - `DownloadAccountID` = A 的备份账号 ID（用于 cronjob 校验/下载）
   - `Secret` = 备份加密口令
   - `Spec` = 一个远期时间；创建后可通过 `POST /cronjobs/status` 暂停调度，再调用 `POST /cronjobs/handle` 执行一次
3. 等待 cronjob 备份记录成功；记录来自 cronjob，文件已上传到共享账号；
4. B 调 `POST /backups/recover`，`downloadAccountID` = B 的备份账号 ID，`file` = `app/<appKey>/<installName>/<fileName>`；
5. 删除 A 的一次性 cronjob 和临时记录（按用户选择）。

注意：

- 1Panel 的 `/backups/backup` 不会上传到账号，必须走 cronjob；
- 备份账号凭据不通过 OneDash 复制，A/B 各自配置；
- 该模式需要确认 A/B 的备份账号指向同一存储路径，且 B 能列出/读取；
- 临时 cronjob 有副作用，必须做失败清理和用户确认；MVP 不默认使用。

### 6.3 加密与校验

- 每个应用的备份 `secret` 随机生成（足够长），在迁移运行中持久化到安全存储；
- 源备份和目标恢复必须使用同一 `secret`；
- 客户端下载后计算 SHA-256，记录文件大小；上传后校验目标文件大小（如 1Panel 文件接口可提供哈希则再校验哈希）；
- secret 不写日志、不写迁移报告、不放进 URL query；
- 迁移记录默认保留，不自动删除；失败现场和未完成的临时文件保留供重试；成功验证后清理客户端临时文件；提供手动清理入口。

### 6.4 一致性

- 1Panel 应用备份 API 没有对 app 生效的 `stopBefore`，备份时源应用可能仍在写入；
- 提供“一致性模式”开关：
  - 备份前调用 A `apps/installed/op` 停止源应用；
  - 备份完成后立即启动源应用；
  - 只在备份窗口停机，不覆盖传输/恢复窗口；
  - 默认关闭，开启时明确提示停机风险；
- 目标恢复由 `AppRecover` 自行停止目标应用并做回滚备份；
- 对数据库服务型应用不要使用“停源应用”策略，需走数据库适配器。

## 7. 执行流程与状态机

### 7.1 运行状态

```
Draft
  → Scanning
  → PlanReady
  → Preflight
  → Running
  → Completed
  → Failed / Cancelled / Paused
```

### 7.2 单应用步骤

```
Pending
  → Preflight
  → InstallingDependencies
  → InstallingTargetApp
  → BackingUpSource
  → Transferring
  → RestoringTarget
  → Verifying
  → Completed
```

步骤规则：

- `Preflight` 无副作用；
- 目标数据库服务/目标应用安装失败：停止该应用迁移，不影响源应用；
- 源备份失败：停止该应用；源应用如被停止则立即启动；
- 传输失败：保留 A 备份记录和 B 临时文件，可续传；
- 恢复失败：保留 B 临时文件，提示 1Panel 回滚结果，允许重试或人工处理；
- 验证失败：保留现场，不自动删除任何数据；
- 每个步骤记录 `taskID`、`recordID`、`filePath`、`secretRef`，支持客户端重启后恢复；
- 目标同一应用/数据库同一时间只允许一个迁移运行（迁移锁）。

### 7.3 取消与重试

- 取消只停止客户端后续步骤；面板侧已启动的任务可能继续，UI 必须说明；
- 取消后不自动删除目标应用/数据库/备份记录；
- 重试只重跑未完成步骤；如果目标恢复已经执行过，默认要求用户确认后再重试（避免重复覆盖）；
- 源备份成功但目标恢复失败：不重新备份，直接重试恢复；
- 目标应用已安装但版本/配置不匹配：默认阻断；高级模式经用户确认后卸载目标同名应用并保留数据库，再重新安装源应用（数据库覆盖仍需单独确认）。

## 8. 恢复后目标覆盖

默认目标配置与源一致；以下差异作为“恢复后覆盖”步骤。MVP 对端口冲突提供高级模式（在安装前选择新端口），域名/WebUI 等差异先做提示，第二阶段支持自动：

- 目标面板的域名/WebUI URL；
- 目标面板 IP/域名导致的应用访问地址；
- 目标端口（默认保持源端口；冲突时进入高级模式，安装前选择新端口并保持使用）；
- 目标环境中的外部 URL、回调地址等。

执行方式：恢复成功后调用 `POST /api/v2/apps/installed/params/update`（需要补 `hostMode/webUI/type/gpu` 等字段）或 `config/update`，并重启应用；每项覆盖必须记录在迁移计划中，用户可关闭。

## 9. UI/UX

### 9.1 入口

- 主入口：服务器详情 → “迁移”；
- 次入口：应用列表多选 → “迁移到另一面板”；
- 备份页 → “跨面板迁移”快捷入口；
- 不把“更多/工具箱”作为唯一入口，避免隐藏多步流程。

### 9.2 向导

1. **选择目标面板**：选择已保存服务器；显示连接/版本/API 能力检查结果。
2. **选择应用**：源面板扫描结果；显示应用名、key、版本、端口、数据库、数据范围；多选；显示“可迁移/需确认/不支持”。
3. **迁移计划**：每个应用的目标版本、目标数据库服务、目标端口/容器、传输模式、缺失数据（Redis/外部卷）、阻断原因；用户确认。
4. **预检**：清单式检查；错误阻断，警告需勾选确认。
5. **执行**：时间线；每个应用的步骤、当前任务日志、进度、重试/暂停/取消；后台运行提示。
6. **结果**：成功/失败；目标应用入口；备份记录 ID；任务日志；清理临时文件；失败原因与恢复建议。

### 9.3 文案与安全

- 明确提示：恢复会覆盖目标应用数据并重建目标数据库；
- 明确提示：Redis、外部卷、数据库服务自身数据不迁移；
- 明确提示：源应用默认不停机；开启一致性模式会停机；
- 备份 secret 只显示一次或保存在安全存储，不写入日志；
- 迁移报告不包含密码、token、数据库密码。

## 10. 实现分期

### Phase 1（MVP）

- 应用商店应用（同 key/name；默认同版本/同端口，跨版本和冲突走高级模式）；
- 已链接 MySQL/MariaDB/PostgreSQL 数据；
- 目标数据库服务已有或用户确认安装；
- 客户端中转；
- 预检、计划、执行、验证、失败保留；
- 扩展 DTO/API：应用 env/资源字段、备份 record 字段、长任务等待器；
- 支持批量选择，按依赖顺序串行执行；依赖图基础版；
- 一致性模式作为可设置项（默认关闭）；
- 端口/名称/数据库冲突高级模式（用户确认；名称冲突时卸载目标同名应用并保留数据库，数据库覆盖前自动备份目标库）；
- 版本不一致、目标数据库服务自动安装均需用户确认；
- 不支持 Redis/外部卷/数据库服务应用/host network/GPU/自定义 compose，检测后阻断。

### Phase 2

- Redis 数据迁移（Redis 备份/恢复适配器）；
- 数据库服务型应用（MySQL/PostgreSQL/MongoDB 整库备份/恢复）；
- 独立数据库迁移（MySQL/MariaDB/PostgreSQL/MongoDB）：目标实例需存在；目标数据库已存在默认阻断，高级模式先备份目标库再覆盖；可确认创建缺失的目标数据库；Redis 因官方 recover-by-upload 无分支仍阻断；
- 共享备份账号 + 临时 cronjob 快速模式（暂不实现，按需再评估）；
- 恢复后目标域名/WebUI 覆盖；
- 多应用并行；
- 网站/容器/Compose 适配器。当前实现覆盖静态、部署、运行时、反向代理、流媒体、子站网站以及独立容器；部署/运行时网站默认要求目标已存在同名应用/运行时，高级模式可自动安装缺失的同款目标应用/运行时（应用安装参数优先复用源应用环境变量，运行时按源运行时配置创建）；反向代理要求源站配置了上游，流媒体使用主域名和端口/算法配置，子站要求目标父站存在并重写 `parentWebsiteID`；带关联数据库的网站默认要求目标已存在同名数据库记录，高级模式可在目标实例自动创建缺失数据库（需目标实例存在）；HTTPS 网站支持证书迁移，无法上传证书时只允许显式 SSL 降级。网站备份归档会重写 `website.json` 中的 `appInstallId`、`runtimeID`、`dbID`、`parentWebsiteID`，SSL 降级时写入 `webSiteSSLId=0` 并关闭域名 SSL；恢复完成后再调用目标网站的 HTTPS 接口关闭 SSL，清除恢复进来的 Nginx SSL 配置。Compose 支持独立 Compose 项目迁移：目标同名项目默认阻断，高级模式允许替换；目标容器冲突阻断；可选择备份期间停止源项目；恢复使用 1Panel 官方 compose 备份归档。需要注意，1Panel `ComposeRecover` 按备份 `compose_meta.json` 中的 `ComposePath` 恢复并删除该目标路径，高级模式仅在源/目标路径一致或确认该路径安全时使用。数据库服务型应用、Redis/Redis Cluster、共享备份账号仍待后续实现；独立数据库（含 MySQL/PostgreSQL cluster，目标实例需存在）的目标实例和目标库自动创建已支持（需用户确认）。

### Phase 3

- 完整面板迁移（网站、数据库、容器、系统设置）；
- 跨版本应用迁移策略；
- 目标冲突自动解决（仅在确认安全时）。

## 11. 验收与测试

### 11.1 契约测试

用 fake 1Panel API 验证：

- 目标应用解析到正确 `appDetailId`；
- 安装参数映射（数据库 host、端口、容器）；
- `backupApp` 返回 record 并正确轮询；
- `record/download` + 文件下载 + 目标上传 + `recoverByUpload` 的请求字段；
- secret 不进入日志；
- 冲突检测（应用名/端口/数据库/版本/Redis/外部卷）。

### 11.2 集成测试（两台真实 1Panel）

至少覆盖：

1. 无数据库应用迁移；
2. 带 MySQL 链接数据库的应用迁移，校验目标数据库数据；
3. 目标端口冲突高级模式/阻断；
4. 目标同名应用高级模式（确认后卸载并保留数据库）/阻断；
5. 目标应用版本不一致需用户确认；
6. 目标数据库冲突覆盖确认与恢复前备份；
7. 目标数据库服务缺失时自动安装确认；
8. Redis/外部卷警告/阻断；
9. 传输中断后恢复；
10. 恢复失败时目标回滚/保留现场；
11. 源应用一致性模式（停止/备份/启动）；
12. 客户端重启后从持久化状态继续。

## 12. 已确认决策与默认实现细节

### 12.1 已确认

1. 第一阶段只覆盖应用商店应用 + 应用自身目录 + 已链接的 MySQL/MariaDB/PostgreSQL 数据。
2. 接受客户端中转（A 本地备份 → 客户端 → B 上传恢复）。
3. 一致性模式作为可设置项，默认关闭。
4. 目标端口/应用名/数据库冲突允许高级模式处理，但必须用户确认，不静默覆盖。
5. 应用版本不一致时允许用户确认后跨版本迁移，不自动升级/降级。
6. 目标数据库服务缺失时允许用户确认后由 OneDash 自动安装同款数据库应用。
7. 共享备份账号直传暂不实现。
8. 目标端口冲突的高级模式接受“选择下一个可用端口，迁移后应用使用新端口”。
9. 目标同名数据库覆盖前，先自动做一次目标数据库备份。
10. 迁移记录和失败现场保留，不自动删除；成功后的临时文件清理，提供手动清理入口。
11. 支持批量迁移多个应用及依赖自动排序，执行时按顺序串行。
12. UI 主入口放在“服务器详情 → 迁移”；应用列表多选和备份页提供快捷入口。

### 12.2 默认实现细节（实现前可调整）

1. 目标同名数据库备份失败时默认阻断；用户确认后可继续，并在迁移记录中标记风险。
2. 目标端口冲突流程：预检提示 → 用户确认临时停止占用端口的应用 → 恢复 → 参数更新改端口 → 启动；任一步失败保留现场。
3. 保留策略：迁移记录、失败现场和未完成临时文件保留；成功验证后清理客户端临时文件；提供手动清理入口。
4. UI：主入口为“服务器详情 → 迁移”；应用列表多选提供“迁移到另一面板”；备份页保留快捷入口。
5. 批量迁移按依赖顺序串行执行，先数据库服务/依赖，再应用；不并行执行同一应用/数据库。
