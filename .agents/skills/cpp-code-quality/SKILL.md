---
name: cpp-code-quality
description: >-
  Inspects, formats, and lints C++ code with clang-format and clang-tidy, supporting full codebase scans, legacy project incremental checks (diff-only), and environment pre-flights.
  Use when asked to format C++ code, run static analysis, check toolchain readiness, or inspect only new/modified lines.
  C++代码规范格式化与静态检查专家技能。支持自动检测本地工具环境、初始化项目.clang-format与.clang-tidy配置、支持全量检查与老项目增量检查(仅检查新代码/改动行)、自动屏蔽三方库与构建目录告警。
  当用户要求执行C++静态检查、C++代码格式化、检查代码质量工具链环境、或要求“只对新代码检查”时触发此技能。
---

# C++ Code Quality & Static Analysis

1. **Privilege & Environment Pre-Flight (CRITICAL)**:
   - Run `./.agents/skills/cpp-code-quality/scripts/env_check.sh` first.
   - **Never run interactive `sudo`** (`sudo apt-get` / `sudo yum`) in restricted sandboxes. If system tools (`clang-format`, `clang-tidy`, `cppcheck`, `cmake`) are missing, inform the user that root is required and provide copy-pasteable host commands (`sudo apt-get update && sudo apt-get install -y clang-format clang-tidy clang-tools cppcheck cmake`) or Docker (`docker run --rm -v "$(pwd):/src" -w /src ghcr.io/muttleyxd/clang-tools:18 ...`). Rootless binaries (`ast-grep`, `lefthook`, `gitleaks`) install under `~/.local/bin/`.
   - Check `.github/workflows/` or `Dockerfile` before touching existing CMake build caches.
2. **Initialize Configs** (when `.clang-format` / `.clang-tidy` / `sgconfig.yml` are missing):
   - Run `./.agents/skills/cpp-code-quality/scripts/init_config.sh .` (generates `.clang-format`, `.clang-format-ignore`, `.clang-tidy`, `sgconfig.yml` + `.ast-grep/`, `lefthook.yml`, `.gitleaks*.toml`).
3. **Run Checks (Strict Gate by Default)**:
   - Incremental PR/diff gate: `./.agents/skills/cpp-code-quality/scripts/run_check.sh --mode=diff` (add `--fix` to format diff; `--std=c++20` to override default `c++17`).
   - Full repo scan: `./.agents/skills/cpp-code-quality/scripts/run_check.sh --mode=all [--fix]`.
   - Targeted gate: `--tool=ast-grep` or `--tool=gitleaks`.
   - Add `--warn-only` (or `--profile=legacy`) **only** when the user explicitly asks for non-blocking legacy baseline scanning.
4. **Suppression Hygiene**:
   - Mark third-party CMake headers `SYSTEM` (`target_include_directories(... SYSTEM PRIVATE ...)`).
   - For noisy unit-test fixtures, override locally in `tests/.clang-tidy` with `InheritParentConfig: true` and `-readability-magic-numbers,-readability-function-size,-cppcoreguidelines-avoid-c-arrays`.
