# 🏛️ Code-Craft: Software Engineering & Architecture Skills for Autonomous AI Agents

> **One-Line Value Proposition**: Distills software engineering classics into an **executable-guardrails-first, progressive-disclosure** system for AI coding agents — **1 compact always-on rule (`< 1.5 KB`) + 18 core engineering skills + 3 upstream utility skills + automated static/runtime verification gates**.

English | [简体中文](./README.md)

---

## 1. Why Code-Craft? (Problem Model & Vision)

While modern Large Language Models (LLMs) excel at syntax generation, real-world systems engineering exposes three recurring failure modes:

1. **Silent Boundary & Concurrency Bugs**: Generated code frequently leaks across module layers, ignores filesystem error codes, overflows unsigned/signed bounds, races on shutdown, or mixes abstractions;
2. **Context Bloat & Diluted Attention**: Injecting hundreds of kilobytes of textbook prose into every prompt wastes context without reliably preventing bugs — checks that can be decided mechanically belong in compilers, linters, AST matchers, and tests;
3. **Unverified "Looks Good" Fixes**: Without unified static analysis, include-DAG verification, and sanitizer stress suites, fixes often pass superficial inspection while failing under TSan/ASan or CI builds.

### Our Approach (The Slop-to-Rule Ratchet)
Following the **Google Antigravity / Agent Customization Specification**, every mechanically enforceable constraint is pushed down into `.clang-tidy`, `ast-grep`, `gitleaks`, `lefthook`, `check_include_dag.py`, `lint_repo.py`, and `verify_gate.sh`. `coding-standards.md` and `SKILL.md` keep only irreducible architectural judgment, subtle failure traps, and minimal compiled templates loaded on demand.

---

## 2. Architecture Topology

Code-Craft enforces a **"One Horizontal, Eighteen Verticals + Deterministic Gate Chain"** defense-in-depth matrix:

```mermaid
flowchart LR
    subgraph Global Baseline Rules ["Always-On Rule (<= 1.5 KB)"]
        R["coding-standards.md<br/>KISS / DAG / Fail-Fast / Why Comments<br/>3 Hard Gates / Empirical Demo / Confirm Commit"]
    end

    subgraph Specialized Skills Matrix ["18 Core Skills (Progressive Disclosure)"]
        S1["code-design: Buy-vs-Build + CMake Isolation + check_include_dag.py"]
        S2["code-review: Phase 0 strict/legacy Pre-Flight + Lock-Topology/Bounds Audit"]
        S3["refactoring: Characterization Safety Net + Two Hats + Clean-Break Cutover"]
        S4["unix-philosophy: Policy/Mechanism Separation + Pipeline/stdio + CLI Options"]
        S5["tech-communication: CoolShell Sharing Model + MRE Asking + 5-Whys RCA"]
        S6["cpp-code-quality: run_check/init_config + tidy/ast-grep/gitleaks/lefthook"]
        S7["systems-data-design: 8-4-2-1 Packing + alignas(64) + StrongType/Typestate + Atomic Write"]
        S8["sql-craft: B-Tree Column Order + Keyset Pagination + Closure Table + Antipattern Bans"]
        S9["skill-craft: Bilingual Dual-Anchor + Slop-to-Rule Ratchet + Context Budget"]
        S10["effective-cpp: Meyers Trilogy + More C++ Idioms (NVI/CRTP/Type Erasure/Attorney/Pimpl)"]
        S11["cpp-concurrency: jthread/RAII + Lock Hierarchy + Acquire-Release + Lock-Free/ABA"]
        S12["muduo-cpp17: One Loop Per Thread + CoW Traps + WeakCallback + SocketsOps + fork/signalfd"]
        S13["secure-cpp: Seacord/CERT/OpenSSF + Blind-Spot APIs + TOCTOU/Path Traversal + CFI"]
        S14["cpp-testing: Offline CMake Template + GTest/GMock/RapidCheck + ASan/TSan + Diff Coverage"]
        S15["software-requirements: SIBV + BR/UR/FR + Planguage + lint_requirements/calc_priority"]
        S16["cpp-verification-playbook: T0/T1/T2 Triage + 4-Gate + verify_gate.sh + Blind Verifier"]
        S17["benchmark-checklist: 7-Question Perf Vet (Limiter/Tuning/Limits/Errors/A-B/E2E/Anti-DCE)"]
        S18["correct: Post-Correction Ratchet (Git History Mining/Single Source/Types/Guided Lint/Rule Table)"]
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

## 2.1 Modern Software Development Life Cycle (SDLC) Mapping Guide

The diagram and matrix below map the 18 core engineering skills across the 6 standard SDLC phases:

```mermaid
flowchart TD
    subgraph S1 ["Phase 1: Requirements Engineering (Requirements)"]
        direction LR
        REQ["software-requirements<br>• SIBV Pain Points / Scope Exclusions<br>• BR/UR/FR & Rules Catalog<br>• Planguage / Ambiguity Lint / Priority"]
    end

    subgraph S2 ["Phase 2: Architecture & Data Modeling (Architecture & Design)"]
        direction LR
        DIR["code-design<br>• Buy-vs-Build / CMake Isolation<br>• check_include_dag.py"]
        UNIX["unix-philosophy<br>• KISS / Pipelines / Policy vs Mechanism"]
        DATA["systems-data-design<br>• Memory Packing / Typestate / WAL"]
        SQL["sql-craft<br>• B-Tree Indexing / Keyset / Closure Table"]
        DIR ~~~ UNIX ~~~ DATA ~~~ SQL
    end

    subgraph S3 ["Phase 3: High-Quality Construction (Implementation)"]
        direction LR
        EFF_CPP["effective-cpp<br>• RAII / Pimpl / Move<br>• NVI / CRTP / Type Erasure / Attorney"]
        MUDUO["muduo-cpp17<br>• One Loop Per Thread<br>• CoW / WeakCallback / fork-signalfd"]
        CONCURRENCY["cpp-concurrency<br>• jthread / Acquire-Release / Lock-Free"]
        SECURE["secure-cpp<br>• Blind-Spot APIs / TOCTOU / CFI"]
        EFF_CPP ~~~ MUDUO ~~~ CONCURRENCY ~~~ SECURE
    end

    subgraph S4 ["Phase 4: Testing Engineering & Quality Gates (Testing & Quality Gates)"]
        direction LR
        TEST["cpp-testing<br>• Offline-First CMake / GMock<br>• ASan / UBSan / TSan / Diff Coverage"]
        QUALITY["cpp-code-quality<br>• run_check.sh (strict/legacy)<br>• tidy / ast-grep / gitleaks"]
        PLAYBOOK["cpp-verification-playbook<br>• T0/T1/T2 Triage / 4-Gate<br>• verify_gate.sh / Blind Verifier"]
        BENCH["benchmark-checklist<br>• Limiter Profiling / Anti-DCE / A-B<br>• Physical Limits & E2E Share"]
        TEST ~~~ QUALITY ~~~ PLAYBOOK ~~~ BENCH
    end

    subgraph S5 ["Phase 5: Review Diagnostics & Safe Refactoring (Review & Refactoring)"]
        direction LR
        REVIEW["code-review<br>• Phase 0 Pre-Flight + Lock/Bounds Audit"]
        REFACTOR["refactoring<br>• Characterization Tests / Baby Steps / Clean-Break"]
        REVIEW ~~~ REFACTOR
    end

    subgraph S6 ["Phase 6: Communication, Post-Mortem & Hardening (Communication & Hardening)"]
        direction LR
        COMM["tech-communication<br>• Architecture RFC / Production README<br>• Minimal Reproducible Example (MRE) / RCA"]
        CORRECT["correct<br>• Mine Git Reverts / Repeat Bugs<br>• Single Source / Types / Guided Lint"]
        COMM ~~~ CORRECT
    end

    S1 --> S2
    S2 --> S3
    S3 --> S4
    S4 --> S5
    S5 --> S6
```

| SDLC Phase | Recommended Skills | Core Engineering Challenges Addressed | Core Deliverables & Baselines |
| :--- | :--- | :--- | :--- |
| **Phase 1: Requirements Engineering** | **`software-requirements`** | • SIBV pain-point framing and explicit Out-of-Scope exclusions<br>• Standalone Rules Catalog, active `The system shall` wording, and Planguage metrics<br>• Automated ambiguity linting (`lint_requirements.py`), Wiegers priority scoring (`calc_priority.py`), and RTM traceability | • Vision & Scope Doc<br>• SRS Specification<br>• Prioritized Feature Matrix & RTM |
| **Phase 2: Architecture & Data Modeling** | **`code-design`**<br>**`unix-philosophy`**<br>**`systems-data-design`**<br>**`sql-craft`** | • Open-source Buy-vs-Build evaluation and CMake `PUBLIC`/`PRIVATE` isolation (`check_include_dag.py`)<br>• Separation of mechanism/policy, `stdout`/`stderr` streams, and textual protocols<br>• 8-4-2-1 packing, `alignas(64)`, `StrongType`/`Typestate`, and OSDI '14 atomic persistence<br>• B-Tree equality-first composite indexes, Keyset pagination, and Closure Tables | • Acyclic Module DAG<br>• Zero-Cost Strong Types & Interfaces<br>• Physical DDL & Composite Indexes |
| **Phase 3: High-Quality Construction** | **`effective-cpp`**<br>**`muduo-cpp17`**<br>**`cpp-concurrency`**<br>**`secure-cpp`** | • Unified RAII/Pimpl/Move semantics alongside NVI, CRTP, Type Erasure, Attorney-Client, and Copy-and-Swap<br>• Thread-confined Reactor loops, `shared_ptr` CoW traps, `WeakCallback`, link-time `SocketsOps` mocks, and Linux `fork`/`signalfd` safety<br>• Lock-free/atomic memory ordering, `jthread` RAII guards, and TSan verification<br>• Untrusted-input bounds, integer overflow prechecks, `openat` TOCTOU defense, and OpenSSF compiler hardening | • Modern C++17/20 Production Source<br>• Low-Contention Server & Concurrent Structures<br>• Hardened Untrusted-Input Boundaries |
| **Phase 4: Testing & Quality Gates** | **`cpp-testing`**<br>**`cpp-code-quality`**<br>**`cpp-verification-playbook`**<br>**`benchmark-checklist`** | • Offline-first CMake harness, GMock injection, RapidCheck/fault injection, and ASan/TSan/Diff coverage ($\ge 80\%$ / $\ge 85\%$)<br>• Unified `run_check.sh` dispatching `clang-format`, `clang-tidy`, `cppcheck`, `ast-grep`, `gitleaks`, and `lint_repo.py`<br>• T0/T1/T2 triage, single-entry `verify_gate.sh`, and fresh-context blind Verifier Evidence Bundles<br>• 7-question perf vetting (`perf`/`callgrind`/`strace`, symmetric Release & `reserve()` tuning, anti-DCE `objdump`, interleaved A/B runs, E2E share) | • Zero-Defect ASan/UBSan/TSan Reports<br>• Strict Static Gate Pass<br>• Auditable Evidence Bundle & Verified Benchmarks |
| **Phase 5: Review & Safe Refactoring** | **`code-review`**<br>**`refactoring`** | • Phase 0 mechanical pre-flight (`strict`/`legacy`) + manual audit of lock topology, UAF, `size - 1` underflow, `EINTR`, and parallel wheels<br>• Characterization test safety net, Two Hats separation, and Clean-Break protocol retirement | • `[Blocker/Major/Minor]` Audit Report<br>• Behavior-Preserving Incremental Diffs |
| **Phase 6: Communication & Hardening** | **`tech-communication`**<br>**`correct`** | • CoolShell 4-stage RFCs/talks, production READMEs, Stack Overflow MREs, and blameless 5-Whys RCAs<br>• Mines repeated mistake classes from git history/reverts and locks fixes into single-source architecture, types, or replacement-naming lints | • Architecture RFCs & READMEs<br>• Incident RCA Reports<br>• Replay-Verified Compile/Lint Gates & Rule Table |

---

## 3. Skills & Rules Matrix

### 1. Global Baseline Rules (`.agents/rules/`)
* **[`coding-standards.md`](./.agents/rules/coding-standards.md)** (strictly trimmed to `1.3 KB`, under the `1,500 B` cap enforced by `lint_repo.py --check-budget`):
  * **Design & Hygiene**: KISS and acyclic module dependencies (DAG), Guard Clauses & Fail-Fast (never swallow exceptions), minimal compilable diffs, and Why-only comments;
  * **Domain Offloading**: Function size/complexity, integer bounds, memory packing, and SQL rules live in `.clang-tidy`, `ast-grep`, and on-demand skills rather than bloating always-on context;
  * **Empirical Verification & Three Hard Gates**: Every C++17 change runs `run_check.sh --mode=diff`, `check_include_dag.py`, and `ASan + UBSan (+ TSan)`; ambiguous behavior is verified via a minimal runnable demo; **never run `git commit` without explicit user confirmation**.

### 2. Eighteen Specialized Core Skills (`.agents/skills/`)

| Skill Directory | Focus Tier | Sources & Tooling | Key Assets & Capabilities |
| :--- | :---: | :--- | :--- |
| **[`code-design`](./.agents/skills/code-design/)** | **Meso**<br/>Module Boundaries | Component Principles / SOLID / DbC / `pstack/architect` | - Buy-vs-Build OSS tradeoffs, **pre-code 2-shape sketch** (single state owner, one path, minimal caller surface)<br>- CMake `PUBLIC`/`PRIVATE` isolation, thin ISP/DbC contracts; [`check_include_dag.py`](./.agents/skills/code-design/scripts/check_include_dag.py) detects `#include` cycles and unauthorized includes |
| **[`code-review`](./.agents/skills/code-review/)** | **Micro**<br/>Code Audit | Phase 0 Pre-Flight + Manual Blind Spots | - Runs `run_check.sh` (`strict` vs `legacy`) and `check_include_dag.py` before manual reading<br>- Audits static-tool blind spots: same-mutex reentrancy, AB-BA, lock-held callbacks, `size - 1` underflow, `EINTR`/short I/O |
| **[`refactoring`](./.agents/skills/refactoring/)** | **Micro**<br/>Safe Refactoring | Martin Fowler + Clean-Break Protocol | - Characterization tests first, Two Hats separation, Baby Steps verification<br>- Zero dual-track **Clean-Break** cutover removing obsolete schemas, flags, and zombie files |
| **[`unix-philosophy`](./.agents/skills/unix-philosophy/)** | **Macro**<br/>Systems & CLI | Eric S. Raymond (*TAOUP*) | - Separation of policy/mechanism, 5-tier config precedence, `--` terminator, standard CLI options<br>- `stdout` data-only / `stderr` diagnostics / silent success, data-driven dispatch, transparent text protocols |
| **[`tech-communication`](./.agents/skills/tech-communication/)** | **Interaction**<br/>Docs & RCA | CoolShell / Stack Overflow MRE | - `SKILL.md` + 4 guides in `references/` (CoolShell sharing, README guidelines, MRE asking, troubleshooting & RCA) |
| **[`cpp-code-quality`](./.agents/skills/cpp-code-quality/)** | **Tooling**<br/>Static Gates | Google Style / LLVM / ast-grep / Gitleaks / Lefthook | - [`env_check.sh`](./.agents/skills/cpp-code-quality/scripts/env_check.sh), [`init_config.sh`](./.agents/skills/cpp-code-quality/scripts/init_config.sh), [`run_check.sh`](./.agents/skills/cpp-code-quality/scripts/run_check.sh) (`strict`/`legacy`, `diff`/`all`)<br>- Ships `.clang-tidy`, `.clang-format`, 14 C++ `ast-grep` rules, Gitleaks secret/privacy configs, and Lefthook |
| **[`systems-data-design`](./.agents/skills/systems-data-design/)** | **Systems**<br/>Memory & WAL | Williams / Gregg / OSTEP / OSDI '14 | - 8-4-2-1 packing, `alignas(64)`, ownership DAG, OSDI '14 4-step atomic write & WAL framing<br>- 4 compiled C++17 examples: `strong_type.hpp`, `result_and_typestate.hpp`, `scope_guard.hpp`, `crash_safe_writer.hpp` |
| **[`sql-craft`](./.agents/skills/sql-craft/)** | **Storage**<br/>SQL & Indexing | Markus Winand / Bill Karwin | - `DECIMAL(18, 4)` currency, bans Jaywalking/EAV/polymorphic associations, Closure Tables, `NOT EXISTS`<br>- B-Tree equality-first indexing, covering scans, and tuple/bounded Keyset pagination |
| **[`skill-craft`](./.agents/skills/skill-craft/)** | **Meta**<br/>Agent Skills | Anthropic Skill Best Practices | - Bilingual dual-anchor frontmatter, token economy, single-layer disclosure, 5-tier Slop-to-Rule ratchet & clean template |
| **[`effective-cpp`](./.agents/skills/effective-cpp/)** | **Modern C++**<br/>Design & Idioms | Scott Meyers Trilogy<br/>*More C++ Idioms* | - **Consolidated with former `cpp-idioms`**: RAII/Pimpl/Move semantics, `noexcept`, init-captures, Rule of Zero vs Copy-and-Swap, SIOF<br>- NVI, `clone()`, Attorney-Client, CRTP (`[[no_unique_address]]`/hidden friends), Type Erasure (6 verified C++17/20 examples) |
| **[`cpp-concurrency`](./.agents/skills/cpp-concurrency/)** | **Concurrency**<br/>Threads & Lock-Free | Anthony Williams (*CCIA 2nd Ed*) | - `jthread`/RAII guards, constructor partial-fail guards, `std::ref` arg safety, `scoped_lock` & lock hierarchies<br>- Memory orderings (`seq_cst`/`acq_rel`/`relaxed`), CAS ABA protection, `is_always_lock_free`, 3 TSan-verified examples |
| **[`muduo-cpp17`](./.agents/skills/muduo-cpp17/)** | **Servers**<br/>Reactor & Linux | Shuo Chen (*muduo*) | - One Loop Per Thread, out-of-lock `pendingFunctors_` `swap()`, deferred connection destruction, double-buffered async logs<br>- `shared_ptr` CoW `use_count==1` + `weak_ptr` race trap, `makeWeakCallback`, link-time `SocketsOps` mocks<br>- Linux runtime rules: no runtime `fork()`, `pthread_sigmask`+`signalfd`, TLS `SYS_gettid`, no global `::operator new()` |
| **[`secure-cpp`](./.agents/skills/secure-cpp/)** | **Security**<br/>Auditing & CFI | Seacord / SEI CERT / SDL / OpenSSF | - Scanner blind spots: bounded `scanf`, `snprintf`/`strtol` validation, `memcpy` null UB, `realloc` leak, `std::vformat`<br>- Signed overflow UB elimination, `openat`+`O_NOFOLLOW`+`fstat` anti-TOCTOU, `!rel.empty() && *rel.begin() != ".."` traversal guard<br>- OpenSSF release hardening flags, CFI options, hardened stdlib defines, and 4-step `[Severity] (CWE/CERT)` audit output |
| **[`cpp-testing`](./.agents/skills/cpp-testing/)** | **Testing**<br/>Test Harness | GTest / GMock / RapidCheck / Sanitizers | - Offline-first [`CMakeLists.txt.template`](./.agents/skills/cpp-testing/examples/CMakeLists.txt.template) (isolated `build-asan` / `build-tsan` / coverage builds)<br>- Contract-first AAA tests, no `friend` backdoors, RapidCheck/libFuzzer/fault injection, total $\ge 80\%$ & Diff $\ge 85\%$ coverage |
| **[`software-requirements`](./.agents/skills/software-requirements/)** | **Requirements**<br/>Specs & Priority | Karl Wiegers (3rd Ed & Essentials) | - SIBV, BR/UR/FR, Rules Catalog, `The system shall`, Planguage quantification, RTM & CCB impact analysis<br>- 3 templates + scripts: [`lint_requirements.py`](./.agents/skills/software-requirements/scripts/lint_requirements.py) and [`calc_priority.py`](./.agents/skills/software-requirements/scripts/calc_priority.py) |
| **[`cpp-verification-playbook`](./.agents/skills/cpp-verification-playbook/)** | **Orchestration**<br/>4-Gate & Pruning | Poteto Trust Pyramid | - T0/T1/T2 complexity triage, 4-Gate Playbook, [`verifier_dispatch_templates.md`](./.agents/skills/cpp-verification-playbook/references/verifier_dispatch_templates.md)<br>- Unified [`verify_gate.sh`](./.agents/skills/cpp-verification-playbook/scripts/verify_gate.sh) orchestrating DAG + 4 static gates + ASan CTest + fail-closed TSan loops + Evidence Bundle |
| **[`benchmark-checklist`](./.agents/skills/benchmark-checklist/)** | **Performance**<br/>Benchmark Vetting | `cursor/plugins/pstack` (`@poteto`, MIT) | - 7-question performance vetting before claiming speedups: `strace`/`callgrind`/`perf` limiter profiling, symmetric Release & `reserve()` tuning<br>- Hardware & Amdahl limits math, error counts, anti-DCE verification (`objdump -d`), `>= 5` alternating A/B runs, and E2E relevance share |
| **[`correct`](./.agents/skills/correct/)** | **Evolution**<br/>Mistake Ratchet | `cursor/plugins/pstack` (`@poteto`, MIT) | - Mines recurring mistake classes (>= 2x) from git history, reverts, and comments; locks fixes at the highest level (single source of truth -> strong types -> lint naming exact replacement -> behavior tests -> `Rule \| Enforced by` table)<br>- Requires proving new checks fail against real historical commits and pruning enforced prose rules |

### 3. Upstream Utility Skills (`.agents/skills/`)

Three general-purpose utilities mirrored from Anthropic's official repository [**anthropics/skills**](https://github.com/anthropics/skills.git) (exempted under `UPSTREAM_SKILLS` in [lint_repo.py](./scripts/lint_repo.py) and excluded from `package_agensi.sh` distribution):

| Skill Directory | Focus Tier | Upstream Source | Key Capabilities |
| :--- | :---: | :--- | :--- |
| **[`frontend-design`](./.agents/skills/frontend-design/)** | **Frontend UI** | Anthropic Official Skills | Distinctive aesthetic direction, typography scale, responsive layout, and anti-template heuristics. |
| **[`pdf`](./.agents/skills/pdf/)** | **PDF Tooling** | Anthropic Official / PyMuPDF | PDF form inspection, fillable field injection, bounding-box checks, and image rendering scripts. |
| **[`docx`](./.agents/skills/docx/)** | **Word Tooling** | Anthropic Official / `docx` / OOXML | Word creation gotchas (DXA widths, `ShadingType.CLEAR`, `PositionalTab`) plus comment and track-changes scripts. |

---

## 4. Quick Start & Trigger Prompts Reference

Mount this repository in any Agent-capable IDE or CLI (such as Google Antigravity). Skills activate automatically from context; the table below lists **trigger conditions and ready-to-use prompts** for every skill:

| Skill | When It Triggers (Keywords / Scope) | Example Trigger Prompt |
| :--- | :--- | :--- |
| **`code-design`** | Designing modules, package boundaries (CCP/CRP/ADP), interface contracts, buy-vs-build | `Design a multi-tenant auth module: compare OSS libraries (buy-vs-build), split include/src CMake targets, and verify DAG via check_include_dag.py.` |
| **`code-review`** | Reviewing code diffs, diagnosing logic/concurrency/bounds defects or architectural debt | `Review this payment callback PR: run strict diff checks first, then audit lock reentrancy, UAF, and short-read boundaries.` |
| **`refactoring`** | Behavior-preserving refactoring, cutting complexity, removing code smells, retiring legacy protocols | `Build characterization tests for this nested pricing logic before baby-step refactoring; retire the legacy shm channel via Clean-Break.` |
| **`unix-philosophy`** | System architecture, CLI tools, IPC/textual protocols, policy-vs-mechanism separation | `Design a Unix-style log filter CLI: separate stdout data from stderr diagnostics, honor -- terminator, and use 5-tier config precedence.` |
| **`tech-communication`** | RFC proposals, tech talks, READMEs, Minimal Reproducible Examples (MRE), 5-Whys RCA | `Turn this deadlock incident into a blameless RCA post-mortem (with 5-Whys and guardrails), or distill a Stack Overflow MRE issue.` |
| **`cpp-code-quality`** | C++ formatting, clang-tidy/ast-grep checks, toolchain pre-flight, diff-only legacy scans | `On this legacy C++ repo, run env_check.sh first and lint/format only my modified git diff lines without touching old code.` |
| **`systems-data-design`** | Struct packing, false sharing, typestates, concurrency ownership, crash-safe file persistence | `Eliminate false sharing on this hot metrics struct, enforce state transitions via Typestate, and persist config using OSDI 14 atomic write.` |
| **`sql-craft`** | Relational schema design, B-Tree composite indexes, keyset pagination, SQL antipattern refactoring | `Refactor comma-separated tags and EAV tables, tune B-Tree column ordering (equality first) for covering scans, and switch OFFSET to Keyset pagination.` |
| **`skill-craft`** | Authoring new skills, optimizing frontmatter triggers, pruning redundant skill prose | `Author a compact Kubernetes troubleshooting skill using skill-craft: push enforceable checks to scripts/lints and stay within context budget.` |
| **`effective-cpp`** | Modern C++ classes, RAII/Pimpl, move/forwarding, NVI, CRTP, Type Erasure, Attorney-Client | `Modernize this C++98 class: switch to unique_ptr + out-line Pimpl, noexcept moves, NVI contract hooks, and Attorney-Client proxy access.` |
| **`cpp-concurrency`** | `jthread`/RAII, lock hierarchies, `memory_order`, lock-free/ABA, Work-Stealing, TSan | `Design a dummy-node fine-grained concurrent queue and Work-Stealing pool, fix atomic memory order races, and verify under TSan.` |
| **`muduo-cpp17`** | C++17 servers/networking, One Loop Per Thread, Object-Based callbacks, `weak_ptr`, CoW | `Write a muduo-style Reactor service: assertInLoopThread, swap pendingFunctors out of lock, use makeWeakCallback, and avoid runtime fork().` |
| **`secure-cpp`** | Untrusted inputs, unsafe C APIs, integer/buffer/format/TOCTOU flaws, compiler hardening | `Audit this packet & path parser for integer overflow/UAF/TOCTOU (use openat + weakly_canonical traversal check) and output OpenSSF compiler flags.` |
| **`cpp-testing`** | GTest/GMock harnesses, AAA boundary tests, RapidCheck/fault injection, ASan/TSan/coverage | `Set up offline-first GTest + GMock via cpp-testing, write AAA boundary matrices for money transfer, and enforce ASan/UBSan + coverage gates.` |
| **`software-requirements`** | SIBV framing, Vision/SRS specs, Use Cases/BDD, ambiguity linting, Planguage, RTM/CCB | `Frame the problem with SIBV, author active-voice SRS requirements with Planguage metrics, run lint_requirements.py and calc_priority.py.` |
| **`cpp-verification-playbook`** | End-to-end C++17 PR delivery, blind Verifier pass, Evidence Bundle, codebase pruning | `Deliver this multi-module C++17 feature using cpp-verification-playbook: failing contract tests first, verify_gate.sh, then blind Verifier review.` |
| **`benchmark-checklist`** | Running/reviewing C++ or systems benchmarks, comparing implementations, reporting speedups | `Vet this C++ micro-benchmark via benchmark-checklist: fix -O0/DCE, verify reserve() tuning and limits, run interleaved A/B trials, and report E2E share.` |
| **`correct`** | Recurring agent mistakes, repeated reverts/review fixes, turning prose rules into code/lints | `Run correct on recent commits and reverts: unify split sources into one, enforce IDs with types or replacement-naming lints, and prove checks fail on past bugs.` |

- **Repository Gates & Maintainer Self-Test**:
  ```bash
  # Unified C++17 verification gate + ASan/TSan + Evidence Bundle
  ./.agents/skills/cpp-verification-playbook/scripts/verify_gate.sh --mode=all --tsan-repeat=3
  # Root budget, skill schema, Markdown links, and 41-assertion self-test
  python3 scripts/lint_repo.py --check-budget && bash scripts/self_test.sh
  ```
- **Upstream Utility Skills**: Mention **distinctive Web UI/UX** (`frontend-design`), **`.pdf` forms/extraction** (`pdf`), or **`.docx` creation/comments** (`docx`) to activate them directly.

---

## 5. Directory Layout

```text
code-craft/
├── .agents/                               # AI Agent rules & skills core repository
│   ├── rules/
│   │   └── coding-standards.md            # Always-on baseline rules (<= 1,500 B: KISS/DAG/Fail-Fast/hard gates)
│   └── skills/
│       ├── code-design/                   # Module boundaries, Buy-vs-Build & check_include_dag.py
│       ├── code-review/                   # Phase 0 pre-flight & lock/bounds blind-spot audit
│       ├── refactoring/                   # Characterization-tested refactoring & Clean-Break protocol
│       ├── unix-philosophy/               # Mechanism/policy separation, pipelines & CLI standards
│       ├── tech-communication/            # RFC/Talk/MRE/RCA guides & references/ templates
│       ├── cpp-code-quality/              # run_check.sh, init_config.sh, env_check.sh, ast-grep & tidy rules
│       ├── systems-data-design/           # Memory packing & StrongType/Typestate/ScopeGuard/CrashSafeWriter examples
│       ├── sql-craft/                     # B-Tree index order, Keyset pagination & Closure Tables
│       ├── skill-craft/                   # Bilingual dual-anchor metadata, token budget & Slop-to-Rule template
│       ├── effective-cpp/                 # [Consolidated w/ cpp-idioms] Meyers Trilogy + More C++ Idioms + 6 examples
│       ├── cpp-concurrency/               # C++ memory model, locks/lock-free & 3 TSan-verified examples
│       ├── muduo-cpp17/                   # One Loop Per Thread, CoW traps, WeakCallback & Linux multithread rules
│       ├── secure-cpp/                    # CERT/SDL/OpenSSF security coding, TOCTOU, traversal guard & CFI
│       ├── cpp-testing/                   # Offline-first CMakeLists.txt.template, GMock, Sanitizers & coverage gates
│       ├── software-requirements/         # Templates (examples/) + lint_requirements.py / calc_priority.py (scripts/)
│       ├── cpp-verification-playbook/     # 4-Gate playbook, verify_gate.sh & blind Verifier templates
│       ├── benchmark-checklist/           # [From pstack] 7-question perf vetting (anti-DCE/tuning/limits/A-B)
│       ├── correct/                       # [From pstack] Git-history mistake mining & architecture/type/lint ratchet
│       ├── docx/                          # [Upstream: anthropics/skills] Word creation & OOXML scripts
│       ├── frontend-design/               # [Upstream: anthropics/skills] Distinctive Web UI/UX guide
│       └── pdf/                           # [Upstream: anthropics/skills] PDF extraction, forms & bbox scripts
│
├── scripts/                               # Repo-level verification, regression & packaging tooling
│   ├── lint_repo.py                       # Root rule byte budget, skill schema & Markdown link checker
│   ├── self_test.sh                       # 41-assertion end-to-end verification suite
│   └── package_agensi.sh                  # Distribution packager (strips large ebooks & upstream utilities)
│
├── demo/                                  # 5-stage end-to-end reference project (Requirements -> Refactoring)
├── resources/                             # Raw literature & reference books (effective-cpp, more-cpp-idioms, secure-cpp, etc.)
├── .clang-format                          # Google Style baseline + right pointer alignment + 120-col limit
├── .clang-format-ignore                   # Auto-exclusions for formatting
├── .clang-tidy                            # High-signal C++17 static analysis ruleset (with WarningsAsErrors)
├── lefthook.yml                           # Git pre-commit hook (format/AST/gitleaks/repo-skill-lint)
├── README.md                              # Chinese Documentation
└── README_EN.md                           # English Documentation
```

---

## 6. Design Trade-offs

1. **Why Push Rules Into Linters & Tests Before Writing Prose?**
   * *Trade-off*: Textbook summaries bloat context windows without reliably enforcing constraints; compiler flags, `.clang-tidy`, `ast-grep` YAML, `gitleaks` TOML, and verification scripts give deterministic failure signals.
   * *Decision*: Apply the **Slop-to-Rule Ratchet** — enforce what can be checked mechanically, compress prose to irreducible engineering judgment and verified templates, and guard everything with `lint_repo.py --check-budget` and `self_test.sh`.
2. **Why Keep 18 Focused Skills Yet Merge `effective-cpp` + `cpp-idioms`?**
   * *Trade-off*: Keeping orthogonal specialties separate prevents rule cross-contamination (e.g., `cpp-concurrency`'s custom lock-free primitives would contradict `muduo-cpp17`'s thread-confinement model). However, splitting modern C++ class mechanics from classic design idioms fragmented closely coupled design choices.
   * *Decision*: Consolidate `cpp-idioms` into `effective-cpp` while keeping the remaining domain boundaries sharp and isolated.

---

## 7. How to Extend the Knowledge Base

1. **Archive Raw Sources**: Place reference books, RFCs, or papers under `resources/<topic>/`;
2. **Automate First**: Convert recurring mechanical failure modes into `.clang-tidy` checks, `ast-grep` YAML rules, or script assertions before adding prose;
3. **Author Compact Skills**: Follow `skill-craft` to write a concise bilingual `SKILL.md` (`~1.5–6 KB`, `<= 140` lines), reserving single-layer `examples/` or `references/` for non-trivial schemas/templates;
4. **Verify With Repo Gates**:
   ```bash
   python3 scripts/lint_repo.py --check-budget
   bash scripts/self_test.sh
   ```

---

## 8. Acknowledgements & Seminal Works

Code-Craft stands upon the shoulders of giants:
* **Martin Fowler** — *Refactoring: Improving the Design of Existing Code*
* **Eric S. Raymond** — *The Art of UNIX Programming*
* **Robert C. Martin (Uncle Bob)** — *Agile Software Development: Principles, Patterns, and Practices*
* **Scott Meyers** — *Effective C++*, *More Effective C++*, *Effective Modern C++* & **Wikibooks** — *More C++ Idioms*
* **Anthony Williams** — *C++ Concurrency in Action* (2nd Edition)
* **Shuo Chen** — *Linux Multithreaded Server Programming: Using the muduo C++ Network Library*
* **Robert C. Seacord** — *Secure Coding in C and C++* (2nd Edition), SEI CERT & OpenSSF Hardening Guidelines
* **Brendan Gregg** — *Systems Performance*, **OSTEP** & **OSDI '14** Crash-Consistency Research
* **Markus Winand** & **Bill Karwin** — *SQL Performance Explained* & *SQL Antipatterns*
* **Karl Wiegers & Joy Beatty** — *Software Requirements* (3rd Edition) & *Software Requirements Essentials*
* **Lauren Tan (@poteto)** — *All Code Is Slop*, Verification-Driven Development & [`cursor/plugins/pstack`](https://github.com/cursor/plugins/tree/main/pstack) (`benchmark-checklist`, `architect` & `correct` origin, MIT)
* **Anthropic Agent Skills Community** — [anthropics/skills](https://github.com/anthropics/skills.git) (`frontend-design`, `pdf`, `docx`)
* **Hao Chen (CoolShell)** & **Stack Overflow** — Technical sharing frameworks & Minimal Reproducible Examples (MRE)

---
*MIT License © 2026 lilucpp. Built with discipline, precision, and passion.*
