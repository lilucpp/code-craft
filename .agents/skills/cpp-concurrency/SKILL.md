---
name: cpp-concurrency
description: >-
  Architects multithreaded systems, designs concurrent data structures, and debugs races and deadlocks based on Anthony Williams' C++ Concurrency in Action (2nd Edition).
  Use when managing threads (jthread/RAII), synchronizing operations (condition variables, futures/promises), fine-tuning atomic memory orderings (acquire-release, relaxed), designing lock-based or lock-free data structures, or debugging race conditions.
  基于 Anthony Williams 权威经典《C++ Concurrency in Action》(第2版) 的现代 C++ 并发编程与多线程架构专家技能。
  当用户要求编写多线程并发代码、设计线程安全数据结构（细粒度锁队列/哈希表）、排查死锁与数据竞态、优化原子操作与内存模型（Acquire-Release/Relaxed）、实现无锁编程（CAS/ABA防御/Hazard Pointer）、构建工作窃取线程池（Work Stealing）、或使用 TSAN 进行并发排障时触发。包含“主动并发架构”与“竞态/死锁诊断”双重引擎。
---

# Modern C++ Concurrency & Multithreading Guardrails

*(Mechanical rules — banning `std::thread::detach()`, bare `condition_variable::wait()`, `std::recursive_mutex`, `concurrency-mt-unsafe` C APIs, and `std::bind` — are enforced automatically by `cpp-code-quality/scripts/run_check.sh`.)*

1. **Thread Lifecycle & Argument Passing**:
   - Use C++20 `std::jthread` or an RAII `joining_thread` guard so no `std::thread` destructs while `joinable()`.
   - When spawning worker threads inside a constructor, guard partial failures (`try/catch` setting stop flags before `jthread` joins) so the ctor cannot hang on exception.
   - Guard against argument decay: wrap mutable references in `std::ref(x)` and eagerly copy local C buffers (`std::string(buf)`); size CPU pools via `std::thread::hardware_concurrency()` (fallback `2`).
2. **Mutexes, Deadlock Prevention & Async**:
   - Lock multiple mutexes via `std::scoped_lock` (`if (&lhs == &rhs) return;` for self-ops); enforce lock hierarchy ordering across subsystems and never invoke callbacks or blocking I/O while holding locks.
   - Prefer `std::shared_mutex` + `shared_lock` for read-heavy maps, and `std::call_once` / Meyers function-local statics over broken DCLP.
   - Always bind `std::async(std::launch::async, ...)` futures to named variables (unnamed temporary futures block in `~future()`).
3. **Memory Ordering & Lock-Free Discipline**:
   - Prototype with `std::memory_order_seq_cst`; relax to `acquire`/`release` (or `acq_rel` on bidirectional ref-release) on proven paths; use `relaxed` strictly for dependency-free counters.
   - Use `compare_exchange_weak` inside loops (`strong` outside). Never `delete` lock-free nodes without Hazard Pointers or Split Reference Counting (`acq_rel`), and guard CAS against **ABA**.
   - Check `std::atomic<T>::is_always_lock_free`: on GCC x86-64, 16-byte structs fall back to `libatomic` spinlocks (`is_lock_free() == false`); prefer single-word tagged pointers or Hazard Pointers for true hardware lock-freedom.
   - Never lock, allocate, or touch `thread_local` under `std::execution::par_unseq`; avoid `top()`+`pop()` TOCTOU races (`T&`, `shared_ptr<T>`, or nothrow move).
4. **Verified Examples & TSAN Gate**:
   - [`examples/thread_safe_queue.hpp`](./examples/thread_safe_queue.hpp) (C++17 dual-lock dummy-node queue)
   - [`examples/lock_free_stack.hpp`](./examples/lock_free_stack.hpp) (C++17 split-refcount stack, requires `-latomic`)
   - [`examples/work_stealing_thread_pool.hpp`](./examples/work_stealing_thread_pool.hpp) (`std::jthread` pool, `--std=c++20`)
   - Verify concurrent code with ThreadSanitizer (`-fsanitize=thread -g -O1`) or `verify_gate.sh` repeat stress runs.
