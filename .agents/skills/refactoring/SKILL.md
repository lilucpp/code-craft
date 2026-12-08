---
name: refactoring
description: >-
  Executes safe, behavior-preserving code refactoring and Clean-Break protocol migrations.
  Use when refactoring code, eliminating code smells, reducing complexity, or retiring legacy channels.
  代码安全重构与 Clean-Break 协议迁移技能。当用户要求重构代码、降低复杂度、消除坏味道或下线旧通信通道时触发。
---

# Safe Refactoring & Clean-Break Protocol

1. **Behavior-Preserving Loop (Characterization + Two Hats + Baby Steps)**:
   - **Never refactor naked**: If tests do not exist, write and run characterization tests (capturing exact boundary/quirk behavior as-is) **before** editing production code.
   - **Two Hats**: Keep structural refactoring strictly separate from bug fixes or feature additions — preserve 100% of observable behavior (edge cases, rounding/truncation, error codes).
   - **Baby Steps**: Make one small structural transformation at a time (e.g., Guard Clauses -> Extract Helper -> Deduplicate) and run tests after each step.
2. **Protocol / Channel Migration Clean-Break SOP** (zero dual-track zombie code):
   - **Decouple tests first**: Rewrite tests asserting old internal handles/slots/temp files into contract tests on the new interface before cutover.
   - **Atomic cutover + 4-Step Decommission Audit**:
     1. **Schema/IDL**: Remove deprecated fields/messages from `.proto` / schemas (keep active wire tags unchanged and add `reserved` for retired tags).
     2. **CLI/Config**: Remove legacy flags (`--use-legacy-*`) and fallback branches; zero dual-write paths.
     3. **Physical removal**: Delete obsolete channel `.hpp`/`.cpp` files (`git rm`) and CMake targets/includes.
     4. **State/Locks**: Remove orphaned daemon locks, slot counters, and cleanup hooks.
