# 🏛️ Code-Craft: AI Agent 软件工程与高阶架构技能库
*(Software Engineering & Architecture Skills for Autonomous AI Agents)*

> **一句话价值主张**：将计算机科学经典名著与一线工程实践提炼为**“可执行门禁优先、高信噪比按需披露”**的工程防御体系——**1 份轻量常驻底线（`< 1.5 KB`） + 18 门核心工程技能 + 3 门上游工具技能 + 自动化静态/动态验证链**。

[English Documentation](./README_EN.md) | 简体中文

---

## 1. 为什么需要这个项目？(Why & Problem Model)

现代大语言模型（LLM）具备极强的语法生成能力，但在真实工业级软件工程中常暴露三类问题：

1. **“玩具代码”与隐蔽边界缺陷**：容易写出跨层耦合、错误码忽略、整数回绕、并发竞态与未保护生命周期的代码；
2. **上下文膨胀与规则失灵**：将数百 KB 教科书总结塞进常驻提示词会稀释注意力；真正能稳定防呆的规则必须尽可能下沉到编译器、Linter、AST 扫描与测试断言中；
3. **验证闭环缺失**：缺少统一触发的静态检查、拓扑校验与 Sanitizer 压测门禁，往往“口头声称已修复”却未经实际编译与运行验证。

### 本项目的解法（Slop-to-Rule 棘轮原则）
遵循 **Google Antigravity / Agent Skill 规范**：凡可由工具机械判定的规则，下沉至 `.clang-tidy`、`ast-grep`、`gitleaks`、`lefthook`、`check_include_dag.py`、`lint_repo.py` 与 `verify_gate.sh`；`SKILL.md` 与 `coding-standards.md` 仅保留不可机械化的判断力、契约流程与最小实证样例，通过**渐进式披露**按需触发。

---

## 2. 核心架构拓扑 (Architecture Topology)

本项目采用**“一横十八纵 + 确定性门禁网”**的分层防护体系：

```mermaid
flowchart LR
    subgraph 全局约束底线 ["常驻规则 (Always-On <= 1.5 KB)"]
        R["coding-standards.md<br/>KISS / DAG / Fail-Fast / Why 注释<br/>三条硬门禁 / 实证 Demo / 确认提交"]
    end

    subgraph 专项技能矩阵 ["18 门核心专项技能 (按需触发)"]
        S1["code-design：Buy-vs-Build + CMake 边界 + check_include_dag.py"]
        S2["code-review：Phase 0 strict/legacy 预检 + 锁拓扑/边界盲区审计"]
        S3["refactoring：特征测试网 + Two Hats + Clean-Break 协议迁移"]
        S4["unix-philosophy：机制策略分离 + 管道/stdio 洁癖 + CLI 规范"]
        S5["tech-communication：酷壳分享模型 + MRE 提问 + 5-Whys RCA"]
        S6["cpp-code-quality：run_check/init_config + tidy/ast-grep/gitleaks/lefthook"]
        S7["systems-data-design：8-4-2-1 排布 + alignas(64) + StrongType/Typestate + OSDI14 原子落盘"]
        S8["sql-craft：B-Tree 列序 + Keyset 分页 + 闭包表 + SQL 反模式禁用"]
        S9["skill-craft：双语双锚点 + Slop-to-Rule 棘轮 + 上下文预算"]
        S10["effective-cpp：Meyers 三部曲 + More C++ Idioms (NVI/CRTP/Type Erasure/Attorney/Pimpl)"]
        S11["cpp-concurrency：jthread/RAII + 层级锁 + Acquire-Release + Hazard Pointer/无锁队列"]
        S12["muduo-cpp17：One Loop Per Thread + CoW 陷阱 + WeakCallback + SocketsOps + fork/signalfd"]
        S13["secure-cpp：Seacord/CERT/OpenSSF + 盲区 API + TOCTOU/目录穿越 + CFI 编译加固"]
        S14["cpp-testing：离线优先 CMake 模板 + GTest/GMock/RapidCheck + ASan/TSan + Diff 覆盖率"]
        S15["software-requirements：SIBV + BR/UR/FR + Planguage + lint_requirements/calc_priority + RTM"]
        S16["cpp-verification-playbook：T0/T1/T2 分级 + 4-Gate + verify_gate.sh + 独立盲审 Verifier"]
        S17["benchmark-checklist：性能微基准 7 项核验（瓶颈剖析/Release 调优/物理上限/交替复现/防 DCE）"]
        S18["correct：纠错固化棘轮（git 历史挖坑/单一真相源/强类型/带指引 Lint/规则映射表）"]
    end

    R --> S1
    R --> S2
    R --> S3
    R --> S4
    R --> S5
    R --> S6
    R --> S7
    R --> S8
    R --> S9
    R --> S10
    R --> S11
    R --> S12
    R --> S13
    R --> S14
    R --> S15
    R --> S16
    R --> S17
    R --> S18
```

---

## 2.1 现代软件开发全生命周期 (SDLC) 映射指南

下表将 18 门核心技能映射到软件研发六大标准阶段，明确每个阶段唤醒的技能与门禁产出：

```mermaid
flowchart TD
    subgraph S1 ["阶段一：需求工程与业务分析 (Requirements)"]
        direction LR
        REQ["software-requirements<br>• SIBV 痛点挖掘 / 愿景范围<br>• BR/UR/FR 与 Rules Catalog<br>• Planguage 量化 / 歧义扫描 / 优先级"]
    end

    subgraph S2 ["阶段二：架构设计与中微观建模 (Architecture & Design)"]
        direction LR
        DIR["code-design<br>• Buy-vs-Build / CMake 边界<br>• check_include_dag.py"]
        UNIX["unix-philosophy<br>• KISS / 管道组合 / 机制与策略分离"]
        DATA["systems-data-design<br>• 内存排布 / Typestate / WAL 落盘"]
        SQL["sql-craft<br>• B-Tree 索引 / Keyset / 闭包表"]
        DIR ~~~ UNIX ~~~ DATA ~~~ SQL
    end

    subgraph S3 ["阶段三：高质量规范实现 (Implementation)"]
        direction LR
        EFF_CPP["effective-cpp<br>• RAII / Pimpl / Move<br>• NVI / CRTP / Type Erasure / Attorney"]
        MUDUO["muduo-cpp17<br>• One Loop Per Thread<br>• CoW / WeakCallback / fork-signalfd"]
        CONCURRENCY["cpp-concurrency<br>• jthread / Acquire-Release / 无锁结构"]
        SECURE["secure-cpp<br>• 盲区 API / TOCTOU / 整型安全 / CFI"]
        EFF_CPP ~~~ MUDUO ~~~ CONCURRENCY ~~~ SECURE
    end

    subgraph S4 ["阶段四：测试工程与质量门禁 (Testing & Quality Gates)"]
        direction LR
        TEST["cpp-testing<br>• 离线优先 CMake / GMock<br>• ASan / UBSan / TSan / Diff 覆盖率"]
        QUALITY["cpp-code-quality<br>• run_check.sh (strict/legacy)<br>• tidy / ast-grep / gitleaks"]
        PLAYBOOK["cpp-verification-playbook<br>• T0/T1/T2 分流 / 4-Gate<br>• verify_gate.sh / 盲审 Verifier"]
        BENCH["benchmark-checklist<br>• 瓶颈剖析 / 防 DCE / 交替压测<br>• 物理上限与 E2E 占比核验"]
        TEST ~~~ QUALITY ~~~ PLAYBOOK ~~~ BENCH
    end

    subgraph S5 ["阶段五：审查诊断与安全重构 (Review & Refactoring)"]
        direction LR
        REVIEW["code-review<br>• Phase 0 机检 + 锁拓扑/边界盲区"]
        REFACTOR["refactoring<br>• 特征测试网 / Baby Steps / Clean-Break"]
        REVIEW ~~~ REFACTOR
    end

    subgraph S6 ["阶段六：工程沟通、复盘与纠错固化 (Communication & Hardening)"]
        direction LR
        COMM["tech-communication<br>• 架构 RFC / 项目 README<br>• 最小可复现 (MRE) / RCA 复盘"]
        CORRECT["correct<br>• git 历史高频误用归类<br>• 单一真相源 / 类型 / 带指引 Lint 固化"]
        COMM ~~~ CORRECT
    end

    S1 --> S2
    S2 --> S3
    S3 --> S4
    S4 --> S5
    S5 --> S6
```

| 研发阶段 (SDLC Phase) | 推荐调用的核心 Skills | 解决的核心工程问题 | 核心产出物与交付基线 |
| :--- | :--- | :--- | :--- |
| **阶段一：需求工程与业务分析** | **`software-requirements`** | • SIBV 痛点挖掘与 In/Out-of-Scope 防蔓延<br>• Rules Catalog 独立规则表、`系统应(shall)` 规范化与 Planguage 量化<br>• `lint_requirements.py` 歧义扫描、`calc_priority.py` 科学排期与 RTM 追溯 | • 愿景与范围文档<br>• SRS 规格说明书<br>• 优先级排序与 RTM 矩阵 |
| **阶段二：架构与数据建模** | **`code-design`**<br>**`unix-philosophy`**<br>**`systems-data-design`**<br>**`sql-craft`** | • 三方库 Buy-vs-Build 对比与 CMake `PUBLIC`/`PRIVATE` 物理隔离（`check_include_dag.py`）<br>• 机制策略分离、`stdout/stderr` 分流与管道协议<br>• 8-4-2-1 排布、`alignas(64)`、`StrongType`/`Typestate` 与 OSDI 14 原子落盘<br>• B-Tree 等值在前索引、Keyset 分页与闭包表建模 | • 无环模块 DAG 拓扑<br>• 领域接口与强类型原语<br>• 物理 DDL 与复合索引 |
| **阶段三：高质量规范实现** | **`effective-cpp`**<br>**`muduo-cpp17`**<br>**`cpp-concurrency`**<br>**`secure-cpp`** | • RAII/Pimpl/Move 语义与 NVI/CRTP/Type Erasure/Attorney-Client/Copy-and-Swap 统一落地<br>• Reactor 线程封闭、`shared_ptr` CoW 陷阱、WeakCallback、`SocketsOps` Mock 与 Linux `fork/signalfd` 红线<br>• 高并发 `jthread`/内存序/无锁结构与 TSAN 验证<br>• 不可信输入整型/边界安全、`openat` 防 TOCTOU 与 OpenSSF 编译加固 | • 符合现代 C++17/20 契约的源码<br>• 低锁竞争并发/网络模块<br>• 抗注入/溢出的安全边界 |
| **阶段四：测试与交付门禁** | **`cpp-testing`**<br>**`cpp-code-quality`**<br>**`cpp-verification-playbook`**<br>**`benchmark-checklist`** | • 离线优先 CMake 模板、GMock 隔离、RapidCheck/故障注入与 ASan/TSan/Diff 覆盖率（$\ge 80\%$ / $\ge 85\%$）<br>• `run_check.sh` 统一调度 `clang-format`/`clang-tidy`/`cppcheck`/`ast-grep`/`gitleaks`/`lint_repo.py`<br>• T0/T1/T2 复杂度分流、`verify_gate.sh` 总控与独立盲审 Verifier 收敛 Evidence Bundle<br>• 微基准 7 项审查（`perf`/`callgrind`/`strace`、对等调优、防 DCE 消除、A/B 交替复现与 E2E 占比） | • ASan/UBSan/TSan 零缺陷报告<br>• 静态门禁全绿结果<br>• 结构化 Evidence Bundle 与实证基准报告 |
| **阶段五：审查诊断与重构** | **`code-review`**<br>**`refactoring`** | • Phase 0（`strict`/`legacy` 分级）前置机检 + 同锁重入/AB-BA/短读写/平行轮子等盲区审计<br>• 特征测试网守护 + Two Hats + 协议下线 Clean-Break 四步静态审计 | • 分级缺陷报告 `[Blocker/Major/Minor]`<br>• 行为保持增量重构 Diff |
| **阶段六：技术沟通与纠错固化** | **`tech-communication`**<br>**`correct`** | • 酷壳四段式 RFC/技术分享、工业级 README、Stack Overflow MRE 提炼与无指责 5-Whys RCA<br>• 从 git 历史/revert 归类重复踩坑，分级固化为单一真相源/强类型/写明替代方案的 Lint 与历史错例反证 | • RFC 提案与 README<br>• 事故 RCA 复盘文档<br>• 零复发编译/Lint 门禁与规则映射表 |

---

## 3. 技能与规则全景一览 (Skills & Rules Matrix)

### 1. 全局常驻底线规则 (`.agents/rules/`)
* **[`coding-standards.md`](./.agents/rules/coding-standards.md)**（严格控制在 `1.3 KB` 以内，低于 `lint_repo.py --check-budget` 的 `1,500 B` 上限）：
  * **架构与代码洁癖**：KISS 与无环依赖（DAG）、卫语句与 Fail-Fast（禁吞异常）、最小可编译变更、注释仅解释 Why；
  * **领域卸载原则**：函数复杂度、边界检查、物理内存排布与 SQL 细则已由 `.clang-tidy`、`ast-grep` 与对应专项 Skill 按需承担，不常驻污染上下文；
  * **实证与三条硬门禁**：C++17 交付必跑 `run_check.sh --mode=diff`、`check_include_dag.py` 与 `ASan + UBSan (+ TSan)`；遇歧义先写最小 Demo 验证；**严禁私自 `git commit`**。

### 2. 十八门核心专项技能 (`.agents/skills/`)

| 技能目录 (Skill) | 专注层级 | 理论与工具基石 | 核心能力与保留资产 |
| :--- | :---: | :--- | :--- |
| **[`code-design`](./.agents/skills/code-design/)** | **中观**<br/>模块与边界 | Uncle Bob 组件原则 / SOLID / DbC / `pstack/architect` | - Buy-vs-Build 三方库对比、**动手前两套类型/所有权草图比选**（单拥有者/单路径/最小调用面）<br>- CMake `PUBLIC`/`PRIVATE` 物理边界隔离、DbC/ISP 极简接口；[`check_include_dag.py`](./.agents/skills/code-design/scripts/check_include_dag.py) 检测 `#include` 环路与越权依赖 |
| **[`code-review`](./.agents/skills/code-review/)** | **微观**<br/>代码审查 | Phase 0 静态预检 + 并发/边界审计 | - 自动按 `strict` / `legacy` 档位先跑 `run_check.sh` 与 `check_include_dag.py`<br>- 聚焦静态工具盲区：同锁重入、AB-BA、持锁回调、UAF、`size - 1` 下溢、`EINTR`/短读写与平行轮子 |
| **[`refactoring`](./.agents/skills/refactoring/)** | **微观**<br/>安全重构 | Martin Fowler《重构》+ Clean-Break | - 先建特征测试网再重构、Two Hats 隔离重构与改功能、Baby Steps 小步验证<br>- 通信/协议下线 **Clean-Break** 准则：彻底清理旧 Schema/参数/僵尸文件，零双轨死代码 |
| **[`unix-philosophy`](./.agents/skills/unix-philosophy/)** | **宏观**<br/>系统与 CLI | Eric S. Raymond《UNIX编程艺术》 | - 机制与策略分离、配置 5 级覆盖优先级、`--` 选项终结符与标准 CLI 参数约定<br>- `stdout` 仅机器数据 / `stderr` 诊断日志 / 成功缄默、数据驱动分派与透明文本协议 |
| **[`tech-communication`](./.agents/skills/tech-communication/)** | **交互**<br/>文档与复盘 | 酷壳分享模型 / Stack Overflow MRE | - 酷壳四段式 RFC/分享、`SKILL.md` + 4 份参考手册（分享指南 / README / MRE 提问 / 排障 RCA 与答疑） |
| **[`cpp-code-quality`](./.agents/skills/cpp-code-quality/)** | **工程**<br/>静态门禁 | Google Style / LLVM / ast-grep / Gitleaks / Lefthook | - [`env_check.sh`](./.agents/skills/cpp-code-quality/scripts/env_check.sh)、[`init_config.sh`](./.agents/skills/cpp-code-quality/scripts/init_config.sh)、[`run_check.sh`](./.agents/skills/cpp-code-quality/scripts/run_check.sh)（`strict`/`legacy`、`diff`/`all`）<br>- 内置 `.clang-tidy`、`.clang-format`、14 类 C++ `ast-grep` 规则、Gitleaks 密钥/隐私配置与 Lefthook |
| **[`systems-data-design`](./.agents/skills/systems-data-design/)** | **系统**<br/>内存与落盘 | Williams / Gregg / OSTEP / OSDI '14 | - 8-4-2-1 排布、`alignas(64)` 防伪共享、Ownership DAG、OSDI '14 四步原子写与 WAL 帧校验<br>- 4 份可编译 C++17 示例：`strong_type.hpp`、`result_and_typestate.hpp`、`scope_guard.hpp`、`crash_safe_writer.hpp` |
| **[`sql-craft`](./.agents/skills/sql-craft/)** | **存储**<br/>关系与索引 | Markus Winand / Bill Karwin | - 禁 `FLOAT/DOUBLE` 算金额、禁 Jaywalking/EAV/多态关联、闭包表与 `NOT EXISTS`<br>- B-Tree 等值在前范围在后、覆盖索引、Tuple/有界 Keyset 深分页改造 |
| **[`skill-craft`](./.agents/skills/skill-craft/)** | **元工程**<br/>Agent 技能 | Anthropic Agent Skills 规范 | - 双语双锚点 Frontmatter、上下文预算经济、单层披露、`Slop-to-Rule` 五层棘轮及标准模板 |
| **[`effective-cpp`](./.agents/skills/effective-cpp/)** | **现代C++**<br/>设计与惯用法 | Scott Meyers 三部曲<br/>*More C++ Idioms* | - **已合并原 `cpp-idioms`**：统一覆盖 RAII/Pimpl/Move 语义、`noexcept`、初始化捕获 Lambda、Rule of Zero vs Copy-and-Swap、SIOF<br>- NVI、`clone()`、Attorney-Client、CRTP（`[[no_unique_address]]`/hidden friends）、Type Erasure（6 份验证示例） |
| **[`cpp-concurrency`](./.agents/skills/cpp-concurrency/)** | **并发架构**<br/>线程与无锁 | Anthony Williams《C++并发实战》 | - `jthread`/RAII 线程守卫、构造期 `try/catch`、防参数退化、`scoped_lock` 与层级锁<br>- 内存序（`seq_cst`/`acq_rel`/`relaxed`）、CAS ABA 防御、`is_always_lock_free` 与 3 份 TSan 验证示例 |
| **[`muduo-cpp17`](./.agents/skills/muduo-cpp17/)** | **服务端**<br/>Reactor 与 Linux | 陈硕《Linux 多线程服务端编程》/ `muduo` | - One Loop Per Thread、`doPendingFunctors()` 出锁 `swap` 与唤醒条件、双缓冲日志、延迟自毁<br>- `shared_ptr` CoW `use_count==1`+`weak_ptr` 竞态陷阱、`makeWeakCallback`、`SocketsOps` 链接期 Mock<br>- Linux 多线程红线：禁运行期 `fork()`、`pthread_sigmask`+`signalfd`、TLS `SYS_gettid`、禁重载全局 `::operator new()` |
| **[`secure-cpp`](./.agents/skills/secure-cpp/)** | **安全边界**<br/>漏洞与加固 | Seacord / SEI CERT / SDL / OpenSSF | - 覆盖 `ast-grep` 盲区：`scanf("%s")`、`snprintf`/`strtol` 校验、`memcpy` 空指针 UB、`realloc` 泄漏、`std::vformat`<br>- 有符号溢出前置校验（防 UB 后置检查被删）与敏感擦除防 DSE、`openat`+`O_NOFOLLOW`+`fstat` 消 TOCTOU、`weakly_canonical`+`lexically_relative` 目录穿越防空串绕过<br>- OpenSSF Release 编译/链接参数、CFI 选项、libstdc++/libc++ 硬化宏与 4 步结构化安全审计流 |
| **[`cpp-testing`](./.agents/skills/cpp-testing/)** | **质量工程**<br/>测试与覆盖率 | GTest / GMock / RapidCheck / Sanitizers | - 离线优先 [`CMakeLists.txt.template`](./.agents/skills/cpp-testing/examples/CMakeLists.txt.template)（`build-asan` / `build-tsan` / coverage 隔离）<br>- AAA 契约测试、禁止测试加 `friend`、RapidCheck/libFuzzer/磁盘错误注入、全量 $\ge 80\%$ 与 Diff $\ge 85\%$ 门禁 |
| **[`software-requirements`](./.agents/skills/software-requirements/)** | **需求工程**<br/>分析与治理 | Karl Wiegers《软件需求》第3版/精髓 | - SIBV、BR/UR/FR、Rules Catalog、`系统应(shall)`、Planguage 量化、RTM 与 CCB 变更分析<br>- 3 份标准模板 + 工具脚本：[`lint_requirements.py`](./.agents/skills/software-requirements/scripts/lint_requirements.py) 与 [`calc_priority.py`](./.agents/skills/software-requirements/scripts/calc_priority.py) |
| **[`cpp-verification-playbook`](./.agents/skills/cpp-verification-playbook/)** | **流程编排**<br/>总控与盲审 | Poteto 信任金字塔 / 花园除草 | - T0/T1/T2 复杂度分级防过度仪式、4-Gate 交付剧本、[`verifier_dispatch_templates.md`](./.agents/skills/cpp-verification-playbook/references/verifier_dispatch_templates.md)<br>- 单入口总控脚本：[`verify_gate.sh`](./.agents/skills/cpp-verification-playbook/scripts/verify_gate.sh)（串联 DAG + 静态门禁 + ASan CTest + Fail-Closed TSan 压测 + Evidence Bundle） |
| **[`benchmark-checklist`](./.agents/skills/benchmark-checklist/)** | **性能实证**<br/>基准与压测 | `cursor/plugins/pstack` (`@poteto`, MIT) | - 性能基准报告前 7 项硬审：`strace`/`callgrind`/`perf` 定位真瓶颈、对等 Release 与 `reserve()` 调优<br>- 核查硬件与 Amdahl 上限、统计误差与 `objdump -d`/sink 防 DCE、`>= 5` 轮 A/B 交替并附 E2E 占比 |
| **[`correct`](./.agents/skills/correct/)** | **防呆演化**<br/>纠错固化 | `cursor/plugins/pstack` (`@poteto`, MIT) | - 梳理 git 历史/revert/review 注释中的高频重复错（>= 2 次），按「单一真相源架构 -> 强类型 -> 写明替代品的 Lint -> 行为测试 -> `Rule \| Enforced by` 规则表」逐级固化<br>- 要求每条新防线在真实历史坏 commit 上验证失败拦下，并清理已可机械强制的旧条文 |

### 3. 上游外部工具技能 (`.agents/skills/`)

同步保留来自 Anthropic 官方 [**anthropics/skills**](https://github.com/anthropics/skills.git) 的三门通用工具技能（已纳入 [lint_repo.py](./scripts/lint_repo.py) 的 `UPSTREAM_SKILLS` 豁免名单，不纳入 `package_agensi.sh` 对外打包）：

| 技能目录 (Skill) | 专注层级 | 理论与工具来源 | 核心能力说明 |
| :--- | :---: | :--- | :--- |
| **[`frontend-design`](./.agents/skills/frontend-design/)** | **前端开发** | Anthropic 官方技能库 | 指导现代 Web 视觉方向、字体排版系统、响应式布局与反 AI 模板化设计。 |
| **[`pdf`](./.agents/skills/pdf/)** | **PDF 工具** | Anthropic 官方 / PyMuPDF | PDF 表单结构提取、可填字段批量填充、包围盒（Bounding Box）校验与转图验证。 |
| **[`docx`](./.agents/skills/docx/)** | **Word 工具** | Anthropic 官方 / `docx` / OOXML | Word 创建避坑指南（DXA 宽度、`ShadingType.CLEAR`、`PositionalTab`）及批注/修订处理脚本。 |

---

## 4. 快速上手与触发条件 Prompt 速查 (Quick Start & Trigger Prompts)

将本仓挂载至支持自定义 Skill 的 Agent IDE / CLI（如 Google Antigravity），Agent 会依据对话上下文自动匹配触发；下方列出各核心技能对应的**典型触发场景与可直接使用的示例 Prompt**：

| 技能 (`Skill`) | 触发条件关键词 / 场景 | 可直接使用的触发 Prompt 示例 |
| :--- | :--- | :--- |
| **`code-design`** | 设计新模块、划分包边界、技术选型对比、评估架构耦合度 | `设计一个多租户权限校验模块：对比成熟三方库 Buy-vs-Build，划分 include/src 边界并用 check_include_dag.py 验证无环。` |
| **`code-review`** | 代码审查、排查并发/边界/生命周期缺陷、评估架构债务 | `按 code-review 流程审查这次支付回调改动：先跑 diff 静态门禁，再重点核查锁重入、UAF 与短读写边界。` |
| **`refactoring`** | 安全重构、降低复杂度、消除坏味道、下线旧通信通道 | `先给这段嵌套定价逻辑补齐特征测试网再小步重构；或按 Clean-Break 协议把旧共享内存通道彻底下线清理。` |
| **`unix-philosophy`** | 系统架构设计、CLI 工具开发、跨进程协议制定、配置系统 | `按 Unix 哲学设计一个日志过滤 CLI 工具：明确 stdin/stdout/stderr 分流、-- 参数边界与 5 级配置优先级。` |
| **`tech-communication`** | 技术方案/RFC、技术分享大纲、README、MRE 提报、RCA 复盘 | `把这次线上死锁事故整理成一份无指责 RCA 复盘（含 5-Whys 与长效防线）；或按 MRE 规范提炼最小复现 Issue。` |
| **`cpp-code-quality`** | C++ 静态检查、代码格式化、环境自检、“只对新代码检查” | `这是个历史老项目：先跑 env_check.sh 体检工具链，然后只针对本次 git diff 新增修改行执行格式化和静态检查。` |
| **`systems-data-design`** | 数据结构排布、Cache 伪共享、Typestate 状态流转、WAL 原子落盘 | `优化这个跨核高频统计结构体消除 False Sharing，并用 StrongType、Typestate 和 OSDI 14 四步原子落盘重写配置存储。` |
| **`sql-craft`** | 数据库表设计、B-Tree 索引优化、SQL 慢查询、深分页、反模式重构 | `把逗号分隔标签和 EAV 属性表重构为规范 Schema，给千万级订单列表设计等值在前的覆盖索引并改为 Keyset 分页。` |
| **`skill-craft`** | 创建新技能、编写 `SKILL.md`、优化触发描述、审查精简旧技能 | `按 skill-craft 最佳实践设计一个部署排障新技能：控制上下文预算，先把可判定检查下沉为 lint/脚本。` |
| **`effective-cpp`** | 现代 C++ 类与接口设计（Pimpl/NVI/CRTP/Type Erasure/移动转发） | `重构这段 C++98 遗留类：改为 unique_ptr + out-line Pimpl、noexcept 移动、NVI 模板方法并用 Attorney-Client 隔离友元。` |
| **`cpp-concurrency`** | 多线程设计、并发容器、`memory_order` 原子序、无锁/ABA、TSan 排障 | `设计一个带 Dummy Node 的细粒度锁队列与 Work-Stealing 线程池，排查 LockFreeStack::pop 的内存序竞态并用 TSan 验证。` |
| **`muduo-cpp17`** | C++17 服务端/网络、One Loop Per Thread、CoW 同步、Linux 系统红线 | `按 muduo 风格写一个 Reactor 网络模块：assertInLoopThread、pendingFunctors 出锁 swap、makeWeakCallback 防悬空并避开运行期 fork()。` |
| **`secure-cpp`** | 不可信输入防御、防溢出/UAF/格式化串/TOCTOU、安全审计、编译加固 | `对这段网络包和路径解析 C++ 代码做安全审计：查整型截断、openat 防 TOCTOU 与目录穿越，并输出 OpenSSF 编译加固参数。` |
| **`cpp-testing`** | C++ 单元测试、CMake 脚手架、GMock 打桩、ASan/TSan、Diff 覆盖率 | `按 cpp-testing 配置离线优先 GoogleTest + GMock 测试脚手架，对转账接口写 AAA 边界矩阵并开启 ASan/UBSan 门禁。` |
| **`software-requirements`** | 梳理 SIBV 问题、愿景范围、用例/BDD、SRS 歧义扫描、Planguage、优先级 | `用 SIBV 梳理需求并按 SRS 模板编写规约，用 Planguage 量化响应时间后运行 lint_requirements.py 和 calc_priority.py 排序。` |
| **`cpp-verification-playbook`** | C++17 功能/PR 端到端交付、独立 Verifier 盲审、Evidence Bundle、除草 | `按 cpp-verification-playbook 交付这个多模块 PR：先契约测试，再调 verify_gate.sh，最后派独立 Verifier 盲审收敛证据包。` |
| **`benchmark-checklist`** | 编写/审校微基准、两套实现性能对比、报告加速比、排查虚假优化 | `按 benchmark-checklist 核验这份 C++ 微基准报告：查 -O2 编译与 DCE、核对对称调优与物理上限，用交替复现 + 剖析工具给出真实加速比。` |
| **`correct`** | 被重复纠错、排查历史 revert/同类误用、把口头规范固化为代码与 Lint | `按 correct 梳理最近 commit 与 revert 中的高频重复误用：先收敛单一真相源或强类型，再补报错写明替代 API 的 lint 并用历史错例验证拦截。` |

- **全仓总控与回归护栏（一键运行）**：
  ```bash
  # 单模块/PR C++17 四关门禁 + ASan/TSan + Evidence Bundle
  ./.agents/skills/cpp-verification-playbook/scripts/verify_gate.sh --mode=all --tsan-repeat=3
  # 仓库规则预算、Skill Schema、Markdown 链接与 41 项脚本自检
  python3 scripts/lint_repo.py --check-budget && bash scripts/self_test.sh
  ```
- **上游工具技能**：直接提及 **网页 UI 美学重构**（`frontend-design`）、**`.pdf` 解析/填表**（`pdf`）或 **`.docx` 创建/批注**（`docx`）即可自动激活。

---

## 5. 项目目录全景 (Directory Layout)

```text
code-craft/
├── .agents/                               # AI Agent 规则与技能核心资产
│   ├── rules/
│   │   └── coding-standards.md            # 全局常驻底线规则 (<= 1,500 B，聚焦 KISS/门禁/实证)
│   └── skills/
│       ├── code-design/                   # 模块边界、Buy-vs-Build 与 check_include_dag.py
│       ├── code-review/                   # Phase 0 静态预检与并发/边界盲区审查
│       ├── refactoring/                   # 特征测试网重构与 Clean-Break 协议迁移
│       ├── unix-philosophy/               # 机制策略分离、管道与 CLI 规范
│       ├── tech-communication/            # RFC/分享/MRE/RCA 文档体系与 references/ 模板
│       ├── cpp-code-quality/              # run_check.sh、init_config.sh、env_check.sh 与 ast-grep/tidy 规则
│       ├── systems-data-design/           # 物理对齐、StrongType/Typestate/ScopeGuard/CrashSafeWriter 示例
│       ├── sql-craft/                     # B-Tree 列序、Keyset 分页、闭包表与 SQL 反模式防御
│       ├── skill-craft/                   # Agent Skill 双语双锚点、上下文预算与 Slop-to-Rule 模板
│       ├── effective-cpp/                 # [已合并 cpp-idioms] Meyers 三部曲 + More C++ Idioms + 6 份 C++17/20 示例
│       ├── cpp-concurrency/               # C++ 内存模型、并发原语、无锁队列与 3 份 TSAN 示例
│       ├── muduo-cpp17/                   # One Loop Per Thread、CoW 陷阱、WeakCallback 与 Linux 系统红线
│       ├── secure-cpp/                    # CERT/SDL/OpenSSF 安全编码、TOCTOU/目录穿越与编译加固
│       ├── cpp-testing/                   # 离线优先 CMakeLists.txt.template、GMock/RapidCheck 与 Sanitizer/覆盖率门禁
│       ├── software-requirements/         # 需求模板 (examples/) 与 lint_requirements.py / calc_priority.py (scripts/)
│       ├── cpp-verification-playbook/     # 4-Gate 交付剧本、verify_gate.sh 与盲审 Verifier 模板
│       ├── benchmark-checklist/           # [来自 pstack] 性能基准 7 项实证核验（防 DCE/调优/上限/交替）
│       ├── correct/                       # [来自 pstack] 历史高频误用归类与架构/类型/Lint 纠错固化闭环
│       ├── docx/                          # [上游: anthropics/skills] Word 创建与 XML 脚本
│       ├── frontend-design/               # [上游: anthropics/skills] Web 视觉设计与反模板化指南
│       └── pdf/                           # [上游: anthropics/skills] PDF 表单解析、填充与验证脚本
│
├── scripts/                               # 仓库级门禁、打包与回归测试工具
│   ├── lint_repo.py                       # 根规则字节上限、Skill Schema 与全仓 Markdown 断链校验
│   ├── self_test.sh                       # 41 项端到端门禁回归测试（syntax/tidy/ast-grep/gitleaks/DAG/verify_gate）
│   └── package_agensi.sh                  # 分发打包脚本（自动剥离大型电子书资料与上游工具技能）
│
├── demo/                                  # 5 阶段全流程端到端示范工程（需求 -> 架构 -> C++ 实现 -> 测试 -> 重构）
├── resources/                             # 原始经典文献与资料库（effective-cpp、more-cpp-idioms、secure-cpp 等）
├── .clang-format                          # Google 风格基线 + 右对齐指针 + 120 列宽
├── .clang-format-ignore                   # 格式化自动排除目录
├── .clang-tidy                            # 高信噪比 C++17 静态分析规则（含 WarningsAsErrors）
├── lefthook.yml                           # Git pre-commit 增量格式化/AST/密钥与文档链路门禁
├── README.md                              # 项目中文说明
└── README_EN.md                           # 项目英文说明 (English Documentation)
```

---

## 6. 设计权衡与架构决策 (Design Trade-offs)

1. **为什么坚持可执行门禁优先、渐进瘦身 Markdown？**
   * *权衡*：冗长的教科书摘要和流程大图会消耗上下文却不一定改善输出；能写进编译器警告、`.clang-tidy`、`ast-grep` YAML、`gitleaks` TOML 或 Python/Bash 检查脚本的约束，不应靠口头叮嘱维持。
   * *决策*：通过 **Slop-to-Rule 棘轮**把可判定约束下沉为确定性门禁，仅保留不可替代的判断框架、隐蔽陷阱与可编译最小模板，并由 `lint_repo.py --check-budget` 与 `self_test.sh` 持续守门。
2. **为什么拆分为多技能、但合并 `effective-cpp` 与 `cpp-idioms`？**
   * *权衡*：正交关注点（SQL、需求、安全审计、并发无锁、服务端 Reactor）独立触发可防语义污染（例如避免 `cpp-concurrency` 的手写无锁建议污染 `muduo-cpp17` 的线程封闭模型）；但高度同源的现代 C++ 类设计与设计惯用法拆成两份反而割裂上下文。
   * *决策*：将 `cpp-idioms` 并入 `effective-cpp`，同时保留 18 个边界清晰的专门技能按需加载。

---

## 7. 如何贡献与扩展 (Extending the Knowledge Base)

1. **沉淀原始资料**：将书籍、RFC 或论文整理至 `resources/<topic>/`；
2. **先做工具后写文档**：可机械化的错误优先增补为 `.clang-tidy`、`ast-grep` 规则或 `scripts/` 校验脚本；
3. **构建结构化技能**：参照 `skill-craft`，在 `.agents/skills/<skill-name>/` 编写双语双锚点 `SKILL.md`（控制在 ~1.5–6 KB、<= 140 行），仅对大块结构化模板使用单层 `examples/` / `references/`；
4. **严格门禁验收**：
   ```bash
   python3 scripts/lint_repo.py --check-budget
   bash scripts/self_test.sh
   ```

---

## 8. 致敬与思想源泉 (Acknowledgements)

本项目知识体系提炼自以下经典著作与开源项目：
* **Martin Fowler** ——《重构：改善既有代码的设计》
* **Eric S. Raymond** ——《UNIX 编程艺术》
* **Robert C. Martin (Uncle Bob)** ——《敏捷软件开发：原则、模式与实践》
* **Scott Meyers** ——《Effective C++》《More Effective C++》《Effective Modern C++》与 **Wikibooks**《More C++ Idioms》
* **Anthony Williams** ——《C++ Concurrency in Action (2nd Ed)》
* **陈硕（Shuo Chen）** ——《Linux 多线程服务端编程：使用 muduo C++ 网络库》
* **Robert C. Seacord** ——《Secure Coding in C and C++ (2nd Ed)》、SEI CERT & OpenSSF Hardening Guidelines
* **Brendan Gregg** ——《系统性能（Systems Performance）》、**OSTEP** 与 **OSDI '14** 崩溃一致性研究
* **Markus Winand** & **Bill Karwin** ——《SQL Performance Explained》与《SQL 反模式》
* **Karl Wiegers & Joy Beatty** ——《软件需求（第 3 版）》与《软件需求精髓》
* **Lauren Tan (@poteto)** —— *All Code Is Slop*、验证闭环方法论与 [`cursor/plugins/pstack`](https://github.com/cursor/plugins/tree/main/pstack)（`benchmark-checklist`、`architect` 与 `correct` 思路来源，MIT）
* **Anthropic 官方技能社区** —— [anthropics/skills](https://github.com/anthropics/skills.git)（`frontend-design`、`pdf`、`docx`）
* **陈皓（CoolShell）** & **Stack Overflow** —— 技术分享模型与 MRE 提问规范

---
*MIT License © 2026 lilucpp. Built with discipline, precision, and passion.*
