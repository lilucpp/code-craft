---
name: effective-cpp
description: >-
  Guides modern C++ idiomatic engineering, RAII, resource management, type deduction, move semantics, and class hierarchy design based on Scott Meyers' Effective C++, More Effective C++, and Effective Modern C++.
  Use when writing modern C++ code, designing classes, managing resources with smart pointers, optimizing move semantics/perfect forwarding, diagnosing concurrency bugs, or migrating legacy C++98/03 to C++11/14/17/20.
  基于 Scott Meyers 经典三部曲《Effective C++》(55条)、《More Effective C++》(35条)与《Effective Modern C++》(42条)共132条圣经的现代 C++ 专家技能。
  当用户要求编写现代 C++ 代码、进行类与继承体系设计、使用智能指针管理资源、优化移动语义与完美转发、排查并发线程安全、或对老旧 C++ 代码进行现代化重构升版时触发。包含“主动设计”与“诊断升版”双重引擎。
---

# Modern Effective C++ Guardrails

*(Mechanical checks — `nullptr`, `using`, `override`, `explicit`, virtual dtor, virtual-in-ctor/dtor, catch-by-ref, `avoid-bind`, `std::thread::detach`, no `&&`/`||` overload — are enforced automatically by `cpp-code-quality/scripts/run_check.sh`.)*

1. **Ownership, Pimpl & Polymorphic Clone**:
   - Guard raw handles with RAII (`std::unique_ptr`, or [`scope_guard.hpp`](../systems-data-design/examples/scope_guard.hpp)) so partial constructor throws never leak; avoid `std::make_shared` when large objects are outlived by long-lived `weak_ptr`s (control block pins allocation) or need custom deleters.
   - **Pimpl**: Declare `~T()` and move operations in the header only, and define them (`= default`) in `.cpp` after `Impl` is complete ([`examples/modern_pimpl_idiom.hpp`](./examples/modern_pimpl_idiom.hpp), [`.cpp`](./examples/modern_pimpl_idiom.cpp)).
   - For polymorphic copying via a base handle, return `std::unique_ptr<Base>` from `clone()` ([`examples/cloneable_virtual_copy.hpp`](./examples/cloneable_virtual_copy.hpp)).
2. **Polymorphism, Operators & Move Traps**:
   - **Never treat arrays polymorphically** (never pass `Derived[]` to `Base*`; use `std::span` / containers).
   - Mark non-throwing moves and `swap` **`noexcept`** so `std::vector` moves instead of copying on reallocation.
   - **Move/Forward pitfalls**: Never `std::move` returned local variables (breaks NRVO); never `std::move` a `const` object (silently copies); never overload unconstrained forwarding references (`T&&`) alongside copy/normal overloads (use pass-by-value, tag dispatch, or `std::enable_if_t`/Concepts).
   - Distinguish `{}` vs `()` on types with `std::initializer_list` constructors.
3. **Lambdas & Concurrency Contracts**:
   - Avoid default captures (`[&]` escaping stack lifetime; `[=]` silently capturing raw `this`) — use C++14 init-captures (`[id = id_]`).
   - Synchronize any `mutable` cache inside a `const` member (`std::atomic` / `std::mutex`).
   - Pass `std::launch::async` when concurrent execution is required (default `std::async` may defer).
