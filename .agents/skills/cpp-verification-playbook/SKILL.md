---
name: cpp-verification-playbook
description: >-
  Orchestrates end-to-end C++17 feature delivery, independent verifier gating, evidence-bundle reporting, and periodic codebase pruning based on Poteto's verification-harness methodology.
  Use when executing a multi-step C++ feature or PR workflow, enforcing contract-first and runtime self-verification gates, running an independent verifier pass, or pruning dead code and AI slop in a C++ repository.
  基于 Poteto 信任金字塔与验证闭环理念的 C++17 端到端交付剧本、独立审查门禁与“软件花园除草”编排技能。
  当用户要求按严格工程剧本端到端交付 C++ 功能/PR、执行独立上下文交叉验证、收敛交付证据包，或对代码库进行定期除草清理（死代码/僵尸头文件/重复轮子治理）时触发。
---

# C++17 End-to-End Delivery Playbook & Garden Pruning

*(Disambiguation: single-point design -> `code-design`; one-off audit -> `code-review`; test authoring -> `cpp-testing`; full feature orchestration & pruning -> this skill.)*

## 0. Complexity Triage (Prevent Over-Ceremony)

| Tier | Scope | Required Workflow |
| :---: | :--- | :--- |
| **T0** | Docs, comments, link fixes (zero code change) | Skip playbook; verify `git diff` + links only |
| **T1** | Single-module small fix (`<= 3` files, no lock/persistence/cross-layer change) | Single context: failing/boundary test -> minimal fix -> `verify_gate.sh` |
| **T2** | Cross-module feature, concurrency/atomics, file persistence, major refactor | Full **4-Gate Playbook** + fresh blind Verifier + Evidence Bundle |

## 1. 4-Gate Delivery Playbook

1. **Gate 1 — Contract & Failing Test First**:
   - Place module headers cleanly (`include/<mod>/` + `src/`), reusing `include/core/` primitives (`StrongType`, `Result<T, E>`, `ScopeGuard`, `ChannelHandle`); verify boundaries via `check_include_dag.py`.
   - Write failing AAA/RapidCheck boundary tests first. For binary formats or persistence, **mandate header metadata bit-flip tests (version/`count`/flags) and oversized malformed `count` rejection tests**.
2. **Gate 2 — Minimal Diff & Single-Entry Gate**:
   - Implement only the minimal C++17 diff needed to pass Gate 1 tests.
   - Run `./.agents/skills/cpp-verification-playbook/scripts/verify_gate.sh --dir=. --mode=diff --require-tests` (add `--tsan-repeat=20` for concurrency edits — fails closed if `build-tsan` is missing; `--warn-only` only when explicitly told it is a legacy repo).
   - Escalate recurring AI errors down the ratchet: `.clang-tidy` / `clang-query` -> `ast-grep` YAML -> `gitleaks` / `check_include_dag.py` -> `coding-standards.md` + Gate 3 audit.
3. **Gate 3 — Fresh-Context Blind Verification Loop**:
   - For T2 work, dispatch a fresh read-only Verifier (`invoke_subagent` `TypeName: "self"` or read-only `swarm` verifier) using the exact isolated prompt and checklist in [`references/verifier_dispatch_templates.md`](./references/verifier_dispatch_templates.md). **Never leak author hints** ("I fixed/passed"). Loop back to Gate 2 until **0 Blocker & 0 Major**.
4. **Gate 4 — Evidence Bundle & Human Sign-Off**:
   - Report the verbatim **Evidence Bundle** table from `verify_gate.sh`; ask user confirmation before any `git commit`.

## 2. Periodic Software Garden Pruning

When asked to prune dead code, AI slop, or tech debt:
1. Scan baselines: `run_check.sh --mode=all --warn-only`, `check_include_dag.py --root . --dump-graph --warn-only`, and `cppcheck --language=c++ --std=c++17 --enable=unusedFunction --quiet -i third_party/ -i build/ -i tests/ src/ include/`.
2. Remove dead functions, unused `#include`s (`misc-include-cleaner`), and duplicate bespoke wheels (converge onto the repository's chosen third-party libraries, locking banned APIs in `ast-grep` YAML).
