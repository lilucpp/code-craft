---
name: unix-philosophy
description: >-
  Designs decoupled, composable Unix-style architectures, CLI tools, protocols, and configuration systems.
  Use when designing system architectures, building CLI utilities, defining IPC/textual protocols,
  or separating policy from mechanism.
  基于《UNIX编程艺术》与Unix哲学（解耦、KISS、拼装）的系统架构与接口设计技能。当用户要求进行系统架构设计、CLI工具开发、跨进程协议制定或配置系统设计时触发。
---

# Unix Architecture & CLI Contract

1. **Pipeline, Stream & Silence Contracts**:
   - `stdout` carries **only** machine-consumable payload (zero banners, `Done!`, `[INFO]`, or progress bars). Send logs, diagnostics, warnings, and progress exclusively to `stderr`.
   - **Fail-Fast**: Never swallow errors silently; emit full context to `stderr` and exit non-zero immediately.
   - **Stream orthogonality**: Accept abstract streams (`istream`/`ostream`/`fd`) rather than forcing file paths; treat `-` as `stdin`/`stdout` and `--` as end-of-options (`-file.txt` as a literal filename).
2. **5-Layer Configuration Precedence** (lowest -> highest override):
   `compiled defaults < /etc/<app>/ < ~/.config/<app>/ < prefixed env vars (APP_*) < CLI flags`; expose `--dump-config` / `--dry-run`.
3. **Engine-Policy Separation & Text Protocols**:
   - Keep computation engines stateless and headless-testable (CLI/Filter, Cantrip, or line-oriented `\n` / JSONL / DSV / INI protocol), decoupled from UI/policy.
   - Fold complex branching into data/dispatch tables (**Rule of Representation**) and use versioned text/standard wire formats over ad-hoc uninspectable binary blobs.
