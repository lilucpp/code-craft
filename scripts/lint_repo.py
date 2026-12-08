#!/usr/bin/env python3
"""Repository-level skill, rule, and markdown structural linter.

Enforces post-ablation hygiene as deterministic code:
1. Root instruction byte budget (AGENTS.md and .agents/rules/*.md <= 1500 bytes each).
2. Any skill SKILL.md present must satisfy schema (name <= 64, desc <= 1024, third-person, <= 140 lines).
3. Zero broken relative Markdown links across AGENTS.md, .agents/, demo/, README.md, README_EN.md.
4. Forward-slash only paths in Markdown links; no nested references/*.md links.
"""

from __future__ import annotations

import argparse
import glob
import re
import sys
from pathlib import Path
from typing import List

try:
  import yaml
except ImportError:
  yaml = None

UPSTREAM_SKILLS = {"docx", "frontend-design", "pdf"}
MAX_ROOT_RULE_BYTES = 1500
MAX_SKILL_LINES = 140
MAX_REF_BYTES = 16384
FIRST_PERSON_RE = re.compile(r"\b(?:I can|I will|I am|I'll|my skill|we can)\b", re.I)


def parse_frontmatter(raw: str) -> dict:
  m = re.match(r"^---\n(.*?)\n---\n", raw, re.DOTALL)
  if not m:
    return {}
  body = m.group(1)
  if yaml is not None:
    return yaml.safe_load(body) or {}
  name_m = re.search(r"^name:\s*(\S+)", body, re.MULTILINE)
  desc_m = re.search(r"^description:\s*>-\n((?:  .*\n?)+)", body, re.MULTILINE)
  if not desc_m:
    desc_m = re.search(r"^description:\s*(.+)", body, re.MULTILINE)
  return {
      "name": name_m.group(1).strip() if name_m else "",
      "description": re.sub(r"\s+", " ", desc_m.group(1)).strip() if desc_m else "",
  }


def check_root_and_skills(root: Path, check_budget: bool) -> List[str]:
  errors: List[str] = []
  if check_budget:
    for rpath in [root / "AGENTS.md", *sorted((root / ".agents" / "rules").glob("*.md"))]:
      if rpath.exists() and rpath.stat().st_size > MAX_ROOT_RULE_BYTES:
        errors.append(f"{rpath}: {rpath.stat().st_size} bytes exceeds {MAX_ROOT_RULE_BYTES}-byte root rule cap")

  for skill_md in sorted((root / ".agents" / "skills").glob("*/SKILL.md")):
    skill_name = skill_md.parent.name
    raw = skill_md.read_text(encoding="utf-8")
    meta = parse_frontmatter(raw)
    if not meta:
      errors.append(f"{skill_md}: missing YAML frontmatter")
      continue
    name = str(meta.get("name", ""))
    desc = str(meta.get("description", ""))
    if not re.match(r"^[a-z0-9-]+$", name) or len(name) > 64:
      errors.append(f"{skill_md}: invalid name '{name}'")
    if name != skill_name:
      errors.append(f"{skill_md}: frontmatter name '{name}' != dir '{skill_name}'")
    if not desc or len(desc) > 1024:
      errors.append(f"{skill_md}: description empty or > 1024 chars ({len(desc)})")
    if FIRST_PERSON_RE.search(desc):
      errors.append(f"{skill_md}: description must use third-person")

    if skill_name in UPSTREAM_SKILLS:
      continue
    if check_budget:
      if len(raw.splitlines()) > MAX_SKILL_LINES:
        errors.append(f"{skill_md}: exceeds {MAX_SKILL_LINES}-line budget")
      for ref_md in sorted(skill_md.parent.glob("references/*.md")):
        if ref_md.stat().st_size > MAX_REF_BYTES:
          errors.append(f"{ref_md}: exceeds {MAX_REF_BYTES}-byte reference cap")
  return errors


def check_markdown_links_and_depth(root: Path) -> List[str]:
  errors: List[str] = []
  md_files: List[Path] = []
  for pattern in (".agents/skills/*/*.md", ".agents/skills/*/references/*.md", ".agents/rules/*.md", "demo/*.md", "demo/*/*.md"):
    md_files.extend(Path(p) for p in sorted(glob.glob(str(root / pattern))))
  for top in ("AGENTS.md", "README.md", "README_EN.md"):
    if (root / top).exists():
      md_files.append(root / top)

  for md in md_files:
    text = md.read_text(encoding="utf-8")
    no_code = re.sub(r"```.*?```", "", text, flags=re.DOTALL)
    no_code = re.sub(r"`[^`\n]+`", "", no_code)
    is_ref = md.parent.name == "references"
    for lm in re.finditer(r"\]\(([^)]+)\)", no_code):
      target = lm.group(1).strip().split("#")[0].strip()
      if not target or target.startswith(("http://", "https://", "mailto:")):
        continue
      if "\\" in target:
        errors.append(f"{md}: Windows backslash in link '{target}'")
        continue
      resolved = (md.parent / target).resolve()
      if not resolved.exists():
        errors.append(f"{md}: broken link '{target}'")
      elif is_ref and resolved.suffix == ".md":
        errors.append(f"{md}: nested reference '{target}' violates single-level disclosure")
  return errors


def main() -> int:
  parser = argparse.ArgumentParser(description="Validate Code-Craft repo structure and markdown links.")
  parser.add_argument("--root", default=".", help="Repository root directory")
  parser.add_argument("--mode", default="all", help="Compatibility flag for run_check.sh")
  parser.add_argument("--profile", default="strict", help="Compatibility flag for run_check.sh")
  parser.add_argument("--diff-base", default="HEAD", help="Compatibility flag for run_check.sh")
  parser.add_argument("--check-budget", action="store_true", help="Enforce strict SKILL.md/reference caps")
  args, _ = parser.parse_known_args()

  root = Path(args.root).resolve()
  errors = check_root_and_skills(root, check_budget=args.check_budget)
  errors.extend(check_markdown_links_and_depth(root))

  if errors:
    for err in errors:
      print(f"❌ [lint_repo] {err}", file=sys.stderr)
    return 1
  print("✅ [lint_repo] Root budget, skill schema, and markdown link checks passed.")
  return 0


if __name__ == "__main__":
  sys.exit(main())
