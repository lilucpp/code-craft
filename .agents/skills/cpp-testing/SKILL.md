---
name: cpp-testing
description: >-
  Architects, implements, and automates modern C++ testing suites using GoogleTest, Catch2, GoogleMock, Sanitizers, and Coverage tools.
  Use when configuring CMake test harnesses (FetchContent/CTest), authoring AAA unit tests, designing boundary condition test matrices, decoupling code with dependency injection and GMock (MOCK_METHOD), enabling ASan/UBSan, or establishing CI/CD quality gates.
  基于 GoogleTest、Catch2、GoogleMock 与 LLVM Sanitizers 的现代 C++ 单元测试、Mock 隔离与质量流水线专家技能。
  当用户要求编写 C++ 单元测试、配置 CMake 测试脚手架（FetchContent/CTest）、实现 AAA 模式测试用例、设计参数化测试（TEST_P/TYPED_TEST）、使用 GMock 进行依赖注入与接口打桩、配置 ASan/UBSan 内存消毒剂、计算代码覆盖率（lcov/llvm-cov）或搭建 CI/CD 质量卡点时触发。包含“主动测试架构”与“遗留代码可测性重构”双重引擎。
---

# Modern C++ Testing, Sanitizers & CI Pipeline

1. **CMake & Sanitizer Scaffolding**:
   - Base test harnesses on [`examples/CMakeLists.txt.template`](./examples/CMakeLists.txt.template) (C++17, offline-first `find_package(GTest QUIET)` with `FetchContent` fallback, `DISCOVERY_MODE PRE_TEST`, mutually exclusive ASan/UBSan `build-asan`, TSan `build-tsan`, and coverage builds).
   - Run ASan/UBSan with:
     `ASAN_OPTIONS="halt_on_error=1:detect_leaks=1:detect_stack_use_after_return=1:check_initialization_order=1" UBSAN_OPTIONS="print_stacktrace=1:halt_on_error=1"`
   - Run TSan stress loops on `-DENABLE_SANITIZERS=OFF -DENABLE_TSAN=ON` (prepend `setarch x86_64 -R` on high-ASLR Linux kernels):
     `TSAN_OPTIONS="halt_on_error=1:second_deadlock_stack=1:history_size=7" ./build-tsan/unit_tests --gtest_repeat=50 --gtest_shuffle`
   - Suppress third-party noise via `-fsanitize-ignorelist=...` rather than disabling sanitizers.
2. **Test Design & Anti-Slop Discipline**:
   - Follow **AAA (Arrange-Act-Assert)** against public contracts; **never add `friend` to unit test classes** to poke private methods (extract collaborators instead), and isolate test state across cases.
   - Inject clocks (`ITimeProvider`), I/O, and network clients via constructor/template interfaces rather than hardcoding `new ConcreteClient()` or `system_clock::now()`; use modern GMock `MOCK_METHOD(..., (override))` with explicit `.Times(...)` / `StrictMock` / `NiceMock` intent.
   - Cover empty / single-item / min-max / invalid boundaries plus exception-safety rollback (`TEST_P` / `TYPED_TEST` to eliminate duplicate suites).
   - For parsers, codecs, state machines, and concurrent containers, add **RapidCheck** property tests (round-trip/idempotence) or **libFuzzer**; for persistence paths, inject write/`ENOSPC`/`EIO` failures verifying atomic rollback and zero leaked `.tmp` files.
3. **Progressive CI & Coverage Gate** (aligns with `verify_gate.sh`):
   - Sequence: `run_check.sh` -> ASan/UBSan CTest (`build-asan`) -> TSan repeat=50 (`build-tsan`) -> Coverage build (`-DENABLE_SANITIZERS=OFF -DENABLE_COVERAGE=ON`): enforce **total line coverage `>= 80%`** via `lcov`, plus **incremental diff coverage `>= 85%`** (`gcovr` + `diff-cover --compare-branch=origin/main --fail-under=85`) when those tools are installed.
