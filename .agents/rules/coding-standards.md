# 编码规范与交付底线 (Clean Coding Standards)

> 常驻高信噪比基线：仅保留工具无法替代的设计原则与硬门禁；函数规模、边界检查、内存布局与 SQL 规范由 `.clang-tidy`、`ast-grep` 及对应领域 Skill 分别承担。

## 1. 设计与代码洁癖

- **KISS 与依赖无环**：领域模型、调度逻辑与底层 I/O 解耦，组合优于继承；跨模块依赖保持 DAG。
- **卫语句与 Fail-Fast**：入口前置契约校验并尽早返回，严禁静默吞异常或无效降级；变更保持最小可编译集。
- **自解释与 Why 注释**：注释仅解释业务约束或底层陷阱（Why），不复述代码行为（What）。

## 2. 实证与硬门禁

- **C++17 交付必过门禁**（默认严格阻断；老项目仅在用户明确要求时追加 `--warn-only`）：
  1. `./.agents/skills/cpp-code-quality/scripts/run_check.sh --mode=diff`
  2. 多模块工程运行 `./.agents/skills/code-design/scripts/check_include_dag.py`
  3. 单元测试开启 `ASan + UBSan`（并发模块叠加 `TSan`）
- **实证优先**：遇歧义或并发/底层机制不确定时，编写最小可运行 Demo 验证后再下结论。
- **确认提交**：严禁私自 `git commit`，向用户汇报改动并获明确确认后再提交。
