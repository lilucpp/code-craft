---
name: correct
description: >-
  Finds mistake classes that agents repeat in a repository and makes each one impossible by fixing at the highest level (architecture, types, lint naming the replacement, then behavior tests), proving each check fails on historical commits, and maintaining an enforced rule table.
  Use when the user corrects a recurring mistake, or when hardening a repo from git history, reverts, and workaround comments. Do not use for authoring SKILL.md files (use skill-craft) or routine bug-free cleanup (use refactoring).
  AI 纠错固化与防呆棘轮技能（适配自 cursor/plugins/pstack）。当用户纠正重复出现的错误、排查 git 历史反复踩坑与 revert、或需要把手工约束升级为单一真相源/强类型/带修复指引的 Lint 门禁时触发（编写 Skill 请用 skill-craft，常规重构请用 refactoring）。
---

# Correct

*(Adapted from `cursor/plugins/pstack` by Lauren Tan / `@poteto`, MIT License.)*

The operator keeps correcting agents in this repo for the same mistakes. Change the repo so the next agent cannot repeat them.

Assume every contributor is an agent that sees only the files it opened, copies the nearest example, and takes the shortest path that compiles. Design the repo so a change that looks right from one file is right for the whole repo.

## 1. Find the mistake classes

Read recent commits, reverts, review comments, agent instruction files (`AGENTS.md`, `.agents/rules/`), and comments that explain workarounds. Group the mistakes into classes; a class counts once it has happened twice.

## 2. Fix each class at the highest level that works

1. **Eliminate it with architecture**: Give each piece of state one owner and each task one supported way. Hide internals so the wrong `#include` or import fails. Replace hand-synced lists (e.g., enum + name table) with one source of truth, and delete legacy paths or dead examples an agent would copy.
2. **Enforce it with types or a replacement-naming lint**: Make invalid states or argument swaps unrepresentable (`explicit` strong types, typestates) so bad code fails compilation. If bad code still compiles, add a lint or CI check whose error message names the exact file, type, or function to use instead. If a legacy pattern is already common, fail on newly added occurrences.
3. **Test the behavior**: Fix or delete any test that still passes when the behavior breaks (e.g., symmetric dummy inputs masking swapped arguments) or fails when only internals change.
4. **Write docs or agent rules last**: Keep prose only for genuine judgment calls — nothing fails mechanically when an agent skips prose.

## 3. Fix and prove

Fix the most frequent classes cleanly, and prove each new check fails against a real historical mistake (e.g., replayed pattern or `git archive` snapshot in an isolated temporary directory/worktree, leaving zero dirty files in the working tree) using the same command run locally and in CI. Exceptions belong on the offending line with a reason, an expiry date, and human approval.

## 4. Keep the rule table

Maintain a compact `Rule | Enforced by` table in the repo's agent instruction file (`AGENTS.md` or `.agents/rules/`, strictly respecting any root byte budget). When the operator corrects you, fix the mistake and update the table; if a rule was already documented without enforcement, that is a repeat — escalate it to architecture, types, or lint in the same change, and drop rules once compiler, type, or lint checks make the mistake impossible.

## Reply format

For each mistake class, report: its git/code evidence, the enforcement level chosen, why a higher level did or did not suffice, and the empirical check failure on a past mistake.
