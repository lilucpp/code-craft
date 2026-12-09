---
name: cpp-idioms
description: >-
  Architects, models, and optimizes C++ software using 75+ classic design idioms from More C++ Idioms (Wikibooks).
  Use when applying patterns like NVI, CRTP, Type Erasure, Copy-and-Swap, Scope Guard, Attorney-Client, EBO, or Construct-On-First-Use.
  基于 Wikibooks《More C++ Idioms》75+ 经典设计模式与惯用手法的 C++ 架构进阶与代码建模技能。
  当用户要求应用 C++ 惯用法、设计类接口模式、消除虚函数开销（CRTP）、实现类型擦除（Type Erasure）、保护封装（Attorney-Client）、实现异常安全赋值（Copy-and-Swap）或排查初始化顺序死锁时触发。包含“主动设计”与“模式诊断”双重引擎。
---

# C++ Design Idioms & Architecture Selection

1. **Encapsulation & Interface Contracts**:
   - **NVI (Non-Virtual Interface)**: Expose public non-virtual methods that enforce preconditions, locks, and auditing around `private`/`protected` virtual customization hooks (`~Base()` stays `public virtual`).
   - **Attorney-Client**: Never grant broad `friend class Target;`; mediate via an `Attorney` proxy exposing only approved private helpers ([`examples/nvi_and_attorney_client.hpp`](./examples/nvi_and_attorney_client.hpp)).
2. **Zero-Cost Static Polymorphism & Layout**:
   - **CRTP**: Use `Derived : Base<Derived>` only on hot paths where concrete types are known at compile time and vtable indirection blocks inlining; declare `protected ~Base() = default;` to prevent slicing (`delete base_ptr`).
   - **Empty Members & ADL**: Use `[[no_unique_address]]` in C++20 (or private-inheritance EBO in C++17) for stateless policies/allocators; define template operators as inline **hidden friends** for ADL-only lookup ([`examples/crtp_static_interface.hpp`](./examples/crtp_static_interface.hpp), requires `--std=c++20`).
3. **Non-Intrusive Runtime Value Polymorphism**:
   - **Type Erasure**: Wrap unrelated types behind a non-templated value handle holding `unique_ptr<Concept>` + templated `Model<T>` + virtual `clone()`, constraining the forwarding constructor (`requires` in C++20 or `std::enable_if_t` in C++17) so it never hijacks copy/move ([`examples/type_erasure_holder.hpp`](./examples/type_erasure_holder.hpp), requires `--std=c++20`). Add SBO if small-object heap allocs dominate.
4. **Exception Safety & Initialization Order**:
   - Prefer **Rule of Zero** (`unique_ptr` / STL value members); apply **Copy-and-Swap** (`operator=(T)` + `noexcept` hidden `friend swap`) only on classes managing raw handles manually (Rule of Five).
   - **Construct On First Use (SIOF)**: Eliminate cross-TU global initialization order bugs with function-local statics (Meyers singleton).
   - Reuse [`scope_guard.hpp`](../systems-data-design/examples/scope_guard.hpp) for scope rollback and [`cloneable_virtual_copy.hpp`](../effective-cpp/examples/cloneable_virtual_copy.hpp) for OOP virtual copying.
