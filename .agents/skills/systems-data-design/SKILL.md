---
name: systems-data-design
description: >-
  Designs system-level memory layout, zero-cost strong types, typestates, concurrency ownership, and crash-consistent persistence based on Williams, Gregg, OSTEP, and OSDI 14.
  Use when designing data structures, optimizing cache line false sharing, typestate transitions, concurrency ownership, or atomic file persistence.
  系统级物理内存数据排布、零成本强类型、并发状态流转与进程内崩溃一致性设计技能。
  当用户要求设计数据结构、优化内存排布/Cache/伪共享、设计状态流转机制、解决并发竞态/所有权、或实现单机文件/WAL崩溃安全落盘时触发。包含“主动编码设计”与“代码诊断优化”双重引擎。
---

# Systems Data & State Design

1. **Paved Road C++17 Primitives** (copy/vendor into `include/core/` on new C++17 modules rather than hand-rolling raw `int`/bool errors):
   - [`examples/strong_type.hpp`](./examples/strong_type.hpp) (replace bare scalar IDs/offsets/units; enforced with `bugprone-easily-swappable-parameters`)
   - [`examples/result_and_typestate.hpp`](./examples/result_and_typestate.hpp) (compile-time lifecycle state transitions + `Result<T, E>`)
   - [`examples/scope_guard.hpp`](./examples/scope_guard.hpp) & [`examples/crash_safe_writer.hpp`](./examples/crash_safe_writer.hpp)
2. **Memory Packing, Cache & Allocation**:
   - On **hot or array-dense structs**, order fields descending by size (**`8 -> 4 -> 2 -> 1` bytes**) to eliminate padding (checked via `clang-analyzer-optin.performance.Padding`); keep cold config structs grouped semantically.
   - Isolate cross-core hot write variables (e.g., SPSC `head_`/`tail_`, per-worker counters) with `alignas(64)`.
   - Avoid hot-path `malloc`/`new`; prefer Bump/Arena allocators (request lifetime) or intrusive Free-List Pools (fixed-size churn).
3. **Ownership DAG & Lock-Free Sync**:
   - Enforce a strict **ownership DAG** (`unique_ptr`/value owners + raw `T*`/`const T&`/`std::string_view` observers); avoid `shared_ptr` copies on hot paths (atomic refcount bus contention).
   - Prefer Thread-Confined / SPSC topologies over coarse shared locks; pair `std::memory_order_release` (publish) with `acquire` (consume) when replacing locks.
4. **Crash Consistency & WAL**:
   - Never overwrite state files in place; use **Write-Temp -> `fdatasync` -> `rename` -> Parent-Dir `fsync`** (`crash_safe_writer.hpp`).
   - Frame WAL records with Magic + monotonic LSN + length + CRC32 checksum; stop replay and truncate torn tails on checksum mismatch.
5. **Diagnostic Output**: When optimizing existing code, report concrete `sizeof(T)` / 64B cache-line capacity before vs. after, cache bouncing risks, or missing `fdatasync`/dir-`fsync` durability gaps.
