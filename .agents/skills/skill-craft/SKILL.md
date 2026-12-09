---
name: skill-craft
description: >-
  Designs, authors, evaluates, and refactors Agent Skills following Anthropic and Antigravity official best practices.
  Use when creating new skills, authoring SKILL.md files, optimizing metadata descriptions, designing reference structures, or auditing skill quality.
  基于官方最佳实践的 Agent Skill 架构设计、编写、审查与重构技能。
  当用户要求创建新技能、编写/生成 SKILL.md、优化技能元数据描述、设计渐进式披露目录结构、或审查现有技能规范度时触发。包含“主动设计”与“体检重构”双重引擎。
---

# Agent Skill Authoring & Quality Gate

1. **Metadata Formula (Always Preloaded)**:
   - `name`: `^[a-z0-9-]+$`, `<= 64` chars.
   - `description`: `<= 1024` chars, strictly third-person, using the **Bilingual Dual-Anchor** structure (with negative disambiguation when overlapping other skills):
     `<English capability summary>. Use when <triggers>. <中文能力摘要>。当用户要求<中文触发场景>时触发。`
2. **Context Economy & Structure**:
   - Assume a frontier model: omit textbook explanations, Mermaid diagrams, and common-sense background. Keep `SKILL.md` concise (`~1.5–3 KB` hard constraints/workflows).
   - Use `references/` **only** for concise structured templates/schemas that agents actually open on demand (single-layer links only from `SKILL.md`, zero nested links inside `references/`).
   - Package fragile/order-sensitive workflows as deterministic `scripts/` (`set -euo pipefail`), locking exact CLI invocations; use forward slashes (`/`) everywhere.
3. **Slop-to-Rule Ratchet (Before Adding Prose)**:
   - Enforce recurring failure modes mechanically instead of bloating Always-On rules or skill docs, in priority order:
     1. Compiler & types (`-Werror`, `[[nodiscard]]`, `StrongType`, Typestate);
     2. Static AST checks (`.clang-tidy` `WarningsAsErrors`, `clang-query`);
     3. Declarative structural/privacy rules (`ast-grep` YAML, `gitleaks` TOML, `check_include_dag.py` — never ad-hoc Python regex C++ lexers);
     4. Automated tests / sanitizers (`ASan`/`UBSan`/`TSan`);
     5. Minimal Markdown instructions only for irreducible judgment calls.
4. **Verification Gate**:
   - Run `python3 scripts/lint_repo.py [--check-budget]` to enforce frontmatter, third-person, broken links, single-layer references, and root budget.
   - Test with Happy Path, Edge Case, and Stress scenarios; run isolated 3-replicate ablation (`A vs B vs C`) before shipping multi-KB reference docs.
   - Use [`examples/minimal_skill_template/SKILL.md`](./examples/minimal_skill_template/SKILL.md) as the clean starting skeleton.
