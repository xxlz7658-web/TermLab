# 02. 系统架构与技术选型文档

## 1. 架构设计目标

1. **端侧自治（Local-First & Direct SSH）**：不依赖云端中转服务，App 直接通过 TCP/SSH 与用户服务器通信，所有教程内容以版本化静态资源内置（预留远程订阅/导入接口）。
2. **终端交互与教学逻辑解耦**：用户在终端里的自由输入与教程引擎的自动校验互不污染——系统探测、环境准备、效果采样不得在用户终端刷出杂乱命令。
3. **高可测试性**：将 SSH 传输层抽象为接口（`SshSessionTransport`），使得教程状态机、ANSI 清洗器、校验引擎均可在无真实服务器的条件下通过 Mock 单元测试覆盖。
4. **跨端一致性**：基于 Flutter 单一代码库覆盖 iOS / Android，并通过响应式布局适配平板横屏。

---

## 2. 技术选型清单

| 类别 | 选型包名 | 版本建议 | 选型理由 |
| :--- | :--- | :--- | :--- |
| **应用框架** | Flutter / Dart | Flutter 3.27+ / Dart 3.6+ | 高性能自绘引擎，确保终端高频刷新帧率稳定 |
| **SSH 客户端** | `dartssh2` | `^2.9.0` | 纯 Dart 实现，跨 iOS/Android 无需维护 C/Rust FFI；原生支持 PTY Shell 与独立 `execute()` 通道、Ed25519/RSA/ECDSA 密钥、Keepalive |
| **终端模拟器** | `xterm` | `^4.0.0` | Flutter 生态最成熟的 VT100/xterm 终端组件，支持 ANSI 颜色、滚动缓冲、选区复制、自定义光标与主题，且与 `dartssh2` 同源生态契合度极高 |
| **状态管理** | `flutter_riverpod` + `riverpod_annotation` | `^2.6.0` | 声明式依赖注入与异步状态管理，天然适合管理 SSH 连接流、终端生命周期与教程步骤状态机 |
| **路由导航** | `go_router` | `^14.6.0` | 官方推荐声明式路由，支持路径参数（如 `/workspace/:lessonId`）与路由重定向 |
| **本地数据库** | `drift` + `sqlite3_flutter_libs` | `^2.22.0` | 编译期 SQL 类型安全、自动生成响应式 Stream，支持结构化表查询与平滑版本迁移 |
| **安全凭证存储** | `flutter_secure_storage` | `^9.2.0` | iOS 使用 Keychain，Android 使用 EncryptedSharedPreferences / Keystore，隔离存放 SSH 密码与私钥 |
| **数据建模** | `freezed` + `json_serializable` | `^2.5.0` | 不可变数据类、Union Type（适合定义多态的校验规则与可视化效果模型）、高效 JSON 反序列化 |
| **密钥生成** | `cryptography` / `pinenacl` | 按需 | 支持 App 端本地生成 Ed25519 密钥对，降低新手配置公钥门槛 |
| **国际化与图标** | `flutter_localizations` + `lucide_icons` | 最新稳定版 | 清晰的命令行与开发语义图标体系 |

---

## 3. 总体分层架构

项目采用 **Feature-First + Clean Architecture** 架构，依赖方向严格由外向内（Presentation -> Application/Domain <- Infrastructure）：

```mermaid
graph TB
    subgraph Presentation["表现层 (UI / Widgets)"]
        P1[服务器管理页]
        P2[课程列表页]
        P3[教学工作台页<br/>分屏教程 + xterm 视图 + 辅助键盘 + 效果卡片]
    end

    subgraph Application["应用状态层 (Riverpod Controllers / State Machines)"]
        A1[ServerConnectionController]
        A2[TutorialSessionController]
        A3[TerminalInputGuard]
    end

    subgraph Domain["领域层 (核心业务逻辑 - 纯 Dart)"]
        D1[TutorialEngine 状态机]
        D2[VerificationEngine 多策略校验器]
        D3[EffectDiffEngine 效果对比引擎]
        D4[CommandSafetyAnalyzer 高危命令检测]
        D5[AnsiParser & OutputBuffer]
    end

    subgraph Infrastructure["基础设施层 (外部通信与持久化)"]
        I1[DartSsh2ClientAdapter<br/>双通道 SSH 会话]
        I2[CourseAssetRepository<br/>JSON 教程加载]
        I3[DriftDatabase<br/>服务器元信息/学习进度]
        I4[SecureCredentialStore<br/>Keychain / Keystore]
    end

    P1 --> A1
    P2 --> A2
    P3 --> A2
    P3 --> A3

    A1 --> I1
    A1 --> I3
    A1 --> I4

    A2 --> D1
    A2 --> D2
    A2 --> D3
    A2 --> I2
    A3 --> D4

    D1 --> D5
    D2 --> I1
    D3 --> I1
    A3 --> I1
```

---

## 4. 核心架构设计：双通道 SSH 会话机制

在单个 SSH TCP 连接（`SSHClient`）上，SSHv2 协议原生支持多路复用多个逻辑通道（Channel）。TermLab 利用这一特性构建 **双通道会话架构**：

| 通道类型 | 底层实现 | 职责 | 特性 |
| :--- | :--- | :--- | :--- |
| **交互通道 (Interactive PTY Channel)** | `client.shell(pty: SSHPtyConfig(...))` | 绑定到前端 `xterm` 组件，承载用户真实敲击的每一条命令和实时回显 | 有 PTY、有颜色、支持交互式程序（`vim`/`top`/`less`）、挂载轻量级 Prompt 完成信号钩子 |
| **探针通道 (Silent Exec Channel)** | `client.run(cmd)` / `client.execute(cmd)` | 1. 课程初始化（创建沙盒目录、生成素材文件）<br/>2. 后台状态校验（检查文件是否存在、权限位、内容哈希）<br/>3. 采集效果快照（执行前/后的目录树、文件 `stat`） | 无 PTY、对用户终端完全不可见、执行完毕自动关闭通道、超时可控 |

### 4.1 为什么必须采用双通道？
如果把校验命令（如 `stat -c %a notes`）直接塞进用户正在使用的交互式 Shell：
1. 终端界面会出现大量不属于用户输入的脏输出，破坏教学观感；
2. 若用户当前正处于 `less`、`cat` 等待输入等阻塞态，注入校验命令会直接出错或写入用户文件。

使用独立的 Exec 通道后，**用户终端始终干净如原生 SSH 客户端**，同时 App 仍能精准获知服务器文件系统的真实状态变化。

### 4.2 命令执行完成信号机制（Shell Integration）
为了在用户敲下命令并执行完毕的瞬间触发自动校验，交互式 Shell 初始化时会注入一段无侵入的轻量级 Shell 集成脚本（支持 `bash` / `zsh`，并对 `sh` 做优雅降级）：

- **OSC 标记协议（类似 VS Code / iTerm2 Shell Integration）**：
  - 在 `PROMPT_COMMAND`（bash）或 `precmd`（zsh）中输出自定义不可见转义序列：
    ```text
    \x1b]633;D;<exit_code>;<base64_cwd>\x07
    ```
  - 含义：上一条命令已结束，附带**退出码（`exit_code`）**与**当前真实工作目录（`cwd`）**。
- **终端拦截与过滤**：
  - `AnsiParser` 在字节流送入 `xterm` 渲染前，解析并剥离自定义 `OSC 633` 序列（不破坏终端显示），提取出结构化事件 `CommandFinishedEvent(exitCode, cwd, rawOutputSegment)`。
- **降级策略（针对极简 `ash`/`dash`/`sh`）**：
  - 若环境不支持 `PROMPT_COMMAND`，则在监听到用户输入回车键 `\r` 后，结合输出流静默防抖（Debounce 350ms）触发校验引擎检查。

---

## 5. 核心交互时序图

以下时序图展示从“用户执行一条命令”到“自动校验通过并渲染效果可视化卡片”的完整闭环：

```mermaid
sequenceDiagram
    autonumber
    actor User as 学习者
    participant UI as 教学工作台 (xterm + 辅助键盘)
    participant Guard as CommandSafetyAnalyzer
    participant PTY as SSH 交互通道 (PTY)
    participant Exec as SSH 探针通道 (Exec)
    participant Engine as 教程与校验引擎

    Note over Engine,Exec: 进入步骤前：采集“执行前”目录/状态基线快照 (Before Snapshot)
    Engine->>Exec: 执行探针采集目录树/权限基线
    Exec-->>Engine: 返回 Before Snapshot

    User->>UI: 输入命令 `mkdir notes` 并回车
    UI->>Guard: 预检当前行命令文本
    alt 命中高危命令规则
        Guard-->>UI: 阻断发送，弹出安全警告弹窗
    else 安全命令
        Guard->>PTY: 写入 `mkdir notes\r`
        PTY-->>UI: 实时回显终端输出
        PTY-->>Engine: 捕获 OSC 633 结束事件 (exitCode=0, cwd=...)
        Engine->>Engine: 1. 检查命令正则 / 输出内容规则
        Engine->>Exec: 2. 静默执行步骤探针 (如 `test -d ~/.termlab/labs/02/notes`)
        Exec-->>Engine: 返回探针结果 (OK)
        Engine->>Exec: 3. 采集“执行后”状态快照 (After Snapshot)
        Exec-->>Engine: 返回 After Snapshot
        Engine->>Engine: 计算 Before vs After Diff，生成效果模型
        Engine-->>UI: 状态流转 -> StepCompleted，弹出“目录变化”效果卡片
    end
```

---

## 6. 项目目录结构规范

```text
TermLab/
├── docs/                                # 项目开发文档（本目录）
├── assets/
│   ├── courses/                         # 内置课程 JSON 资产
│   │   ├── manifest.json                # 课程清单与顺序索引
│   │   ├── module_01_navigation/
│   │   │   ├── 01_pwd_ls_cd.json
│   │   │   └── 02_mkdir_touch.json
│   │   ├── module_02_files/
│   │   ├── module_03_text/
│   │   ├── module_04_permissions/
│   │   └── module_05_system/
│   └── fonts/                           # 等宽字体 (JetBrains Mono)
├── lib/
│   ├── main.dart
│   ├── app/                             # App 入口、主题、路由配置
│   │   ├── app.dart
│   │   ├── router.dart
│   │   └── theme/
│   ├── core/                            # 跨模块基础能力
│   │   ├── database/                    # Drift 数据库与表定义
│   │   ├── security/                    # SecureStorage 封装、高危命令检测
│   │   ├── ssh/                         # SSH 双通道客户端抽象与 dartssh2 实现
│   │   │   ├── ssh_transport.dart
│   │   │   ├── dartssh2_transport.dart
│   │   │   ├── shell_integration.dart   # OSC 633 注入与解析
│   │   │   └── host_key_verifier.dart
│   │   └── utils/                       # ANSI 转义码清洗、Path 工具
│   └── features/                        # 按业务特性划分
│       ├── servers/                     # 服务器管理（CRUD、密钥管理、连接预检）
│       │   ├── data/
│       │   ├── domain/
│       │   └── presentation/
│       ├── courses/                     # 课程目录、进度概览、命令速查
│       │   ├── data/
│       │   ├── domain/
│       │   └── presentation/
│       ├── workspace/                   # 核心教学工作台
│       │   ├── domain/
│       │   │   ├── models/              # Lesson, Step, Verifier, EffectModel
│       │   │   ├── tutorial_engine.dart # 教程状态机
│       │   │   ├── verifier_engine.dart # 多策略自动校验器
│       │   │   └── effect_diff_engine.dart
│       │   ├── application/             # Riverpod Notifiers
│       │   └── presentation/
│       │       ├── workspace_page.dart
│       │       ├── widgets/
│       │       │   ├── step_guide_panel.dart
│       │       │   ├── terminal_pane.dart
│       │       │   ├── linux_accessory_keyboard.dart
│       │       │   └── effect_visualizer_sheet.dart
│       └── settings/                    # 终端主题、字体、沙盒一键清理
└── test/
    ├── unit/                            # 校验引擎、ANSI 清洗、安全检测单测
    ├── widget/                          # 辅助键盘、分屏工作台 Widget 测试
    └── integration/                     # 基于 Docker OpenSSH 容器的端到端集成测试
```

---

## 7. 关键技术风险与应对策略

| 风险点 | 潜在问题 | 应对方案 |
| :--- | :--- | :--- |
| **不同 Linux 发行版工具差异** | Alpine (BusyBox) 与 Ubuntu (GNU coreutils) 的 `stat`/`ls`/`ps` 参数行为不同 | 探针命令统一编写为 POSIX 兼容写法，或在预检阶段探测发行版/工具集并在探针中做兼容分支 |
| **移动端切后台断连** | iOS 切后台约 30s 后系统挂起 Socket，导致 SSH 连接中断 | 监听 `AppLifecycleState`，恢复前台时立即发轻探针探测活性；若断连则自动触发无感重连并恢复 `cd` 至当前步骤目录 |
| **用户输入编辑键导致行缓冲失真** | 用户在终端使用 `Tab` 补全、`↑` 历史命令或退格键，仅靠本地拦截按键难以还原最终执行的真实命令 | 交互通道通过 `Bash` `DEBUG` trap 或 `fc -ln -1` 结合 OSC 序列回传**远端实际执行的完整命令行**，确保 `command_match` 校验 100% 准确 |
| **小屏终端折行体验差** | 长主机名提示符（如 `ubuntu@ip-172-31-20-105:~/...$`）占满手机一整行 | 启动教学 Shell 时自动设置简洁 `PS1`（如 `\[\e[32m\]termlab\[\e[0m\]:\W\$ `），最大化命令可视空间 |
