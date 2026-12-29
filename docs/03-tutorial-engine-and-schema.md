# 03. 教程引擎、内容规范与自动校验设计

## 1. 课程体系规划

TermLab 的课程设计遵循 **“单步微目标 + 即时反馈 + 效果可见”** 原则。每节课程包含 4~6 个步骤，预计 3~8 分钟完成。

| 模块 | 课程示例 | 核心命令 | 重点可视化效果 |
| :--- | :--- | :--- | :--- |
| **Module 1：目录与导航** | 1.1 初识终端与目录位置<br/>1.2 自由穿梭目录树 | `pwd`, `ls`, `ls -la`, `cd`, `cd ..`, `cd ~` | 当前目录定位高亮、隐藏文件展开对比 |
| **Module 2：文件与目录操作** | 2.1 创建目录与空文件<br/>2.2 复制、移动与安全删除 | `mkdir`, `mkdir -p`, `touch`, `cp`, `mv`, `rm` | 练习目录树实时 Diff（`+` 新增 / `-` 删除 / `~` 移动） |
| **Module 3：文本查看与处理** | 3.1 读取与分页浏览<br/>3.2 搜索、统计与重定向 | `cat`, `head`, `tail`, `grep`, `wc`, `echo`, `>`, `>>`, `\|` | 匹配关键词高亮卡片、文件写入前后 Diff |
| **Module 4：权限与用户** | 4.1 读懂文件权限位<br/>4.2 修改权限并执行脚本 | `ls -l`, `chmod`, `whoami`, `id`, `./script.sh` | `rwxr-xr-x` 九位权限可视化矩阵与八进制拆解 |
| **Module 5：系统与网络基础** | 5.1 磁盘与内存体检<br/>5.2 进程查看与端口排查 | `df -h`, `free -h`, `ps aux`, `top`, `curl`, `ss` / `netstat` | 磁盘/内存指标卡片、关键输出列注解 |

---

## 2. 教程执行状态机

每进入一节课程，`TutorialEngine` 管理如下确定性状态机：

```mermaid
stateDiagram-v2
    [*] --> Idle
    Idle --> PreparingLab : 启动课程 / 重置环境
    PreparingLab --> Error : SSH异常或初始化脚本失败
    PreparingLab --> AwaitingAction : 沙盒目录与初始素材就绪 & 采集Before快照

    AwaitingAction --> Verifying : 收到命令结束事件(OSC 633) 或 主动点击校验
    Verifying --> AwaitingAction : 未满足校验条件 (输出纠错提示)
    Verifying --> VisualizingEffect : 校验通过 & 采集After快照计算Diff

    VisualizingEffect --> StepCompleted : 用户关闭效果卡片或确认
    StepCompleted --> AwaitingAction : 进入下一步 (stepIndex + 1)
    StepCompleted --> LessonCompleted : 已是最后一步

    Error --> PreparingLab : 点击重试
    LessonCompleted --> [*]
```

---

## 3. 教程内容 JSON Schema 规范

所有内置课程及未来支持的自定义导入课程，均遵循统一的 JSON 结构（`schemaVersion: 1`）。

### 3.1 顶层结构（`Lesson`）

```jsonc
{
  "schemaVersion": 1,
  "id": "m01_l02_create_files",
  "moduleId": "module_01_navigation",
  "title": "创建目录与你的第一个文件",
  "subtitle": "掌握 mkdir 与 touch 命令，理解相对路径创建",
  "estimatedMinutes": 5,
  "difficulty": "beginner", // beginner | intermediate | advanced
  "commandsCovered": ["mkdir", "touch", "ls"],
  "labConfig": {
    "workspaceName": "m01_l02",          // 实际远端路径：~/.termlab/labs/m01_l02
    "setupCommands": [                   // 后台 Exec 通道执行，幂等初始化环境
      "rm -rf ~/.termlab/labs/m01_l02",
      "mkdir -p ~/.termlab/labs/m01_l02",
      "printf 'Welcome to TermLab!\\n' > ~/.termlab/labs/m01_l02/welcome.txt"
    ],
    "cleanupOnFinish": false             // 默认保留供用户自由探索，可手动清理
  },
  "steps": [ /* Step 对象数组 */ ]
}
```

### 3.2 步骤结构（`Step`）

| 字段 | 类型 | 必填 | 说明 |
| :--- | :--- | :--- | :--- |
| `id` | `string` | 是 | 步骤唯一标识（如 `step_1`） |
| `title` | `string` | 是 | 简短步骤标题 |
| `instruction` | `string` | 是 | 任务引导正文（支持轻量 Markdown，如行内代码） |
| `commandSyntax` | `object` | 否 | 结构化命令语法拆解（命令名、参数说明） |
| `expectedWorkingDir` | `string` | 否 | 期望所在相对工作目录（相对于本课 `workspace`），偏离时自动提示纠正 |
| `hints` | `string[]` | 是 | 渐进式提示数组，按顺序逐级解锁 |
| `exampleCommand` | `string` | 是 | 示范命令（用于最后一级“填入终端”辅助） |
| `verification` | `VerificationRule` | 是 | 自动校验规则定义（详见第 4 节） |
| `effectVisualizer` | `EffectConfig` | 否 | 效果可视化采集与展示配置（详见第 5 节） |
| `successMessage` | `string` | 是 | 校验通过后的简明反馈文案 |

---

## 4. 多策略自动校验引擎（Verification Engine）

为避免“死板匹配字符串”导致合理写法被判错（例如 `ls -la`、`ls -al`、`ls -a -l` 均应通过），校验引擎支持 **4 种原子校验策略** 与 **组合逻辑**。

### 4.1 校验上下文（`VerificationContext`）
每次触发校验时，引擎组装以下上下文对象：
- `executedCommand`: 远端 Shell 回传的真实执行命令行（已去除前后空格）。
- `cleanOutput`: 本次命令产生的终端输出（已通过 `AnsiParser` 剥离所有 ANSI 颜色与控制字符）。
- `exitCode`: 本次命令的退出码（`0` 表示成功）。
- `currentWorkingDir`: 执行完毕后的当前绝对工作目录。
- `labRootDir`: 当前课程沙盒目录的绝对路径（如 `/home/ubuntu/.termlab/labs/m01_l02`）。
- `probeRunner`: 通过 SSH 后台 Exec 通道执行探针命令的函数。

### 4.2 校验规则类型

#### 1. `command_match`（命令行匹配）
用于验证用户确实使用了目标命令或特定参数（避免跳过教学目标）。
```json
{
  "type": "command_match",
  "pattern": "^ls\\s+(-[a-zA-Z]*a[a-zA-Z]*l|-[a-zA-Z]*l[a-zA-Z]*a|(-a\\s+-l|-l\\s+-a))(\\s+.*)?$",
  "requireZeroExit": true,
  "failureHint": "请同时加上 -l（详细信息）和 -a（显示隐藏文件）选项，例如 ls -la。"
}
```

#### 2. `output_match`（终端输出匹配）
用于验证纯查询类命令（如 `pwd`、`whoami`、`cat`、`grep`、`free -h`）是否在终端成功输出了预期内容。
```json
{
  "type": "output_match",
  "contains": "Welcome to TermLab!",
  "regex": null,
  "caseSensitive": true,
  "requireZeroExit": true,
  "failureHint": "终端输出中未看到文件内容，试试使用 cat welcome.txt。"
}
```

#### 3. `remote_probe`（远端状态探针 —— 最可靠）
通过独立 SSH Exec 通道在沙盒目录中执行轻量 POSIX 命令，直接验证**服务器真实状态**（文件/目录存在性、权限、内容、软链接、工作目录等）。
```json
{
  "type": "remote_probe",
  "probeCommand": "test -d {{LAB_DIR}}/notes",
  "expectExitCode": 0,
  "expectStdoutRegex": null,
  "failureHint": "在练习目录中还没有找到名为 notes 的文件夹，检查一下拼写和当前所在目录哦。"
}
```
> 模板变量支持：`{{LAB_DIR}}`（本课沙盒绝对路径）、`{{CWD}}`（用户当前目录）。所有变量替换均会经过严格 Shell 单引号转义（`shellEscape`），杜绝命令注入。

#### 4. `cwd_match`（工作目录匹配）
专门用于 `cd` 类导航教学，判断用户是否成功切换到了目标路径。
```json
{
  "type": "cwd_match",
  "relativePath": "notes",
  "failureHint": "你当前不在 notes 目录中，试试执行 cd notes。"
}
```

#### 5. `composite`（组合规则：`all` / `any`）
支持嵌套组合多种原子策略，例如“既要使用了 `chmod` 命令，又要确保文件实际权限变成了 `755`”：
```json
{
  "type": "composite",
  "operator": "all",
  "rules": [
    {
      "type": "command_match",
      "pattern": "^chmod\\s+",
      "requireZeroExit": true
    },
    {
      "type": "remote_probe",
      "probeCommand": "test -x {{LAB_DIR}}/hello.sh",
      "expectExitCode": 0,
      "failureHint": "文件 hello.sh 还没有可执行权限，试试 chmod +x hello.sh 或 chmod 755 hello.sh。"
    }
  ]
}
```

### 4.3 智能纠错辅助（Contextual Feedback）
当步骤校验未通过且用户执行了相关尝试时，引擎按优先级返回针对性反馈：
1. 若 `exitCode == 127`（command not found）：提示“命令拼写可能有误，请检查命令名称大小写”。
2. 若当前目录偏离 `expectedWorkingDir`：提示“你似乎离开了练习目录”并提供一键返回按钮。
3. 返回首个失败原子规则的 `failureHint`。

---

## 5. 命令效果可视化规范（Effect Visualizer）

每条命令执行完成后，除了在终端看到文字输出，TermLab 还会根据步骤配置的 `effectVisualizer` 类型，通过后台探针采集前后快照，生成结构化可视化卡片：

| `effectType` | 适用命令 | 后台采集方式 | UI 展示效果 |
| :--- | :--- | :--- | :--- |
| `fs_tree_diff` | `mkdir`, `touch`, `cp`, `mv`, `rm` | 步骤前/后执行 `find {{LAB_DIR}} -maxdepth 3 -printf ...`（或 POSIX 兼容脚本）对比路径集合 | 树形目录卡片：绿色高亮新增项 `+`，红色删除线展示移除项 `-` |
| `permission_matrix` | `chmod`, `ls -l` | 探针读取目标文件 `ls -ld` 权限串（如 `-rwxr-xr-x`） | 3×3 权限开关矩阵（所有者/所属组/其他人 × 读/写/执行）+ 八进制值对照 |
| `file_content_diff` | `echo >`, `>>`, `sed`, `tee` | 对比目标文件执行前/后的文本行（限制最大 10KB） | 类 Git Diff 的绿/红行内增删视图 |
| `output_highlight` | `grep`, `head`, `tail`, `wc`, `cat` | 解析本次 `cleanOutput` 并按规则高亮关键字或行号 | 带行号和关键词高亮的结构化代码阅读卡片 |
| `path_breadcrumb` | `pwd`, `cd` | 对比切换前/后的 `cwd` | 面包屑路径动画，高亮当前所处层级 |

---

## 6. 完整课程 JSON 示例

以下为内置第一阶段示例课程 `assets/courses/module_01_navigation/02_mkdir_touch.json`：

```json
{
  "schemaVersion": 1,
  "id": "m01_l02_mkdir_touch",
  "moduleId": "module_01_navigation",
  "title": "创建目录与文件",
  "subtitle": "学习使用 mkdir、touch 和 ls 管理你的第一个工作区",
  "estimatedMinutes": 5,
  "difficulty": "beginner",
  "commandsCovered": ["ls", "mkdir", "touch", "cd"],
  "labConfig": {
    "workspaceName": "m01_l02",
    "setupCommands": [
      "rm -rf ~/.termlab/labs/m01_l02",
      "mkdir -p ~/.termlab/labs/m01_l02",
      "printf 'Hello Linux!\\n' > ~/.termlab/labs/m01_l02/readme.txt"
    ],
    "cleanupOnFinish": false
  },
  "steps": [
    {
      "id": "step_1",
      "title": "查看当前目录里的文件",
      "instruction": "先用 `ls` 命令看看当前练习目录里已经有什么文件。",
      "commandSyntax": {
        "command": "ls",
        "summary": "list 的缩写，用于列出目录内容",
        "parts": [
          { "token": "ls", "desc": "列出当前目录下的可见文件与子目录" }
        ]
      },
      "expectedWorkingDir": ".",
      "hints": [
        "直接输入两个小写字母 ls 然后按回车即可。"
      ],
      "exampleCommand": "ls",
      "verification": {
        "type": "composite",
        "operator": "all",
        "rules": [
          {
            "type": "command_match",
            "pattern": "^ls(\\s+.*)?$",
            "requireZeroExit": true
          },
          {
            "type": "output_match",
            "contains": "readme.txt",
            "requireZeroExit": true,
            "failureHint": "输出中没有看到 readme.txt，请确认你在练习目录中运行了 ls。"
          }
        ]
      },
      "effectVisualizer": {
        "type": "output_highlight",
        "highlightTerms": ["readme.txt"],
        "caption": "ls 帮你列出了当前目录里存在的 readme.txt 文件。"
      },
      "successMessage": "做得好！你已经看到了预置的 readme.txt 文件。"
    },
    {
      "id": "step_2",
      "title": "创建一个新目录",
      "instruction": "使用 `mkdir` 命令在当前目录下创建一个名为 `notes` 的文件夹。",
      "commandSyntax": {
        "command": "mkdir notes",
        "summary": "make directory 的缩写，用于新建目录",
        "parts": [
          { "token": "mkdir", "desc": "创建目录命令" },
          { "token": "notes", "desc": "要创建的新目录名称" }
        ]
      },
      "expectedWorkingDir": ".",
      "hints": [
        "命令名和目录名之间需要一个空格。",
        "完整命令格式为：mkdir notes"
      ],
      "exampleCommand": "mkdir notes",
      "verification": {
        "type": "remote_probe",
        "probeCommand": "test -d {{LAB_DIR}}/notes",
        "expectExitCode": 0,
        "failureHint": "还没检测到 notes 目录，请检查目录名拼写（区分大小写）。"
      },
      "effectVisualizer": {
        "type": "fs_tree_diff",
        "targetPath": ".",
        "caption": "目录树中新增了 notes/ 文件夹！"
      },
      "successMessage": "成功创建目录 notes！"
    },
    {
      "id": "step_3",
      "title": "进入新目录并创建空文件",
      "instruction": "先用 `cd notes` 进入刚才创建的文件夹。",
      "commandSyntax": {
        "command": "cd notes",
        "summary": "change directory 的缩写，用于切换当前工作目录",
        "parts": [
          { "token": "cd", "desc": "切换目录命令" },
          { "token": "notes", "desc": "目标子目录" }
        ]
      },
      "expectedWorkingDir": ".",
      "hints": [
        "输入 cd notes 后回车，观察提示符中的目录名变化。"
      ],
      "exampleCommand": "cd notes",
      "verification": {
        "type": "cwd_match",
        "relativePath": "notes",
        "failureHint": "当前工作目录还不是 notes，试试执行 cd notes。"
      },
      "effectVisualizer": {
        "type": "path_breadcrumb",
        "caption": "你已成功从练习根目录切换到 notes 子目录。"
      },
      "successMessage": "已进入 notes 目录！"
    },
    {
      "id": "step_4",
      "title": "使用 touch 创建空文件",
      "instruction": "在 `notes` 目录中，使用 `touch` 命令创建一个名为 `day1.md` 的空文件。",
      "commandSyntax": {
        "command": "touch day1.md",
        "summary": "创建空文件，或更新已有文件的修改时间",
        "parts": [
          { "token": "touch", "desc": "创建空文件命令" },
          { "token": "day1.md", "desc": "文件名" }
        ]
      },
      "expectedWorkingDir": "notes",
      "hints": [
        "确保你还在 notes 目录下，然后输入 touch day1.md。"
      ],
      "exampleCommand": "touch day1.md",
      "verification": {
        "type": "remote_probe",
        "probeCommand": "test -f {{LAB_DIR}}/notes/day1.md",
        "expectExitCode": 0,
        "failureHint": "在 notes 目录下还没有找到 day1.md 文件，请检查所在目录与文件名。"
      },
      "effectVisualizer": {
        "type": "fs_tree_diff",
        "targetPath": ".",
        "caption": "notes 目录下已经出现了一个崭新的空文件 day1.md！"
      },
      "successMessage": "恭喜完成本课！你已经掌握了目录查看、创建、切换与新建文件。"
    }
  ]
}
```
