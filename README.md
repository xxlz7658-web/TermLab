# TermLab

**TermLab** 是一款基于 **Flutter** 的跨平台（iOS / Android / Linux）交互式 Linux 命令行教学应用。  
支持通过 **SSH 直连你自己的 Linux 服务器或虚拟机**，在真实终端环境中按分步教程练习基础命令，通过**双通道自动校验引擎**即时确认操作结果，并以可视化卡片展示每条命令带来的效果变化。

## 核心能力

- **纯直连 SSH（`dartssh2`）**：支持密码、单次密码与 OpenSSH/PEM 私钥认证，内置 SHA-256 TOFU 主机指纹验证。
- **双通道会话架构**：交互式 PTY 通道绑定 `xterm` 终端，后台 Silent Exec 通道静默完成环境初始化、状态探针校验与效果快照采集，绝不污染终端屏幕。
- **自动校验与效果可视化**：支持 `command_match`、`output_match`、`remote_probe`、`cwd_match` 及组合规则，支持目录树 Diff、权限矩阵、文件内容 Diff、输出高亮与路径定位 5 种效果展示。
- **移动端输入与安全护栏**：内置 `Tab` / 粘滞 `Ctrl` / `Esc` / 方向键 / 符号快捷栏；内置高危命令拦截器与 `~/.termlab/labs/` 练习沙盒隔离。

## 开发文档

完整架构与设计规范位于 [`docs/`](./docs/README.md)：
- [01. 产品需求与交互设计](./docs/01-product-design.md)
- [02. 系统架构与技术选型](./docs/02-system-architecture.md)
- [03. 教程引擎与自动校验规范](./docs/03-tutorial-engine-and-schema.md)
- [04. SSH 连接与安全规范](./docs/04-ssh-and-security.md)
- [05. 数据模型与本地持久化](./docs/05-data-model.md)
- [06. 开发路线图与测试策略](./docs/06-development-roadmap.md)

## 本地运行与测试

```bash
# 获取依赖
flutter pub get

# 静态代码检查
flutter analyze

# 运行全部单元测试、课程 Schema 校验与 Widget 测试
flutter test

# 启动应用
flutter run
```
