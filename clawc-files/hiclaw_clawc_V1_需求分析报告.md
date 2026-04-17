# clawc V1 需求分析报告

## 1. 先说结论

这份报告的核心结论只有一句话：

**HiClaw 很适合做 clawc V1 的 Agent 基础设施底座，但它现在还不是 clawc 这类“投研服务产品”本身。**

换句话说：

- **HiClaw 已经有**：多 Agent 团队、任务编排、渠道网关、文件同步、权限隔离、模板化 Worker、Skills/MCP 分发、定时任务、人工在环协作。
- **HiClaw 还没有**：研究对象体系、研究档案、用户画像、服务规则层、WatchTask / ServiceTask / DeliveryTask / ReviewTask、投研后台页面、用户前台触点、正式邮件分发体系、服务化运营数据。

所以，clawc V1 **可以基于当前项目来做**，但正确做法不是“只改几个 Prompt 就上线”，而是：

1. 把 HiClaw 当成 **Agent OS / 执行底座**。
2. 在它上面新增一个 **clawc 业务服务层**。
3. 再补一个 **内部后台 + 最小用户触点前台**。

可以用一句更容易理解的话概括：

**底座已就绪，产品未就绪。**

---

## 2. 本报告的依据

本报告基于三部分材料形成：

1. 需求文档《`clawc_商业计划书_重写版_最终.docx`》
2. 需求文档《`clawc_V1_开发方案总文档_服务化增强修订版.docx`》
3. 当前 HiClaw 仓库中的实际代码、脚本、配置模板、控制器、文档与测试

其中，两份需求文档提出的目标非常明确：

- clawc 不是聊天机器人
- clawc 不是普通资讯站
- clawc 是一个“主动地、节奏化地、像管家一样服务用户”的智能投研团队
- V1 的关键不是“做更多内容”，而是“做出研究资产 + 服务规则 + 多渠道分发 + 持续跟踪”

这意味着：**clawc V1 要的是一个业务系统，而不仅是一个 AI 运行环境。**

---

## 3. clawc V1 真正要的是什么

把两份需求文档翻成最直白的话，clawc V1 其实要六样东西：

1. **研究资产中枢**
   要能管理研究对象、研究档案、历史观点、事件更新、风险判断。

2. **服务规则系统**
   要知道“谁该被提醒、何时提醒、提醒到什么程度、什么时候继续跟踪、什么时候静默吸收”。

3. **Agent 执行系统**
   要有平台级 Agent、资产级 Agent、SOP、审核链路、分发链路。

4. **多渠道服务能力**
   要把内容送到邮件、Telegram、企业微信等渠道，而不是只留在网站里。

5. **内部后台**
   要有人能管理研究对象、Agent、SOP、审核、事件、运行日志。

6. **最小用户触点**
   至少要让用户看到：
   - Today Briefing
   - What We’re Watching
   - Alerts & Follow-up
   - Service Settings

这六样里，HiClaw 目前最强的是第 3 项的“执行底座”，第 4 项里的一部分“渠道与调度能力”，以及一小部分第 5 项所需的“控制接口”。

---

## 4. 当前项目在整个方案里的正确位置

```mermaid
flowchart TB
    subgraph A["HiClaw 当前已具备的底座"]
        A1["Manager / Worker / Team 调度"]
        A2["Higress 网关 + MCP 权限控制"]
        A3["Matrix / 多渠道接入基础"]
        A4["MinIO 文件同步与共享"]
        A5["Heartbeat / Cron / 生命周期管理"]
        A6["Worker 模板市场 / Skills 分发"]
        A7["Worker 端口暴露与服务发布"]
    end

    subgraph B["clawc V1 仍需新增的业务层"]
        B1["研究对象与研究档案"]
        B2["用户画像与服务策略"]
        B3["事件入库 / 更新 / 审核 / 分发"]
        B4["WatchTask / ServiceTask / DeliveryTask"]
        B5["后台页面与用户前台触点"]
        B6["邮件 / Telegram / 企业微信正式服务分发"]
    end

    A1 --> B3
    A2 --> B3
    A3 --> B6
    A4 --> B1
    A5 --> B4
    A6 --> B3
    A7 --> B5
```

这个图说明了一件很重要的事：

**HiClaw 能把“AI 团队怎么组织起来”这件事解决掉，但它还没有把“投研服务怎么做成产品”这件事解决掉。**

---

## 5. 需求映射总表

下面这张表是本报告最关键的判断表。

| 需求域 | 当前状态 | 判断 |
|---|---|---|
| 多 Agent 团队协作 | 已内建 | 可直接复用 |
| Manager / Worker / Team 组织结构 | 已内建 | 可直接复用 |
| 声明式创建 Worker / Team / Human | 已内建 | 可直接复用 |
| Worker 模板市场 / 包导入 | 已内建 | 可直接复用 |
| Skills / MCP 分发 | 已内建 | 可直接复用 |
| Heartbeat / 定时任务 / 周期执行 | 已内建 | 可直接复用 |
| 服务暴露（预览站点 / API） | 已内建 | 可复用，但不够产品化 |
| Manager 多渠道接入 | 已内建但需配置 | 可用于管理端触达 |
| Worker 直接挂 Telegram / 企业微信等渠道 | 部分支持 | 能做，但不是当前一等公民能力 |
| 邮件欢迎信 / SMTP | 已有一小部分 | 只能算账号通知，不是业务分发 |
| 研究对象 ResearchObject | 未内建 | 必须开发 |
| 研究档案 ResearchProfile | 未内建 | 必须开发 |
| 用户画像 UserProfile | 未内建 | 必须开发 |
| 服务规则 ServicePolicy | 未内建 | 必须开发 |
| WatchTask / ServiceTask | 未内建 | 必须开发 |
| DeliveryTask / ReviewTask 业务对象 | 未内建 | 必须开发 |
| 研究更新 InsightUpdate | 未内建 | 必须开发 |
| 事件入库与识别主链 | 未内建 | 必须开发 |
| 晨报 / 晚报 / 打断式提醒业务逻辑 | 未内建 | 必须开发 |
| 后台页面 | 未内建 | 必须开发 |
| 用户前台最小触点 | 未内建 | 必须开发 |
| 网站内容中枢 | 未内建 | 必须开发 |

---

## 6. 已经内建、可以直接复用的能力

### 6.1 Agent 团队底座已经非常完整

HiClaw 当前已经具备：

- Manager 负责总控
- Worker 负责执行
- Team Leader + Team Worker 负责小队协作
- Human 负责人类权限接入
- Matrix 房间内的人机共视协作
- Skills 分发
- MCP Server 授权
- Worker 模板市场与 package 导入

这部分和 clawc V1 的“平台级 Agent / 资产级 Agent / 审核协作 / 分工执行”非常契合。

**适合复用的原因**：

- clawc 本来就需要“一个会调度的总控”
- 也需要“多个不同角色的执行 Agent”
- 还需要“人工随时插手”
- 这些正是 HiClaw 当前最成熟的部分

### 6.2 定时、巡检、持续执行能力已经有了

clawc V1 要晨报、晚报、盘中监控、持续跟踪。

HiClaw 当前已经有：

- Heartbeat 机制
- 无限任务 / 周期任务
- Worker 空闲停机与自动拉起
- Cron Job 检测与保活

这意味着：

- “早上 8 点生成 Today Briefing”
- “盘中持续巡检重点对象”
- “晚间汇总 Review / Follow-up”

这些都**不需要从零发明调度框架**，可以建立在现有 Heartbeat / Cron / 状态管理之上。

### 6.3 多渠道“管理触达”已经有基础

当前仓库已经明确支持：

- Manager 支持 Matrix 之外的多渠道通信
- 可设置 primary channel
- 可做跨渠道升级通知

这很适合 clawc 的内部运营场景，例如：

- 运营负责人在 Telegram 上收异常提醒
- 审核人不在 Matrix 房间时，Manager 跨渠道追问
- 高风险事件需要跨渠道拉人决策

### 6.4 Worker 模板、技能市场、包导入已经有了

这对 clawc V1 很重要，因为需求文档明确要求：

- 3 到 5 个重点对象用专属 Agent
- 其余对象用共享资产类型 Agent

当前 HiClaw 已经支持：

- 通过 package 导入 Worker
- 通过 Nacos 市场搜索并安装 Worker 模板
- 给 Worker 安装和分发技能

这意味着 clawc 后续完全可以把：

- `科技股重点对象分析师`
- `宏观事件监控 Agent`
- `Crypto 链上观察 Agent`
- `晚报改写 Agent`
- `风控审查 Agent`

这些都做成模板化 Worker 或 Team。

### 6.5 服务暴露能力可以承接未来网站与控制台

HiClaw 目前支持把 Worker 内部端口通过 Higress 暴露出来。

这对于 clawc 很有价值，因为：

- 后台控制台可以先做成一个独立服务
- 最小用户前台也可以先作为单独服务部署
- API 服务可以先跑在 Worker 或专门服务容器里

但要注意：当前暴露能力更像“开发预览 / 内网服务发布能力”，还不是完整的用户产品发布系统。

---

## 7. 哪些能力主要靠配置和 Agent 设置就能落地

这部分不用大改代码，但必须认真设计配置。

### 7.1 Manager 运行时建议

**建议：clawc 的管理入口优先使用 CoPaw Manager 运行时。**

原因很简单：

- 当前 `copaw` 代码里已经定义了 `telegram`、`wecom`、`dingtalk`、`feishu`、`discord`、`weixin` 等 channel config
- 比起 OpenClaw Worker 的“先插件再手改配置”路径，CoPaw 路径更适合服务化产品

建议设置：

- `HICLAW_MANAGER_RUNTIME=copaw`
- 管理端 primary channel 指向运营负责人最常用的即时渠道
- 管理端 heartbeat 与市场节奏对齐

### 7.2 V1 建议的 Agent 角色拆分

clawc V1 不应该一开始就让每个对象都拥有自己的专属系统。

建议先按下面方式配置：

| Agent / Team | 职责 |
|---|---|
| `research-ops-manager` | 总控、任务协调、升级与追踪 |
| `event-triage-team` | 事件识别、去噪、归类、打标签 |
| `asset-research-team` | 对重点对象或资产类型生成更新 |
| `review-team` | 高风险内容审查、证据检查、降噪 |
| `delivery-team` | 渠道改写、分发、跟进状态 |
| `service-ops-team` | 节奏维护、用户触点、服务设置管理 |

### 7.3 重点对象与共享对象的 Agent 策略

按需求文档的 V1 范围，推荐：

- 3 到 5 个重点对象：使用专属 Worker / Team
- 其余对象：使用“资产类型共享 Agent”

例如：

- `nvda-asset-agent`
- `btc-asset-agent`
- `macro-shared-agent`
- `equity-shared-agent`
- `crypto-shared-agent`

### 7.4 调度节奏建议

现有 Heartbeat / 无限任务能力可以这样映射：

- 晨间任务：Today Briefing、overnight 风险、今日优先事项
- 盘中任务：事件 triage、高优先级打断
- 晚间任务：晚报、复盘、待跟踪清单

### 7.5 当前就能靠配置做出来的“半成品能力”

以下功能可以先靠配置拼出来一个可用版本：

- 运营侧多 Agent 协作
- 内部审查链路
- 重点对象的定时跟踪
- 通过 Telegram / 企业微信给内部运营或审核人发通知
- 通过暴露端口发布一个内部后台原型

但这些都只是“能跑起来”，还不是“完整产品”。

---

## 8. 需要额外从 ClawHub 引入的 Skills

先说明一个边界：

**当前仓库证明了 Skills 市场和安装机制已经存在，但本次分析没有直接联网枚举 ClawHub/市场目录。**

所以，下面列的是**明确需要的技能类型与建议技能名**。实际落地时，需要按市场中的真实包名核对。

### 8.1 P0 级建议 Skills

| 建议 Skill 名 | 用途 | 对应需求 |
|---|---|---|
| `market-news-monitor` | 监控新闻、快讯、媒体源 | 事件入库、盘中提醒 |
| `filing-announcement-reader` | 读取财报、公告、监管文件 | ResearchProfile / InsightUpdate |
| `macro-policy-tracker` | 跟踪宏观事件、政策变化 | CEO / 家办场景 |
| `price-volatility-monitor` | 跟踪价格、波动、阈值事件 | P0 / P1 风险提醒 |
| `research-digest-writer` | 把研究更新改写成晨报/晚报 | Today Briefing / 晚报 |
| `evidence-citation-checker` | 做证据校验、引用整理 | 高风险审核 |
| `service-message-rewriter` | 按渠道与角色改写内容 | Telegram / 邮件 / 企业微信分发 |
| `delivery-followup-tracker` | 跟踪是否发送、是否跟进 | Alerts & Follow-up |

### 8.2 如果覆盖加密资产，还需要这些 Skills

| 建议 Skill 名 | 用途 |
|---|---|
| `crypto-onchain-monitor` | 跟踪链上地址、资金异动、链上事件 |
| `token-sentiment-tracker` | 跟踪情绪、主流讨论、舆情变化 |

### 8.3 如果做用户服务层，还需要这些 Skills

| 建议 Skill 名 | 用途 |
|---|---|
| `crm-profile-sync` | 用户画像、关注对象、服务偏好同步 |
| `service-policy-planner` | 按用户角色生成服务策略建议 |
| `website-cms-publisher` | 将审核通过内容发布到网站内容中枢 |

### 8.4 这部分为什么不能只靠当前内建 Skills

当前仓库内建的 Manager/Worker Skills，偏重于：

- Worker 生命周期
- Team 管理
- 任务管理
- GitHub / MCP
- 文件同步

它们很强，但它们不是投研业务技能。

所以 clawc 必须引入一批**面向投研场景的业务 Skill**。

---

## 9. 需要额外从 ClawHub 引入的 Plugins

这一部分要分两种情况看。

### 9.1 如果继续以 OpenClaw Worker 为主

那就需要比较明确地补 channel plugin。

| 建议 Plugin 类型 | 用途 | 说明 |
|---|---|---|
| `openclaw-channel-telegram` | Telegram Bot 收发 | 适合提醒、快讯、轻互动 |
| `openclaw-channel-wecom` | 企业微信收发 | 适合企业用户服务 |
| `openclaw-channel-dingtalk` | 钉钉收发 | 当前仓库已有同类接入示例 |
| `openclaw-channel-email` | 邮件发送/接收 | 若市场没有，建议自建 |

这里最关键的现实问题是：

**当前 Worker 的一等公民配置模板仍然是 Matrix。**

也就是说，OpenClaw Worker 挂多种业务渠道现在可以做，但更像“高级改装”，不是已经产品化封装好的能力。

### 9.2 如果转向 CoPaw 作为服务侧运行时

那么插件压力会小很多，因为 CoPaw 配置层已经直接定义了：

- `telegram`
- `wecom`
- `dingtalk`
- `feishu`
- `discord`
- `weixin`

在这种路径下，更需要补的是：

- 令牌注入机制
- 用户级渠道绑定
- 服务分发业务逻辑

而不一定是大量额外插件。

### 9.3 邮件是个特殊点

当前 HiClaw 已经有一点点邮件能力，但那只是：

- Human 创建后发欢迎邮件

它**不是**：

- 晨报发送系统
- 事件提醒系统
- 用户订阅退订系统
- 模板化邮件排版系统
- 送达跟踪与失败重试系统

所以邮件分发更可能需要：

- 额外插件
- 或独立 Delivery Service
- 或外部 ESP / SMTP 集成服务

---

## 10. 必须新增开发的部分

这一部分是最重要的，也是工作量最大的部分。

### 10.1 必须新增一个 clawc 业务服务层

**推荐做法：新增独立目录 `clawc-service/`，不要把所有业务逻辑直接塞进 `hiclaw-controller/` 或 Manager Prompt。**

原因：

1. 需求文档里的对象很多，而且都是长期状态对象。
2. 这些对象需要可查询、可审核、可追溯、可统计。
3. 如果只靠 `state.json`、`memory/`、Prompt 和记忆文件来做，系统会很快失控。

建议在 `clawc-service/` 中新增这些模块：

```text
clawc-service/
├── api/                  # 对后台和前台提供 API
├── domain/               # 业务对象定义
├── scheduler/            # 晨报/晚报/盘中巡检/跟踪调度
├── delivery/             # 邮件/Telegram/企业微信分发
├── review/               # 审核队列与审核规则
├── orchestrator/         # 研究主链 + 服务主链编排
├── connectors/           # 新闻、公告、行情、链上等外部数据接入
└── persistence/          # 数据库存储
```

### 10.2 需要新增的业务对象

以下对象在当前项目中都没有，需要新增：

- `ResearchObject`
- `ResearchProfile`
- `Event`
- `InsightUpdate`
- `UserProfile`
- `ServicePolicy`
- `WatchTask`
- `ServiceTask`
- `DeliveryTask`
- `ReviewTask`
- `OrchestrationRun`
- `StepRun`
- `OptimizationLog`

这些对象不建议继续塞在现有 `Worker / Team / Human` CRD 里混用。

更合理的做法有两种：

1. **业务服务自己的数据库表**
2. **单独新增 clawc 业务 CRD / API**

对 V1 来说，优先推荐第 1 种。

### 10.3 需要新增后台页面

需求文档明确要求的后台页，当前项目都没有成型实现：

- 研究对象页
- Agent 管理页
- SOP 管理页
- 事件/任务页
- 审核页
- 运行日志页

建议新增：

```text
clawc-console/
├── research-objects/
├── agents/
├── sop/
├── events/
├── review/
└── runs/
```

### 10.4 需要新增最小用户前台

当前 HiClaw 的前台是 Element Web，它是协作 IM，不是 clawc 的内容中枢网站。

clawc 需要至少新增一个轻量前台：

```text
clawc-web/
├── today-briefing/
├── watching/
├── alerts/
└── settings/
```

建议 V1.5 前先做最小版，不要一开始做很重的网站。

### 10.5 需要新增正式的分发服务

建议新增一个独立 Delivery 层，而不是让研究 Worker 直接面对最终用户渠道。

推荐流程如下：

```mermaid
sequenceDiagram
    participant Data as 外部数据源
    participant Svc as clawc-service
    participant Team as HiClaw Agent Team
    participant Review as 审核人
    participant Del as Delivery Service
    participant User as 用户渠道

    Data->>Svc: 事件 / 公告 / 行情 / 风险变化
    Svc->>Team: 派发研究与改写任务
    Team->>Svc: 回写 InsightUpdate / 风险结论
    Svc->>Review: 创建 ReviewTask（必要时）
    Review->>Svc: 审核通过 / 驳回 / 修订
    Svc->>Del: 生成 DeliveryTask
    Del->>User: 邮件 / Telegram / 企业微信分发
```

这样做的好处是：

- 渠道能力集中管理
- 用户节奏控制集中管理
- Worker 不需要每个都直接接触用户渠道
- 更符合“服务化增强版”文档的设计

---

## 11. 需要修改的现有代码位置

下面是最具体的“改哪里”部分。

### 11.1 `hiclaw-controller/` 需要补的点

#### A. 扩展基础资源能力

建议优先关注这些文件：

- `hiclaw-controller/api/v1beta1/types.go`
- `hiclaw-controller/internal/controller/worker_controller.go`
- `hiclaw-controller/internal/controller/team_controller.go`
- `hiclaw-controller/internal/controller/human_controller.go`
- `hiclaw-controller/internal/server/http.go`

#### B. 具体建议

1. **在 `types.go` 中新增一等公民渠道绑定结构**

当前 `WorkerSpec` 里只有 `channelPolicy`，它本质上是 Matrix allowlist 控制，不是业务渠道配置。

建议新增类似结构：

```go
type ChannelBindingSpec struct {
    Type        string `json:"type"`        // telegram | wecom | email | ...
    SecretRef   string `json:"secretRef"`   // bot token / webhook secret
    TargetRef   string `json:"targetRef"`   // chat_id / user_id / mailing list / ...
    PluginRef   string `json:"pluginRef"`   // 需要加载的插件或 runtime adapter
    Enabled     bool   `json:"enabled"`
}
```

并在 `WorkerSpec` / `TeamWorkerSpec` 中增加：

- `channelBindings []ChannelBindingSpec`
- 或 `deliveryProfileRef`

2. **补完 Team / Human 更新逻辑**

当前控制器里已经有明显 TODO：

- Team 更新未实现
- Human 权限变更重算未实现
- Human 删除后的房间清退未实现

这对 clawc 很重要，因为未来：

- 用户订阅会变
- 用户关注对象会变
- 团队成员会增减

这些都要求控制面支持动态更新。

3. **扩展 `internal/server/http.go`**

当前 HTTP 接口更像“基础设施 apply/list/delete 接口”，还不是业务 API。

建议补：

- 资源详情状态接口
- 批量更新接口
- 渠道绑定更新接口
- 认证与权限控制
- 供 `clawc-service` 调用的稳定 Provision API

### 11.2 Worker 配置生成链需要补的点

建议关注这些文件：

- `manager/agent/skills/worker-management/scripts/create-worker.sh`
- `manager/agent/skills/worker-management/scripts/update-worker-config.sh`
- `manager/agent/skills/worker-management/scripts/generate-worker-config.sh`
- `manager/agent/skills/worker-management/references/worker-openclaw.json.tmpl`
- `shared/lib/merge-openclaw-config.sh`

#### 具体要补什么

1. **把多渠道配置从“手工改 json”升级成“声明式生成”**

现在 Worker 模板默认只生成 Matrix。

如果 clawc 要批量创建：

- 不同 Telegram bot 的 Worker
- 不同企业微信机器人的 Delivery Worker

那么就必须让 `generate-worker-config.sh` 能按 spec 自动写入：

- `channels.telegram`
- `channels.wecom`
- 对应 plugin load paths
- 对应 secret 引用

2. **让 `create-worker.sh` / `update-worker-config.sh` 接收渠道参数**

现在脚本主要接：

- `--model`
- `--skills`
- `--mcp-servers`
- `--package-dir`

建议新增：

- `--channel-bindings`
- `--plugin-paths`
- `--channel-secrets-ref`

3. **保留现有 merge 优势，但产品化它**

好消息是，当前 `merge-openclaw-config.sh` 已经明确允许“Worker 本地额外 channels / plugins 被保留”。

这说明底层方向是对的。

接下来要做的不是推翻，而是把它升级成：

- 批量化
- 模板化
- 可审计
- 可由控制器驱动

### 11.3 CoPaw 方向需要补的点

如果要走 `copaw` 作为服务侧运行时，建议关注：

- `manager/scripts/init/start-copaw-manager.sh`
- `manager/scripts/init/bridge-manager-config.py`
- `copaw/src/copaw_worker/bridge.py`
- `copaw/src/copaw_manager/config/config.py`

当前 CoPaw 的优点是：

- 已有较完整的 channel config 类型定义

但当前 bridge 逻辑自动桥接的仍主要是：

- Matrix
- 模型
- embedding config

如果要让 CoPaw Worker 真正一等公民地跑 Telegram / 企业微信服务，需要继续补：

- 非 Matrix channels 的桥接逻辑
- channel secret 注入
- 每 Worker 独立 bot token 的声明式装配

---

## 12. 推荐的实施路线

### 12.1 推荐路线

**推荐方案：`HiClaw 底座 + clawc-service + clawc-console + clawc-web`**

```mermaid
flowchart LR
    A["HiClaw 底座<br/>Agent / Team / Skills / MCP / Gateway"] --> B["clawc-service<br/>业务对象 / 服务规则 / 调度 / 审核 / 分发"]
    B --> C["clawc-console<br/>内部后台"]
    B --> D["clawc-web<br/>最小用户触点"]
    B --> E["邮件 / Telegram / 企业微信"]
```

### 12.2 不推荐路线

**不推荐**只靠下面这些东西硬做完整 V1：

- Manager Prompt
- Worker Prompt
- `state.json`
- `memory/`
- `shared/tasks/`

原因是这会让系统：

- 状态不可查询
- 审核不可追溯
- 服务规则不可维护
- 用户服务历史不可统计
- 产品能力严重依赖 Prompt 稳定性

### 12.3 分阶段建议

| 阶段 | 目标 |
|---|---|
| Phase 1 | 先把 `clawc-service` 的核心对象、调度、审核、分发接口搭起来 |
| Phase 2 | 接入 HiClaw 作为执行层，跑通事件 → 更新 → 审核 → 分发主链 |
| Phase 3 | 做 `clawc-console` 内部后台 |
| Phase 4 | 做 `clawc-web` 的最小前台触点 |
| Phase 5 | 再考虑更重的网站内容中枢与个性化体验 |

---

## 13. 对需求可实现性的最终判断

### 13.1 能不能做

**能做。**

而且 HiClaw 很适合做这个项目的底座。

### 13.2 现在离需求还有多远

如果把需求拆成“底座层”和“产品层”：

- **底座层**：已经有相当不错的基础
- **产品层**：还需要明显的新增开发

### 13.3 哪些需求最容易被误判

最容易被误判的是下面三件事：

1. **多渠道不是“能收消息”就算完成**
   clawc 需要的是带用户策略、优先级、打扰控制、跟踪逻辑的服务分发。

2. **晨报晚报不是“定时发一段话”就算完成**
   它们背后需要对象体系、更新体系、审核体系、分发体系。

3. **问答不是产品起点**
   需求文档已经反复强调，clawc 的底层资产必须是研究档案和持续跟踪，而不是一个会聊天的框。

### 13.4 最终一句判断

**如果把 HiClaw 当成“clawc 的操作系统和执行底座”，当前项目非常合适。**

**如果想直接把当前项目当成“clawc 成品”，那还差一个完整的业务服务层、控制台和前台。**

---

## 14. 给决策层的落地建议

如果目标是尽快做出 clawc V1，我建议按下面思路决策：

1. 立项时就明确：
   **HiClaw = 底座，不是成品。**

2. 产品上优先做：
   - 研究对象
   - 用户画像
   - 服务规则
   - 审核与分发
   - 最小前台触点

3. 技术上优先做：
   - `clawc-service/`
   - 多渠道 Delivery 层
   - CoPaw/插件化渠道接入方案
   - Agent 模板与业务 Skills

4. 组织上优先做：
   - 先定义 3 到 5 个重点对象 Agent
   - 再定义共享资产类型 Agent
   - 不要一开始追求“全资产全覆盖”

这会是最稳、最符合需求文档、也最容易在 V1 做出服务感的一条路线。

---

## 15. 建议额外接入的 MCP 服务器

虽然你这次主要要求我判断 Skills 和 Plugins，但从需求文档看，clawc 真正落地时还需要一批 MCP 才能把研究链路跑顺。

建议优先准备：

| 建议 MCP | 用途 |
|---|---|
| `news-feed-mcp` | 新闻、快讯、媒体源抓取 |
| `filings-mcp` | 财报、公告、监管文件、政策原文读取 |
| `market-data-mcp` | 行情、价格、波动、阈值监控 |
| `crypto-data-mcp` | 链上数据、地址行为、代币监控 |
| `email-delivery-mcp` | 正式邮件发送、模板渲染、送达回执 |
| `crm-mcp` | 用户画像、订阅偏好、关系标签同步 |
| `web-search-mcp` | 开放网页搜索与证据补充 |

原因很简单：

- Skills 解决“Agent 怎么做”
- Plugins 解决“Agent 怎么连渠道”
- MCP 解决“Agent 能调哪些外部系统和数据”

clawc 这种投研服务产品，三者缺一不可。

---

## 16. 关键代码依据与落点

为了方便后续开发，这里把本报告最关键的判断，直接对应到当前仓库里的代码位置。

### 16.1 证明 HiClaw 适合作为底座的关键位置

- `docs/architecture.md`
  说明了 Manager、Worker、Higress、Tuwunel、MinIO、Element 的整体架构。
- `hiclaw-controller/api/v1beta1/types.go`
  说明当前一等公民资源是 `Worker / Team / Human`。
- `hiclaw-controller/internal/controller/worker_controller.go`
  说明 Worker 的创建、更新、删除、package 部署已经成型。
- `manager/agent/skills/hiclaw-find-worker/SKILL.md`
  说明 Worker 模板市场 / Nacos 导入已经成型。

### 16.2 证明“多渠道有基础，但 Worker 业务渠道仍不够产品化”的关键位置

- `docs/manager-guide.md`
  明确写了 Manager 支持 Matrix 之外的多渠道通信与 primary channel。
- `manager/agent/skills/worker-management/references/worker-openclaw.json.tmpl`
  当前 Worker 默认模板仍然只生成 Matrix channel。
- `shared/lib/merge-openclaw-config.sh`
  明确保留 Worker 本地额外 `channels` 与 `plugins`，说明可以扩展，但仍是偏手工扩展路径。
- `docs/zh-cn/dingtalk-setup-guide.md`
  已经给出了“手工给 Worker 加 plugin + channel”的接入范式，证明这条路能走通。
- `copaw/src/copaw_manager/config/config.py`
  CoPaw 已经原生定义了 `telegram / wecom / dingtalk / feishu / discord / weixin` 等 channel config。
- `copaw/src/copaw_worker/bridge.py`
  当前 bridge 自动桥接重点仍是 Matrix，而不是完整多渠道桥接。

### 16.3 证明“调度与持续执行底座已具备”的关键位置

- `manager/agent/skills/task-management/references/infinite-tasks.md`
  说明无限任务 / 周期任务已经存在。
- `manager/agent/HEARTBEAT.md`
  说明 heartbeat 已经承担巡检、触发与追踪职责。
- `manager/agent/skills/worker-management/scripts/lifecycle-worker.sh`
  说明 Worker 有 cron 检测、空闲停机、自动保活逻辑。

### 16.4 证明“服务发布与前台承载能力有基础”的关键位置

- `docs/declarative-resource-management.md`
  说明 Worker / Team Worker 可以 `expose` 端口。
- `manager/agent/skills/service-publishing/SKILL.md`
  说明当前已经支持通过 Higress 暴露服务。
- `hiclaw-controller/internal/controller/expose.go`
  说明端口暴露会自动生成 domain / service source / route。

### 16.5 证明“产品层仍需新增开发”的关键位置

- `hiclaw-controller/internal/server/http.go`
  当前 HTTP 接口仍是基础 apply/list/delete 风格，不是投研业务 API。
- `hiclaw-controller/internal/controller/team_controller.go`
  Team 更新逻辑仍有 TODO。
- `hiclaw-controller/internal/controller/human_controller.go`
  Human 更新与删除后的权限清理仍有 TODO。
- 全仓库搜索结果中不存在：
  `ResearchObject / ResearchProfile / UserProfile / ServicePolicy / WatchTask / ServiceTask / InsightUpdate / DeliveryTask / ReviewTask`
  说明这些核心业务对象还没有实现。
