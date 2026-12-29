# 05. 本地数据模型与持久化设计

TermLab 采用 **Local-First（本地优先）** 持久化策略：
- **结构化业务数据**：存储在 SQLite（通过 `drift` ORM 管理）。
- **高敏感机密凭证**：存储在系统加密密钥库（通过 `flutter_secure_storage` 管理），SQLite 中仅保留引用键（Key）。
- **只读课程内容**：以版本化 JSON 打包在 App `assets/courses/` 中，启动时按需懒加载并缓存于内存。

---

## 1. 实体关系图（ER Diagram）

```mermaid
erDiagram
    SSH_KEYS ||--o{ SERVER_PROFILES : "authenticates"
    SERVER_PROFILES ||--o{ LESSON_PROGRESS : "runs_on"
    SERVER_PROFILES ||--o| KNOWN_HOSTS : "verifies_by_host_port"
    LESSON_PROGRESS ||--o{ STEP_ATTEMPTS : "records"

    SERVER_PROFILES {
        string id PK "UUID v4"
        string name "备注名称"
        string host "IP 或域名"
        int port "默认 22"
        string username "SSH 登录用户名"
        string auth_type "password | private_key | password_prompt"
        string ssh_key_id FK "关联 ssh_keys.id (可空)"
        string password_secret_ref "SecureStorage Key (可空)"
        string detected_os "预检识别的发行版 (如 Ubuntu 24.04)"
        string detected_shell "预检识别的默认 Shell (如 /bin/bash)"
        datetime last_connected_at
        datetime created_at
        datetime updated_at
    }

    SSH_KEYS {
        string id PK "UUID v4"
        string name "密钥备注名"
        string key_type "ed25519 | rsa | ecdsa"
        string public_key "公钥文本 (可展示复制)"
        string fingerprint "SHA256 指纹"
        string private_key_secret_ref "SecureStorage Key"
        bool has_passphrase "是否设置口令"
        string passphrase_secret_ref "SecureStorage Key (可空)"
        datetime created_at
    }

    KNOWN_HOSTS {
        string host_port PK "格式 host:port"
        string key_type "如 ssh-ed25519"
        string fingerprint_sha256 "服务端公钥 SHA256 指纹"
        datetime trusted_at
    }

    LESSON_PROGRESS {
        string id PK "UUID v4"
        string lesson_id "对应课程 JSON 的 id"
        string last_server_id FK "最近练习使用的服务器 (可空)"
        string status "not_started | in_progress | completed"
        int current_step_index "当前停留步骤索引 (0-based)"
        int completed_steps_count "已完成步骤数"
        int total_steps_count "课程总步骤数"
        int total_time_seconds "累计学习时长(秒)"
        datetime started_at
        datetime completed_at
        datetime updated_at
    }

    STEP_ATTEMPTS {
        int id PK "自增 ID"
        string lesson_progress_id FK "关联 lesson_progress.id"
        string step_id "步骤 ID"
        string executed_command "用户执行的命令"
        bool passed "是否通过校验"
        int hints_used "本步已查看提示次数"
        datetime created_at
    }

    COMMAND_BOOKMARKS {
        string id PK "UUID v4"
        string command "收藏命令 (如 ls -la)"
        string description "用途说明 / 个人笔记"
        string source_lesson_id "来源课程 ID (可空)"
        datetime created_at
    }
```

---

## 2. 数据库表结构详细说明（Drift / SQLite）

### 2.1 `server_profiles`（服务器配置表）
| 列名 | 类型 | 约束 | 说明 |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | UUID v4 |
| `name` | `TEXT` | `NOT NULL` | 显示名称（如“我的阿里云 ECS”） |
| `host` | `TEXT` | `NOT NULL` | IPv4 / IPv6 / 域名 |
| `port` | `INTEGER` | `NOT NULL DEFAULT 22` | SSH 端口 |
| `username` | `TEXT` | `NOT NULL` | 登录用户名 |
| `auth_type` | `TEXT` | `NOT NULL` | 枚举：`password` / `private_key` / `password_prompt` |
| `ssh_key_id` | `TEXT` | `NULLABLE`, `FK -> ssh_keys(id) ON DELETE SET NULL` | 使用的私钥 ID |
| `password_secret_ref` | `TEXT` | `NULLABLE` | 指向 SecureStorage 的密码 Key（若不保存密码则为 `NULL`） |
| `detected_os` | `TEXT` | `NULLABLE` | 首次连接探测到的发行版信息 |
| `detected_shell` | `TEXT` | `NULLABLE` | 探测到的默认 Shell |
| `last_connected_at` | `INTEGER` | `NULLABLE` | Unix 毫秒时间戳 |
| `created_at` | `INTEGER` | `NOT NULL` | 创建时间 |
| `updated_at` | `INTEGER` | `NOT NULL` | 更新时间 |

### 2.2 `ssh_keys`（SSH 密钥元信息表）
| 列名 | 类型 | 约束 | 说明 |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | UUID v4 |
| `name` | `TEXT` | `NOT NULL` | 密钥名称（如“TermLab 本机 Ed25519”） |
| `key_type` | `TEXT` | `NOT NULL` | `ed25519` / `rsa` / `ecdsa` |
| `public_key` | `TEXT` | `NOT NULL` | OpenSSH 公钥字符串（非敏感，便于用户随时复制部署） |
| `fingerprint` | `TEXT` | `NOT NULL` | 公钥 SHA256 指纹 |
| `private_key_secret_ref` | `TEXT` | `NOT NULL` | 指向 SecureStorage 的私钥存储 Key |
| `has_passphrase` | `INTEGER` | `NOT NULL DEFAULT 0` | 布尔值（0/1） |
| `passphrase_secret_ref` | `TEXT` | `NULLABLE` | 若用户选择记住口令，则存 Key 引用 |
| `created_at` | `INTEGER` | `NOT NULL` | 创建时间 |

### 2.3 `known_hosts`（可信主机指纹表）
| 列名 | 类型 | 约束 | 说明 |
| :--- | :--- | :--- | :--- |
| `host_port` | `TEXT` | `PRIMARY KEY` | 规范化主键，如 `192.168.1.10:22` |
| `key_type` | `TEXT` | `NOT NULL` | 主机密钥算法类型 |
| `fingerprint_sha256` | `TEXT` | `NOT NULL` | SHA256 指纹字符串 |
| `trusted_at` | `INTEGER` | `NOT NULL` | 用户确认信任的时间戳 |

### 2.4 `lesson_progress`（课程学习进度表）
| 列名 | 类型 | 约束 | 说明 |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | UUID v4 |
| `lesson_id` | `TEXT` | `NOT NULL UNIQUE` | 对应课程资产 `Lesson.id`（每门课单条进度记录） |
| `last_server_id` | `TEXT` | `NULLABLE`, `FK -> server_profiles(id) ON DELETE SET NULL` | 上次实操服务器 |
| `status` | `TEXT` | `NOT NULL DEFAULT 'not_started'` | `not_started` / `in_progress` / `completed` |
| `current_step_index` | `INTEGER` | `NOT NULL DEFAULT 0` | 断点续学步骤指针 |
| `completed_steps_count` | `INTEGER` | `NOT NULL DEFAULT 0` | 已完成步骤数 |
| `total_steps_count` | `INTEGER` | `NOT NULL` | 课程总步骤数 |
| `total_time_seconds` | `INTEGER` | `NOT NULL DEFAULT 0` | 累计耗时 |
| `started_at` | `INTEGER` | `NULLABLE` | 首次开始时间 |
| `completed_at` | `INTEGER` | `NULLABLE` | 首次完成时间 |
| `updated_at` | `INTEGER` | `NOT NULL` | 最后更新时间 |

---

## 3. Secure Storage Key 命名规范

所有写入 `flutter_secure_storage` 的键严格采用统一前缀与命名空间，确保删除服务器或密钥时能彻底清理孤儿凭证：

| 用途 | Key 命名格式 | 生命周期 |
| :--- | :--- | :--- |
| 服务器 SSH 密码 | `termlab.v1.server.<serverId>.password` | 删除服务器或关闭“记住密码”时同步删除 |
| SSH 私钥 PEM/OpenSSH 原文 | `termlab.v1.sshkey.<keyId>.private` | 删除密钥时同步删除 |
| SSH 私钥 Passphrase | `termlab.v1.sshkey.<keyId>.passphrase` | 删除密钥或取消记住口令时同步删除 |

---

## 4. 应用偏好设置（SharedPreferences）

非敏感的轻量级用户偏好存放在 `shared_preferences` 中：
- `terminal.fontSize`（`double`，默认 `14.0`，范围 `10.0 ~ 24.0`）
- `terminal.themeId`（`String`，默认 `tokyo_night`，可选 `dracula` / `solarized_dark` / `light_minimal`）
- `terminal.cursorBlink`（`bool`，默认 `true`）
- `workspace.splitRatio`（`double`，默认 `0.42`，记忆用户拖拽的上下分屏比例）
- `safety.warnOnRootUser`（`bool`，默认 `true`）
- `safety.blockDangerousCommands`（`bool`，默认 `true`）

---

## 5. 数据迁移与清理策略

1. **Schema 版本升级**：利用 Drift 的 `schemaVersion` 与 `MigrationStrategy.onUpgrade` 管理增量表变更，并在单元测试中使用 Drift Schema Export 验证每次升级的向后兼容性。
2. **级联凭证清理**：当用户删除某条 `server_profiles` 或 `ssh_keys` 记录时，通过 Repository 事务同时删除 SQLite 记录与对应的 `flutter_secure_storage` 条目，避免残留无效凭证。
3. **课程内容升级兼容**：若后续版本调整了某课程的步骤总数或顺序，当读取到 `current_step_index >= lesson.steps.length` 时自动钳位回 `0` 或按 `step_id` 重映射，防止数组越界崩溃。
