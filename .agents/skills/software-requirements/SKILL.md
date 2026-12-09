---
name: software-requirements
description: >-
  Guides software requirements engineering, elicitation, structured specification (SRS), ambiguity defense, quality attributes (Planguage), analytical prioritization, and change traceability based on Karl Wiegers' Software Requirements (3rd Edition) and Software Requirements Essentials (20 Core Practices).
  Use when defining business problems (SIBV), authoring vision and scope, writing use cases and user stories (INVEST/Gherkin), specifying functional and quality requirements, resolving ambiguous requirements, calculating feature priorities, or performing change impact analysis.
  基于 Karl Wiegers 经典权威《软件需求》（第3版）与《软件需求精髓》（20条核心实践）的软件需求工程与业务分析专家技能。
  当用户要求梳理业务问题（SIBV）、编写项目愿景与范围说明书、设计用例或敏捷用户故事（INVEST/Gherkin）、编写 SRS 规格说明书、消除需求歧义与坏味道、量化计算特性优先级、进行同行审查（Inspection）或评估需求变更影响（RTM/CCB）时触发。包含“主动需求工程”与“需求审查诊断”双重引擎。
---

# Software Requirements Engineering & Governance

1. **Problem Framing, Scope & Roles (Before Solutioning)**:
   - Never converge on UI/implementation before establishing **SIBV** (`Situation -> Problem -> Implication -> Benefit -> Vision`), **BR -> UR -> FR** layering, explicit **Out-of-Scope exclusions**, a **Product Champion** per favored user class, and a single **Deadlock Breaker** (template: [`examples/vision_and_scope_template.md`](./examples/vision_and_scope_template.md)).
2. **User Requirements, Rules Catalog & Formal Specs**:
   - Express complex flows as Use Cases (`Pre/Postconditions + Normal/Alternative/Exception flows`) or INVEST Stories with Given-When-Then BDD criteria ([`examples/use_case_and_user_story_spec.md`](./examples/use_case_and_user_story_spec.md)); map real-time/reactive logic with **Event-Response Tables**.
   - Extract business rules separately into a **Rules Catalog** (`Fact`, `Constraint`, `Action Enabler`, `Inference`, `Computation`) rather than embedding policy in SRS prose.
   - Author SRS ([`examples/srs_specification_template.md`](./examples/srs_specification_template.md)) in active **`The system shall / 系统应`** voice (never `should`; `may` only for optional user privileges). Specify every quality attribute via **Planguage** (`TAG / SCALE / METER / MUST / PLAN / FAIL`), noting attribute trade-offs explicitly.
3. **Ambiguity Linting & Structural Defect Audit**:
   - Run automated Table 11-2 scan: `python3 .agents/skills/software-requirements/scripts/lint_requirements.py <doc.md>`
   - Enforce closed numeric bounds (`<=`, `>`), positive phrasing (no double negatives), operation **symmetry** (`Save/Resume`, `Create/Update/Delete`, `Lock/Unlock`), and full $2^n$ **Decision Tables** for multi-condition rules; derive acceptance tests before coding (ATDD).
4. **Analytical Prioritization & Change Control**:
   - Replace loudest-voice/all-P0 ranking with Wiegers' model ($\text{Priority} = \frac{\text{Value}\%}{\text{Cost}\% + \text{Risk}\%}$):
     `python3 .agents/skills/software-requirements/scripts/calc_priority.py --wb 2.0 --wp 1.0 --wc 1.0 --wr 0.5 <features.json|csv>`
   - Maintain a bidirectional **RTM** catching orphan requirements, orphan code, and untested requirements.
   - Enforce 5-step **Change Impact Analysis** (business alignment -> RTM blast radius -> test rework -> schedule/effort -> trade-off) and **CCB zero-sum scope swaps** when deadlines/budgets are fixed.
