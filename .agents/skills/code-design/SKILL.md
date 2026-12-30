---
name: code-design
description: >-
  Guides module boundaries (CCP/CRP/ADP), pre-code shape design (single state owner, one path, minimal caller surface), interface contracts (OCP/ISP/DbC), and buy-vs-build decisions.
  Use when designing modules, architecting cross-boundary features, defining types/interfaces, or checking architectural coupling.
  基于组件原则、契约式设计与两套草图比选的模块划分与架构决策技能。当用户要求设计新模块、先设计类型/接口边界、划分包边界或评估架构耦合度时触发。
---

# Code Design

1. **Buy vs. Build First**: Before writing custom transport, parsing, or infra code, compare mature C++ OSS libraries (e.g. `libcurl`, `cpr`, `cpp-httplib`, `nlohmann_json`, `RapidJSON`, `spdlog`) vs. custom implementation with explicit trade-offs (and document why if sandbox/constraints require a custom fallback).
2. **Pre-Code Two-Shape Sketch** *(from `pstack/architect`, MIT)*: Before writing non-trivial cross-boundary code, trace touched systems and sketch **two different shapes** (types, signatures, module/ownership boundaries). Pick the shape where each piece of state has **one owner**, each task has **one supported path**, and callers need to know **least**; redesign instead of patching if workarounds repeat.
3. **CMake Physical Boundary Isolation**:
   - Place public headers in `modules/<mod>/include/<mod>/` (`PUBLIC`) and private implementation/detail headers in `modules/<mod>/src/` or `modules/<mod>/src/detail/` (`PRIVATE`).
   - Never use global `include_directories()` or expose `src/`/`detail/` as `PUBLIC`; `domain` must only link `core` (invert cross-layer dependencies via thin interfaces in `domain`/`core` implemented by `infra`).
4. **Contracts & Minimal Surface**:
   - Enforce fail-fast DbC preconditions (`Result<T>`) and thin role-based interfaces (ISP); do not add unrequested convenience accessors/methods (e.g. unused `Name()`, `Count()`) or speculative abstractions (YAGNI).
   - Verify topology with:
     `python3 ./.agents/skills/code-design/scripts/check_include_dag.py --root .`
