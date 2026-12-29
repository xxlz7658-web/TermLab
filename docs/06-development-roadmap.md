# 06. 开发路线图、工程规范与测试策略

## 1. 迭代开发路线图

建议按三个阶段渐进交付，第一阶段优先打通「SSH 直连 -> 终端操作 -> 自动校验 -> 步骤推进」最小可用闭环（MVP）。

```mermaid
flowchart LR
    P1["Phase 1: MVP 闭环<br/>(第 1~3 周)"] --> P2["Phase 2: 效果可视化与完整课程<br/>(第 4~6 周)"]
    P2 --> P3["Phase 3: 体验打磨与扩展能力<br/>(第 7~8 周)"]
```

### Phase 1：MVP 最小可用闭环（核心基础）
- **目标**：能够直连一台 Linux 服务器，流畅敲命令，并完整跑通前 3 节基础课程的自动校验。
- **核心任务**：
  1. 初始化 Flutter 工程，配置 `riverpod`、`go_router`、`drift`、`flutter_secure_storage` 骨架。
  2. 实现 `SshTransport` 抽象与 `DartSsh2Transport`（支持密码 & 私钥登录、PTY Shell + 后台 Exec 双通道、TOFU Host Key 校验）。
  3. 集成 `xterm` 终端组件 + 移动端快捷辅助键盘栏（`Tab`、`Ctrl`、`Esc`、方向键、常用符号）。
  4. 实现 `ShellIntegration`（OSC 633 结束信号解析与 ANSI 转义码清洗）及降级机制。
  5. 实现 `TutorialEngine` 状态机与 `VerificationEngine`（支持 `command_match`、`output_match`、`remote_probe`、`cwd_match`、`composite`）。
  6. 实现 `CommandSafetyAnalyzer`（Critical 高危命令拦截）与 `~/.termlab/labs/` 隔离初始化。
  7. 编写并验证 Module 1（3 节核心入门课）JSON 资产与学习进度落库。
- **验收标准（DoD）**：
  - iOS / Android 真机（或模拟器）可稳定连接 Ubuntu/Debian 服务器并执行命令；
  - 3 节课程从头到尾自动校验准确率 100%，无脏命令污染终端屏幕；
  - 单元测试覆盖核心校验引擎、ANSI 清洗与高危命令拦截规则。

### Phase 2：命令效果可视化与完整课程体系
- **目标**：让“展示效果”成为产品核心亮点，并补齐 5 大基础模块（12~15 节课程）。
- **核心任务**：
  1. 实现 `EffectDiffEngine` 与 5 种可视化效果卡片：`fs_tree_diff`（目录树前后 Diff）、`permission_matrix`（权限矩阵）、`file_content_diff`、`output_highlight`、`path_breadcrumb`。
  2. 完善 SSH 密钥管理中心（支持 App 内生成 Ed25519 密钥对、导入 PEM/OpenSSH 私钥、Passphrase 解密）。
  3. 实现连接预检（OS / Shell / root 风险提醒）、断线自动重连恢复当前工作目录、一键重置单课环境与清理沙盒目录。
  4. 完善 5 大模块完整课程内容（目录导航、文件操作、文本处理、权限管理、系统与网络基础）。
  5. 增加渐进式提示（Hints）与纠错反馈逻辑。
- **验收标准（DoD）**：
  - 每节课程的关键操作均有直观的效果可视化卡片展示；
  - 覆盖 Ubuntu、CentOS/Rocky、Alpine 三类 Docker 容器的自动化集成测试全部通过。

### Phase 3：体验打磨与扩展能力
- **目标**：优化多端体验，支持复盘与自定义课程扩展。
- **核心任务**：
  1. 适配 iPad / 平板及横屏左右分屏布局。
  2. 增加命令速查卡片与个人命令收藏笔记（`command_bookmarks`）。
  3. 终端外观定制（配色主题、等宽字体大小调节、双指缩放）。
  4. 支持从本地文件或 URL 导入符合 `schemaVersion: 1` 规范的自定义教程包（JSON）。
  5. 学习数据统计（已完成课程数、掌握命令标签、练习总时长）。

---

## 2. 测试策略与自动化验证

### 2.1 测试分层矩阵

| 测试层级 | 覆盖目标 | 工具与运行方式 |
| :--- | :--- | :--- |
| **单元测试 (Unit Tests)** | `AnsiParser`、`ShellIntegration` OSC 解析、`VerificationEngine` 各类规则、`CommandSafetyAnalyzer` 高危词法检测、`EffectDiffEngine` 快照对比、`shellEscape` 防注入 | `flutter test test/unit/`（纯 Dart，毫秒级运行，不依赖真实 SSH） |
| **组件测试 (Widget Tests)** | 辅助键盘 `Ctrl` 粘滞键状态、上下分屏拖拽边界、权限矩阵渲染、目录树 Diff 高亮渲染、步骤状态切换 UI | `flutter test test/widget/` |
| **SSH 集成测试 (Integration Tests)** | 真实 SSH 双通道通信、密码/Ed25519 认证、Host Key 变更拒绝、课程 `setupCommands` 与全套内置课程 JSON 端到端跑通 | 本地启动 Docker OpenSSH 测试容器，运行 `flutter test test/integration/` |
| **课程 JSON 校验测试 (Schema Lint)** | 检查 `assets/courses/` 下所有 JSON 格式、正则语法合法性、模板变量拼写、步骤 ID 唯一性 | 纳入单元测试，每次 PR 自动拦截损坏的课程配置 |

### 2.2 本地 Docker SSH 集成测试环境参考
为保证开发与 CI 阶段均可稳定测试真实 SSH 行为，项目根目录后续可提供测试专用容器配置（例如 `docker/test-sshd/docker-compose.yml`）：

```yaml
services:
  ubuntu-sshd:
    image: linuxserver/openssh-server:latest
    environment:
      - PUID=1000
      - PGID=1000
      - USER_NAME=termlab
      - USER_PASSWORD=termlab_test_pass
      - PASSWORD_ACCESS=true
    ports:
      - "2222:2222"
```
集成测试脚本可自动连接 `127.0.0.1:2222`，按每节课程的 `exampleCommand` 自动模拟敲击命令并断言每一步的 `VerificationEngine` 均返回 `passed == true`，实现**课程内容与校验规则的端到端自动回归测试**。

---

## 3. 工程规范与协作约定

### 3.1 代码规范
- 启用严格静态分析（`flutter_lints` / `very_good_analysis`），零警告提交。
- 领域层（`lib/features/*/domain/` 与 `lib/core/` 核心算法）严格保持纯 Dart，不直接引入 `package:flutter/material.dart`。
- 所有异步 SSH 调用必须处理超时与 `SocketException` / `SSHAuthFailError` 等受检异常，并转换为用户可读的中文错误提示。

### 3.2 Git 提交规范（Conventional Commits）
- `feat(ssh): add ed25519 keypair generator`
- `feat(tutorial): implement fs_tree_diff effect visualizer`
- `fix(terminal): handle OSC 633 sequence split across TCP chunks`
- `docs: add TermLab architecture and tutorial schema documentation`
- `test(verifier): add unit tests for composite verification rules`

### 3.3 CI 检查清单（GitHub Actions）
建议在 `.github/workflows/ci.yml` 中配置以下自动检查流水线：
1. `dart format --output=none --set-exit-if-changed .`
2. `flutter analyze`
3. `flutter test test/unit test/widget`（含所有课程 JSON Schema 校验）
4. 启动 OpenSSH 测试容器并运行 `flutter test test/integration`
