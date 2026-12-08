---
name: code-review
description: >-
  Conducts structured code reviews for logic bugs, concurrency races, security boundaries, and architecture drift.
  Use when reviewing code, diagnosing defects, or evaluating architectural debt.
  结构化代码审查与缺陷诊断技能。当用户要求审查代码、排查并发/边界/生命周期缺陷或评估架构债务时触发。
---

# Code Review

1. **Phase 0: Profile Selection & Mechanical Pre-Flight** (run before manual reading; never add `--warn-only` unless explicitly requested):
   - **`strict` (new/modernized repo — both `.clang-format` and `.clang-tidy` exist)**:
     - `./.agents/skills/cpp-code-quality/scripts/run_check.sh --mode=diff --profile=strict --dir=<proj>`
     - `python3 ./.agents/skills/code-design/scripts/check_include_dag.py --root <proj>`
   - **`legacy` (missing `.clang-format` or `.clang-tidy`)**:
     - `./.agents/skills/cpp-code-quality/scripts/run_check.sh --mode=diff --profile=legacy --dir=<proj>`
     - Omit untouched formatting, naming, magic-number, and broad refactoring noise from the report; focus strictly on correctness, memory/lifetime, concurrency, bounds, and minimal surgical fixes.
2. **Semantic Blind Spots Static Tools Miss**:
   - **Lock topology**: Same-mutex reentrancy (public locked method calling another public locked method -> self-deadlock), AB-BA lock order, lock-held callbacks/I/O, returning references/iterators out of lock scope (UAF), Check-Then-Act across lock release/reacquire.
   - **Boundaries & I/O**: Unsigned `size - 1` underflow when empty; short `read`/`write` & `EINTR` handling; partial failure cleanup.
   - **Parallel Wheels & Cross-Platform**: Reimplementing an existing repo utility/library; unguarded POSIX/Windows assumptions or transitive static link libs.
3. **Evidence-Based Output**: Report `[Blocker/Major/Minor]` with exact `file:line`, failure trigger, minimal fix, and raw Phase 0 tool exit codes/summary counts.
