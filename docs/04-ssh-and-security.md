# 04. SSH 连接、安全存储与防误操作规范

由于 TermLab 采用 **纯直连模式（App 直连用户自己的真实 Linux 服务器）**，SSH 连接稳定性、凭证加密保护与防误操作安全是系统的核心底线。

---

## 1. SSH 连接生命周期管理

### 1.1 连接状态流转

```mermaid
stateDiagram-v2
    [*] --> Disconnected
    Disconnected --> Connecting : 发起连接
    Connecting --> VerifyingHostKey : 服务端返回 Host Key
    VerifyingHostKey --> Authenticating : 指纹匹配或用户确认信任
    VerifyingHostKey --> Disconnected : 用户拒绝或检测到密钥变更风险
    Authenticating --> Connected : 认证成功
    Authenticating --> AuthFailed : 密码/密钥错误
    AuthFailed --> Disconnected
    Connected --> Reconnecting : 心跳超时 / App切回前台断连
    Reconnecting --> Connected : 自动重连成功并恢复工作目录
    Reconnecting --> Disconnected : 超过最大重试次数 (3次)
    Connected --> Disconnected : 用户主动断开
```

### 1.2 连接参数与保活策略
- **TCP 建连超时**：默认 `10s`，避免弱网下无限期卡死。
- **心跳保活（Keepalive）**：设置 `keepAliveInterval: Duration(seconds: 15)`，防止家庭路由器 NAT 或云服务器防火墙回收空闲连接。
- **PTY 窗口尺寸同步**：
  - 打开 Shell 时使用 `xterm-256color` 终端类型。
  - 监听 Flutter `TerminalView` 布局变化（如弹出/收起软键盘、拖拽分屏手柄、横竖屏旋转），通过 `session.resizeTerminal(cols, rows)` 实时同步给远端 PTY（带 `100ms` 节流防抖）。
- **前后台切换恢复**：
  - 监听 `WidgetsBindingObserver.didChangeAppLifecycleState`。
  - 当 App 从 `paused` 恢复为 `resumed` 时，立即通过 Exec 通道发送极轻量探针 `true`（超时 `3s`）。
  - 若探针失败，UI 状态栏显示黄色「重连中」，自动重建 `SSHClient` 与 PTY，并自动 `cd` 回当前步骤所在目录，保留原有终端历史上下文（附加 `--- 连接已恢复 ---` 分隔线）。

---

## 2. 认证方式与密钥安全

### 2.1 支持的认证方式
1. **密码认证（Password / Keyboard-Interactive）**：
   - 支持「记住密码」（存入系统安全存储）与「单次会话密码」（仅驻留内存，关闭会话即释放）。
2. **SSH 私钥认证（Public Key）**：
   - 支持 `Ed25519`（首选推荐）、`RSA (2048/4096)`、`ECDSA` 格式的 OpenSSH / PEM 私钥。
   - 支持带 Passphrase 加密的私钥（读取时验证并解密，可选记住 Passphrase）。
   - **内置密钥生成器**：支持在 App 内一键生成 Ed25519 密钥对，自动安全保存私钥，并展示 `ssh-ed25519 AAAA... termlab@device` 公钥及一键复制命令：
     ```bash
     mkdir -p ~/.ssh && chmod 700 ~/.ssh && echo "<PUBLIC_KEY>" >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys
     ```

### 2.2 Host Key 指纹验证（TOFU 策略）
遵循 SSH 标准 **Trust On First Use (TOFU)** 机制，防止中间人攻击（MITM）：
1. **首次连接某 `host:port`**：
   - 计算服务端公钥的 `SHA256` Base64 指纹与算法类型（如 `ssh-ed25519`）。
   - 弹窗要求用户核对并点击「信任并继续」，确认后存入本地 `known_hosts` 表。
2. **后续连接**：
   - 静默比对服务端 Host Key 与本地记录。
   - **若完全一致**：直接放行认证。
   - **若发生变更**：**强制阻断连接**，弹出红色高危告警（说明可能是服务器重装系统或遭遇中间人攻击），需用户显式点击「清除旧指纹并重新信任」方可继续。

### 2.3 敏感凭证存储与脱敏规范
- **加密存储分区**：所有密码、私钥明文、Passphrase 必须通过 `flutter_secure_storage` 写入系统级安全硬件/密钥链：
  - iOS：`Keychain`（`IOSOptions(accessibility: KeychainAccessibility.first_unlock_this_device)`，禁止同步至 iCloud）。
  - Android：`EncryptedSharedPreferences` + Android Keystore（`AndroidOptions(encryptedSharedPreferences: true)`）。
- **数据库零明文**：SQLite 数据库（`drift`）仅存储非敏感配置与 Secure Storage 的 `credentialKey` 索引，严禁存储任何密码或私钥内容。
- **日志脱敏红线**：禁止在任何 `debugPrint`、崩溃上报或本地日志中输出密码、私钥、`Authorization` 或完整 SSH 认证回调内容。

---

## 3. 真实服务器教学安全防护体系

由于学习者面向的是自己真实的服务器，TermLab 在端侧建立三层防误操作护栏：

### 3.1 第一层：用户权限预检（Pre-flight Check）
- 连接成功后自动执行 `id -u` 和 `uname -a`。
- 若检测到 `uid == 0`（`root` 账号），弹出风险提示框：
  > “检测到当前以 `root` 身份登录。建议为学习创建一个普通权限用户（如 `termlab`）以降低误操作风险。你仍可继续，TermLab 将开启高危命令拦截保护。”
- 校验 `~/.termlab` 目录创建权限及基本工具可用性（`sh`/`bash`/`test`/`find`）。

### 3.2 第二层：独立练习沙盒目录隔离
- 所有教程练习文件严格限定在 `~/.termlab/labs/<workspaceName>` 下。
- 课程启动时自动 `cd ~/.termlab/labs/<workspaceName>`。
- 教程不会引导用户修改 `/etc`、`/usr`、`/var`、`/boot` 或系统服务配置。
- 设置页提供「一键清理所有 TermLab 练习文件」功能，向服务器安全执行 `rm -rf ~/.termlab/labs`，不留垃圾文件。

### 3.3 第三层：高危命令实时拦截器（CommandSafetyAnalyzer）
在用户于终端按下回车（或通过快捷/粘贴输入包含换行符的文本）发送到远端 PTY 前，本地拦截器会对当前待执行命令进行词法与规则检测：

| 风险等级 | 命中模式示例 | 处置策略 |
| :--- | :--- | :--- |
| **Critical（绝对高危）** | `rm` 带 `-r`/`-f` 且目标包含 `/`、`/*`、`~`、`$HOME`、`.`、`..`<br/>`mkfs.*` / `fdisk` / `parted`<br/>`dd` 写入 `/dev/sd*` / `/dev/nvme*` / `/dev/vd*`<br/>Fork 炸弹 `:(){ :\|:& };:`<br/>`chmod -R 777 /`、`chown -R ... /` | **默认拦截阻断**，不发送至服务器；弹窗解释该命令的破坏性后果（同时起到安全教学作用）。教学模式下不允许绕过。 |
| **High（高风险）** | `shutdown` / `reboot` / `poweroff` / `init 0`<br/>`kill -9 -1` / `killall`<br/>`curl ... \| sh` / `wget ... \| bash`<br/>`sudo` 提权执行非本课白名单命令<br/>清空系统日志或覆盖 `/etc/*` | **暂停发送并弹出二次确认框**，说明风险并提示“本课程不需要使用此命令”。 |
| **Notice（越界提醒）** | 在沙盒外执行 `rm` / `mv` | 温和提示当前处于练习沙盒之外，确认是否继续。 |

> **说明**：客户端拦截器作为面向初学者的“安全气囊”，可有效防止绝大多数误敲、复制粘贴错命令等事故；对于希望进行深度系统运维练习的高级场景，后续可在设置中提供“专家自由终端模式”（仍保留 Critical 级二次确认）。

---

## 4. 远端环境兼容性与探针安全规范

1. **禁止命令注入**：所有由模板拼接生成的探针命令（如 `{{LAB_DIR}}`），必须对变量值执行严格 POSIX 单引号转义：
   ```dart
   String shellEscape(String value) => "'${value.replaceAll("'", "'\\''")}'";
   ```
2. **探针只读最小权限原则**：除 `setupCommands` 与用户手动点击「重置环境」外，所有校验探针与效果采集脚本**严禁修改服务器任何文件**（仅使用 `test`, `ls`, `stat`, `find`, `cat`, `head`, `wc`, `pwd` 等只读命令）。
3. **探针执行超时与资源限制**：
   - 单次后台 Exec 探针严格设置超时（默认 `5s`），防止因大目录遍历卡死。
   - 目录树快照采集强制限制深度（`-maxdepth 3`）与条目数上限（`head -n 200`），避免误入大目录导致内存暴涨。
