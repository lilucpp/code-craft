---
name: code-review
description: >-
  Conducts structured code reviews, diagnoses 22 Martin Fowler code smells, and identifies design flaws.
  Use when the user asks to review code, evaluate code quality, diagnose code smells, assess architectural debt,
  or find refactoring opportunities.
  基于《重构》22种坏味道与现代软件工程标准的代码审查与质量诊断技能。
  当用户要求对代码进行审查、评估质量、排查代码坏味道、诊断架构设计缺陷或寻找重构切入点时触发。
---

# 代码审查与坏味道诊断指南

本技能为代码审查提供工业级标准诊断流程，以马丁·福勒《重构》第 3 章的 22 种代码坏味道为核心依据。

---

## 1. 审查工作流

```mermaid
flowchart TD
    A["接收代码/审查请求"] --> P0["阶段零：档位判定与机械前置门禁<br/>(strict 全套+格式化 / legacy 免风格只查缺陷)"]
    P0 --> B{"审查档位分流"}
    B -->|新项目 strict| C["完整审查：坏味道 + 架构分层 + 风格/i18n + 并发/内存/边界/跨平台"]
    B -->|老项目 legacy| D["聚焦审查：逻辑正确性 + 内存生命周期 + 多线程 + 边界/跨平台 + KISS"]
    C --> E["阶段四：全局系统级审查 & 客观报告输出"]
    D --> E
```

### 阶段零：档位自动判定与机械前置门禁（必先于人工阅读执行）
审查任何代码前，**必须先自动执行机器静态检查拿到客观信号**：
1. **脚本路径解析**：优先查找目标仓库 `./.agents/skills/.../scripts/`；若无 `.agents/` 目录，直接回退调用全局 `~/.gemini/config/skills/` 下对应脚本：
   - 质量门禁：`~/.gemini/config/skills/cpp-code-quality/scripts/run_check.sh`
   - 架构 DAG：`~/.gemini/config/skills/code-design/scripts/check_include_dag.py`
2. **新项目 (`strict`) vs 老项目 (`legacy`) 自动判定**：
   - **显式优先**：用户口头指定（如“老项目 review”/“按新项目”）或仓库根目录 `.codereview.json` 指定 `"profile": "legacy" | "strict"`；
   - **自动推断**：若无显式指定，项目同时存在 `.clang-format` 与 `.clang-tidy` 时默认走 **`strict`（新项目全套门禁）**；缺失其一时默认走 **`legacy`（老项目增量缺陷档）**。
3. **执行对应命令**：
   - **新项目 (`strict`)**：
     ```bash
     ~/.gemini/config/skills/cpp-code-quality/scripts/run_check.sh --mode=diff --profile=strict
     python3 ~/.gemini/config/skills/code-design/scripts/check_include_dag.py --root .
     ```
     （GUI 项目按需追加 `--check-ui-i18n`；若仓库存在 `scripts/lint_repo.py`，`run_check.sh` 会自动串联执行）
   - **老项目 (`legacy`)**：
     ```bash
     ~/.gemini/config/skills/cpp-code-quality/scripts/run_check.sh --mode=diff --profile=legacy
     ```
     （自动跳过 `clang-format` 与风格/命名规则，保留 `bugprone-*`/`clang-analyzer-*`/`concurrency-*`/`cert-*`/`performance-*`、`cppcheck`、红线 API 与项目扩展安全/隐私/跨平台检查）
   - 若项目存在 `build/`（或对应构建目录），同步核对编译告警与相关单测状态。

### 阶段一：坏味道与聚焦维度排查
- **新项目 (`strict`)**：对照完整清单筛查设计腐化迹象：
  - 详细坏味道定义、表现与治疗手法查阅：[22种代码坏味道手册](./references/code_smells.md)
  - 快速核查清单：[审查快速核对表](./references/review_checklist.md)
- **老项目 (`legacy`)**：**跳过风格排版、命名长度、注释写法、历史代码重构等非缺陷项**，仅聚焦以下 5 个硬核维度及 [核对表第 4/6/7 节](./references/review_checklist.md)：
  1. **逻辑正确性**（分支遗漏、状态机、错误码透传、`std::sort` 严格弱序）
  2. **内存与生命周期**（所有权、UAF、悬空指针/引用/迭代器、资源泄漏）
  3. **多线程与并发**（数据竞争、锁序、条件变量谓词、线程销毁前 `join`）
  4. **边界与跨平台**（空/零、`size - 1` 下溢、整数溢出、Win/Linux 差异与静态依赖）
  5. **KISS 与去敏**（改动最小精确、无双轨死代码、无本地敏感路径或真实隐私样本）

### 阶段二：设计与架构合规性核对
1. **单一职责 (SRP)**：类或模块是否被多种不同原因修改？
2. **依赖合理性**：是否存在循环依赖、过度耦合的消息链或特征依恋？
3. **可测性**：代码是否容易编写自动化单元测试？是否存在难以模拟的全局状态或隐式副作用？
4. **边界条件与故障路径**：是否逐一核查了空值/零长度（防 `size - 1` 无符号下溢）、极值与溢出、Off-by-One 区间、部分读写及异常早退回滚？（细节见 [审查快速核对表](./references/review_checklist.md)，C/C++ 安全边界可联动 `secure-cpp`）
5. **并发数据竞争与生命周期**：跨线程共享可变状态是否全部受同一同步原语或原子操作保护？是否存在锁外指针/引用逃逸、Check-Then-Act 竞态、条件变量无谓词等待或线程先/后于宿主销毁导致的 UAF？（深层并发模型可联动 `cpp-concurrency`）
6. **系统架构一致性与分层边界**：是否对照项目架构/详设文档或构建拓扑（如 `CMakeLists.txt`、`package.json`）核查了模块归属与依赖方向？是否存在跨层穿透（UI 直连 DB、Domain 反向依赖 Infra）、跨模块 `#include` 私有实现（`internal/`/`detail/`）、或缺失防腐层导致核心逻辑与具体三方库强耦合？（架构准则可联动 `code-design`）

### 阶段三：分级输出报告
审查报告必须结构化，包含以下要素：
1. **问题概述**：发现的关键质量缺陷及风险。
2. **坏味道清单**：
   - **[Blocker/Major]**：严重影响可维护性、并发安全、高耦合（如霰弹式修改、重复复杂逻辑、大上帝类）。
   - **[Minor/Style]**：局部优化项（如参数过多、魔法数、缺少卫语句）。
3. **精准改进方案**：针对每个坏味道，给出《重构》中对应的标准手法（如 `Extract Method (6.1)`、`Replace Conditional with Polymorphism (9.6)`）及示例。

### 阶段四：全局系统级审查与全量回归 (Global Impact & Full Regression Gate)
代码审查严禁局限于单个文件或局部的 `git diff`，必须从全系统全局推演以下四项卡点：
1. **锁拓扑与状态一致性 (Lock Topology & Reentrancy)**：
   - 当去除递归锁或修改锁粒度时，必须审查整条调用链路：公有加锁函数是否调用了其它加锁公有函数（自死锁）？
   - 跨模块调用是否存在潜在的逆向加锁（AB-BA 死锁）？全局锁顺序（Lock Ordering Hierarchy）是否单向严格保序？
2. **成熟三方库全局推广与旧轮子淘汰准则 (Library Standardization)**：
   - 当项目中引入或选型了业界成熟优秀库（如现代进程管道 `reproc++`、编码安全 `utfcpp`、高性能压缩 `zstd` 等），**严禁“局部引入、全局残留”**！
   - 必须全局排查仓库中同类功能的手写轮子与历史反模式（如多线程裸 `fork`、`popen`、`system`、手写 UTF-8 校验），建立统一替换清单，杜绝两套实现并存。
3. **环境与路径确定性 (Deterministic Resolution)**：
   - 寻找同构辅助程序或运行时依赖时，**严禁使用相对当前工作目录（CWD，如 `./build/`, `../build/`）的脆弱猜测设计**，防止路径劫持与环境脱节；
   - 运行时统一收敛为查找当前主进程可执行文件同级目录（`/proc/self/exe` / `GetModuleFileName`），或由参数显式指定。
4. **全量回归铁律 (Full Regression Gate)**：
   - 任何改动审查通过后，**必须执行全量自动化单元测试与集成测试矩阵**，验证通过率 100% 后方可交付；
   - **例外原则**：除非用户明确下达了“跳过全量测试 / 仅跑某个测试”的指令，否则严禁只跑局部单一测试就草率收工。
5. **国际化与硬编码字符串检查 (Hardcoded String & i18n Check)**`[Strict Only]`：
   - 严禁在表现层（GUI 窗口、对话框、按钮、状态栏、提示框等任何用户可见区域）中裸写硬编码中/英文字符串（如 `QMessageBox::critical(..., "标题", "文案")`）；
   - 所有面向用户的文案必须强制收敛至国际化字典/翻译表（如 `soeasy::gui::Tr(...)` / `i18n.cpp`），并同步补齐中英文双语字典与参数化占位符（`%1`, `%2`）；
   - 底层引擎、文件系统、数据库的原始英文错误日志若需在界面呈现，必须提供用户友好的双语本地化包装，杜绝直接向 UI 透传未受控的裸报错。
6. **证据优先审查与交付包 (Evidence-Based Review)**：
   - 面对高吞吐 AI 产出的大段变更，人工与审查者应优先核验**客观运行证据产物（Evidence Bundle）**而非盲目通读数百行语法：
     - **静态门禁证据**：`run_check.sh --mode=diff --profile=<strict|legacy>`（与新项目 `check_include_dag.py`）的实际运行摘要（退出码、零违规计数）；
     - **运行时与消毒剂证据**：`ctest` 全量测试在 **ASan + UBSan**（并发模块外加 **TSan**）下的实际通过用例数与耗时，及新增分支/属性测试验证结果；
     - **物理/端到端证据**：涉及数据结构优化时提供 `sizeof`/对齐或压测数据；涉及 CLI/服务端/GUI 时提供真实冒烟运行日志、状态码或界面截图。

---

## 2. 审查报告模板样例

```markdown
### 🔍 代码审查报告 [档位: strict | legacy]

#### 一、 总体评价 & 阶段零机械门禁证据 (Phase 0 & Evidence Bundle)
- **静态门禁**：`run_check.sh --mode=diff --profile=strict` -> `exit 0` (`format=0, tidy=0, cppcheck=0, ast_grep=0, gitleaks=0, query=0`)；`check_include_dag.py` -> `0 环路/越权`（若为 `legacy` 档，注明 `format=SKIPPED (legacy)`）
- **动态测试**：`ctest` (ASan+UBSan) 42/42 通过；并发模块 TSan (`--gtest_repeat=50`) 通过
- **总体结论**：核心逻辑通过硬门禁，但存在局部圈复杂度过高、职责未分离的坏味道，建议按以下方案分步重构。

#### 二、 发现的坏味道与缺陷
1. **【Major】3.5 Divergent Change（发散式变化）**
   - **位置**：`OrderProcessor.java` 第 45-120 行
   - **问题**：`OrderProcessor` 既负责订单状态流转，又直接处理微信/支付宝支付网关细节，违反单一职责。
   - **推荐手法**：采用 `Extract Class (7.3)` 提炼出独立的 `PaymentGateway` 组件。

2. **【Major】3.10 Switch Statements（条件分支惊悚现身）**
   - **位置**：`calculateDiscount()` 函数
   - **问题**：使用嵌套 switch 判断 VIP 级别，未来新增级别需全量修改。
   - **推荐手法**：采用 `Replace Conditional with Polymorphism (9.6)` 以策略或多态类代替。

3. **【Minor】3.4 Long Parameter List（过长参数列）**
   - **位置**：`createReport(dateStart, dateEnd, filterType, isVip, outputFormat)`
   - **推荐手法**：采用 `Introduce Parameter Object (10.9)` 引入 `ReportQueryCriteria` 对象。
```
