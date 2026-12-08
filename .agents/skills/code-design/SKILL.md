---
name: code-design
description: >-
  Guides module boundaries (CCP/CRP/ADP), interface contracts (OCP/ISP/DbC), and buy-vs-build decisions.
  Use when designing modules, defining interfaces, or checking architectural coupling.
  基于组件原则与契约式设计的模块划分与架构决策技能。当用户要求设计新模块、划分包边界或评估架构耦合度时触发。
---

# Code Design

1. **Buy vs. Build First**: Before writing custom transport, parsing, or infra code, compare mature C++ OSS libraries (e.g. `libcurl`, `cpr`, `cpp-httplib`, `nlohmann_json`, `RapidJSON`, `spdlog`) vs. custom implementation with explicit trade-offs (and document why if sandbox/constraints require a custom fallback).
2. **CMake Physical Boundary Isolation**:
   - Place public headers in `modules/<mod>/include/<mod>/` (`PUBLIC`) and private implementation/detail headers in `modules/<mod>/src/` or `modules/<mod>/src/detail/` (`PRIVATE`).
   - Never use global `include_directories()` or expose `src/`/`detail/` as `PUBLIC`; `domain` must only link `core` (invert cross-layer dependencies via thin interfaces in `domain`/`core` implemented by `infra`).
3. **Contracts & Minimal Surface**:
   - Enforce fail-fast DbC preconditions (`Result<T>`) and thin role-based interfaces (ISP); do not add unrequested convenience accessors/methods (e.g. unused `Name()`, `Count()`) or speculative abstractions (YAGNI).
   - Verify topology with:
     `python3 ./.agents/skills/code-design/scripts/check_include_dag.py --root .`
