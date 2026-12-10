---
name: effective-cpp
description: >-
  Guides modern C++ class architecture, resource ownership, move semantics, and classic idioms (Scott Meyers' trilogy and More C++ Idioms).
  Use when designing C++ classes, applying RAII, Pimpl, move/perfect forwarding, NVI, CRTP, Type Erasure, Copy-and-Swap, Scope Guard, Attorney-Client, EBO, or Construct-On-First-Use, or modernizing legacy C++ code.
  融合 Scott Meyers 现代 C++ 三部曲与《More C++ Idioms》核心惯用法的现代 C++ 架构与工程专家技能。
  当用户要求编写现代 C++ 代码、设计类与继承/多态接口（NVI、CRTP、Type Erasure、Attorney-Client）、使用智能指针与 Pimpl 管理资源、落实 Rule of Zero/Copy-and-Swap 与移动完美转发、解决静态初始化顺序（SIOF）或重构老旧 C++ 代码时触发。
---

# Modern Effective C++ & Design Idioms

*(Mechanical checks — `nullptr`, `using`, `override`, `explicit`, virtual dtor, virtual-in-ctor/dtor, catch-by-ref, `avoid-bind`, `std::thread::detach`, no `&&`/`||` overload — are enforced by `cpp-code-quality/scripts/run_check.sh`.)*

1. **Ownership, Lifecycle & Pimpl**:
   - Guard raw handles with RAII (`std::unique_ptr` or [`scope_guard.hpp`](../systems-data-design/examples/scope_guard.hpp)) so partial constructor throws never leak; avoid `std::make_shared` when large allocations outlive strong refs via `weak_ptr` or require custom deleters.
   - Prefer **Rule of Zero**; apply **Copy-and-Swap** (`operator=(T)` + `noexcept` hidden `friend swap`) only on classes managing raw handles manually (Rule of Five).
   - **Construct On First Use (SIOF)**: Eliminate cross-TU static initialization order bugs with function-local statics.
   - **Pimpl**: Declare `~T()` and move operations in the header only; define them (`= default`) in `.cpp` after `Impl` is complete ([`examples/modern_pimpl_idiom.hpp`](./examples/modern_pimpl_idiom.hpp), [`.cpp`](./examples/modern_pimpl_idiom.cpp)).

2. **Encapsulation & Polymorphism Idioms**:
   - **NVI & Virtual Copy**: Use public non-virtual contracts enforcing preconditions/locks around `private`/`protected` virtual hooks (`~Base()` stays `public virtual`), or `clone()` returning `std::unique_ptr<Base>` ([`examples/cloneable_virtual_copy.hpp`](./examples/cloneable_virtual_copy.hpp)).
   - **Attorney-Client**: Never grant broad `friend class Target;`; mediate selective access via an `Attorney` proxy ([`examples/nvi_and_attorney_client.hpp`](./examples/nvi_and_attorney_client.hpp)).
   - **CRTP & Empty Members**: Use `Derived : Base<Derived>` (`protected ~Base() = default;` prevents slicing) only on hot paths where vtable indirection blocks inlining; pack stateless policies via `[[no_unique_address]]` (C++20) or private EBO (C++17), and declare template operators as inline **hidden friends** ([`examples/crtp_static_interface.hpp`](./examples/crtp_static_interface.hpp), requires `--std=c++20`).
   - **Type Erasure**: Wrap unrelated types in a value handle holding `unique_ptr<Concept>` + `Model<T>` + `clone()`, constraining the forwarding ctor (`requires` C++20 / `std::enable_if_t` C++17) against copy/move hijacking; add SBO only if heap allocs dominate ([`examples/type_erasure_holder.hpp`](./examples/type_erasure_holder.hpp), requires `--std=c++20`).
   - **No Polymorphic Arrays**: Never pass `Derived[]` as `Base*` (use containers or C++20 `std::span`).

3. **Move Semantics, Forwarding & Concurrency**:
   - Mark non-throwing moves and `swap` **`noexcept`** so `std::vector` moves on reallocation.
   - **Move/Forward pitfalls**: Never `std::move` returned locals (breaks NRVO); never `std::move` `const` objects (silently copies); never overload unconstrained `T&&` alongside copy/normal overloads (use pass-by-value, tag dispatch, or `enable_if_t`/`requires`); distinguish `{}` vs `()` on `std::initializer_list` constructors.
   - **Lambdas & Concurrency**: Avoid default captures (`[&]` escaping stack; `[=]` silently capturing raw `this`) — use init-captures (`[id = id_]`). Synchronize `mutable` caches in `const` methods (`std::atomic` / `std::mutex`), and pass `std::launch::async` when concurrent execution is required.
