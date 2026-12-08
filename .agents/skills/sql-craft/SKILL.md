---
name: sql-craft
description: >-
  Designs relational schemas, B-Tree indexes, refactors SQL antipatterns, and optimizes deep pagination based on Markus Winand and Bill Karwin classics.
  Use when designing database schemas, creating composite indexes, optimizing slow queries, keyset pagination, or refactoring EAV and Jaywalking.
  关系型数据库 Schema 设计、B-Tree 物理索引优化、SQL 高性能查询与反模式防御技能。
  当用户要求设计数据库表结构、设计/优化 B-Tree 索引、排查 SQL 慢查询、治理大表深分页、或重构 SQL 反模式时触发。包含“主动建模设计”与“SQL诊断重构”双重引擎。
---

# Relational Schema, B-Tree Indexing & SQL Antipatterns

1. **Schema & Data Integrity Contracts**:
   - **Exact Numerics**: Never use `FLOAT`/`DOUBLE` for currency or financial math; use `DECIMAL(18, 4)` or integer minor units.
   - **Normalization & Antipattern Bans**:
     - Ban comma-separated IDs (**Jaywalking**) and `tag1..tagN` (**Multicolumn Attrs**) -> normalize to join/child tables with composite `PRIMARY KEY (a_id, b_id)` (no redundant surrogate `id`).
     - Ban **EAV** (`(entity, attr, val)`) and `parent_type` **Polymorphic Associations** -> use class/table inheritance, `JSONB` + generated columns + B-Tree indexes, or per-parent join tables.
     - Prefer Lookup tables + FKs over brittle `ENUM(...)`; prefer native range/hash partitioning over manual `orders_2024` table splits; persist large blobs in object storage (store URI + content hash in DB).
   - **Hierarchies**: Use **Closure Table** `(ancestor_id, descendant_id, depth)` for deep or read-heavy trees; use `parent_id` + `WITH RECURSIVE` only for shallow/small trees (`< 10k` nodes).
   - **NULL & Foreign Keys**: Enforce physical FKs and `NOT NULL DEFAULT ...` on keys/enums; use `NOT EXISTS` instead of `NOT IN` against nullable subqueries (3-valued `UNKNOWN` trap).
2. **B-Tree Index Column Order & Query Purity**:
   - Order composite indexes **Equality (`=`) columns first, Range (`BETWEEN`, `<`, `>`) columns last**, matching `ORDER BY` (`ASC`/`DESC`) directions to unlock **Index-Only / Covering Scans** (avoid `SELECT *` in production queries).
   - Avoid **Index Shotgun** (redundant single-column indexes and prefix `INDEX(a)` when `INDEX(a, b)` covers it).
   - Keep indexed predicates bare in `WHERE` (move functions/math to constants, match parameter types cleanly, avoid leading `LIKE '%...'` -> FTS/trigram, avoid `ORDER BY RAND()` and ambiguous ungrouped `SELECT` cols).
3. **Keyset Pagination (Seek Over OFFSET)**:
   - Replace large `LIMIT OFFSET` with tuple comparison `WHERE (created_at, id) > (:last_ts, :last_id)` (PostgreSQL / MySQL 8+) or bounded `WHERE created_at >= :last_ts AND (created_at > :last_ts OR id > :last_id) ORDER BY created_at ASC, id ASC LIMIT N`.
4. **Diagnostic Output**: Output before-vs-after DDL/SQL, explain B-Tree access path change, and verify with `EXPLAIN` / `EXPLAIN ANALYZE` output when a DB is available.
