#!/usr/bin/env bash
# ==============================================================================
# Script: package_agensi.sh
# Purpose: Package Code-Craft agent skills for Agensi.io distribution
#          - Strips non-essential/copyrighted binary resources (ebooks, etc.)
#          - Packages each skill into an individual standalone zip with SKILL.md
#          - Packages a full bundle zip containing all skills & rules
#          - Generates ready-to-copy listing descriptions for Agensi.io upload
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
SKILLS_DIR="${REPO_ROOT}/.agents/skills"
RULES_DIR="${REPO_ROOT}/.agents/rules"
OUTPUT_DIR="${REPO_ROOT}/dist/agensi"

# Colors for terminal output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

print_info()  { echo -e "${BLUE}[INFO]${NC} $*"; }
print_ok()    { echo -e "${GREEN}[OK]${NC} $*"; }
print_warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; }
print_err()   { echo -e "${RED}[ERROR]${NC} $*" >&2; }

# Check required commands
if ! command -v zip &>/dev/null; then
    print_err "'zip' command not found. Please install zip (e.g., sudo apt install zip)."
    exit 1
fi

if [[ ! -d "${SKILLS_DIR}" ]]; then
    print_err "Skills directory not found at: ${SKILLS_DIR}"
    exit 1
fi

print_info "============================================================"
print_info "📦 Packaging Code-Craft Agent Skills for Agensi.io"
print_info "============================================================"
print_info "Repository root : ${REPO_ROOT}"
print_info "Skills directory: ${SKILLS_DIR}"
print_info "Output directory: ${OUTPUT_DIR}"

# Ensure clean output directory
rm -rf "${OUTPUT_DIR}"
mkdir -p "${OUTPUT_DIR}"

# 1. Package individual skills
print_info ""
print_info "--- Step 1: Packaging Individual Skills ---"

SKILL_COUNT=0
declare -a PACKAGED_SKILLS=()

# Skills excluded from Agensi packaging (e.g. external upstream imports from anthropics/skills)
EXCLUDED_SKILLS=("frontend-design" "pdf" "docx")

for skill_path in "${SKILLS_DIR}"/*; do
    if [[ -d "${skill_path}" && -f "${skill_path}/SKILL.md" ]]; then
        skill_name="$(basename "${skill_path}")"

        # Skip excluded external skills
        if [[ " ${EXCLUDED_SKILLS[*]} " =~ " ${skill_name} " ]]; then
            print_warn "Skipping external upstream skill: ${CYAN}${skill_name}${NC} (excluded from packaging)"
            continue
        fi

        zip_file="${OUTPUT_DIR}/${skill_name}.zip"

        print_info "Packaging skill: ${CYAN}${skill_name}${NC} -> ${skill_name}.zip"

        # Change into the skill directory to ensure SKILL.md is at the root of the zip archive
        (
            cd "${skill_path}"
            zip -q -r -9 "${zip_file}" . \
                -x "*.DS_Store" \
                -x "*~" \
                -x "*.tmp" \
                -x "*.swp" \
                -x "*.log" \
                -x "*.epub" \
                -x "*.pdf" \
                -x "*.mobi" \
                -x "*.azw3" \
                -x "__pycache__/*"
        )

        file_size="$(du -h "${zip_file}" | cut -f1)"
        file_count="$(unzip -l "${zip_file}" | tail -n 1 | awk '{print $2}')"
        print_ok "Generated ${skill_name}.zip (${file_size}, ${file_count} files)"

        PACKAGED_SKILLS+=("${skill_name}")
        SKILL_COUNT=$((SKILL_COUNT + 1))
    fi
done

# 2. Package Full Bundle
print_info ""
print_info "--- Step 2: Packaging Full Code-Craft Bundle ---"

BUNDLE_ZIP="${OUTPUT_DIR}/code-craft-bundle.zip"
TEMP_BUNDLE_DIR="$(mktemp -d)"

mkdir -p "${TEMP_BUNDLE_DIR}/.agents/skills"
mkdir -p "${TEMP_BUNDLE_DIR}/.agents/rules"

# Copy all skills (excluding ebooks/binaries)
for s in "${PACKAGED_SKILLS[@]}"; do
    cp -r "${SKILLS_DIR}/${s}" "${TEMP_BUNDLE_DIR}/.agents/skills/"
done

# Copy global rules if existing
if [[ -d "${RULES_DIR}" ]]; then
    cp -r "${RULES_DIR}"/* "${TEMP_BUNDLE_DIR}/.agents/rules/"
fi

# Copy main documentation & configs (excluding resources/ebooks)
[[ -f "${REPO_ROOT}/README.md" ]] && cp "${REPO_ROOT}/README.md" "${TEMP_BUNDLE_DIR}/"
[[ -f "${REPO_ROOT}/README_EN.md" ]] && cp "${REPO_ROOT}/README_EN.md" "${TEMP_BUNDLE_DIR}/"
[[ -f "${REPO_ROOT}/.clang-format" ]] && cp "${REPO_ROOT}/.clang-format" "${TEMP_BUNDLE_DIR}/"
[[ -f "${REPO_ROOT}/.clang-tidy" ]] && cp "${REPO_ROOT}/.clang-tidy" "${TEMP_BUNDLE_DIR}/"

(
    cd "${TEMP_BUNDLE_DIR}"
    zip -q -r -9 "${BUNDLE_ZIP}" . \
        -x "*.DS_Store" \
        -x "*~" \
        -x "*.tmp" \
        -x "*.epub" \
        -x "*.pdf"
)
rm -rf "${TEMP_BUNDLE_DIR}"

bundle_size="$(du -h "${BUNDLE_ZIP}" | cut -f1)"
bundle_file_count="$(unzip -l "${BUNDLE_ZIP}" | tail -n 1 | awk '{print $2}')"
print_ok "Generated code-craft-bundle.zip (${bundle_size}, ${bundle_file_count} files)"

# 3. Generate Agensi Listing Copy & Metadata (Bilingual EN / ZH)
print_info ""
print_info "--- Step 3: Generating Agensi.io Listing Copy Reference ---"

LISTING_DOC="${OUTPUT_DIR}/agensi_listing_copy.md"

python3 - "${SKILLS_DIR}" "${LISTING_DOC}" "${PACKAGED_SKILLS[@]}" <<'PY'
import pathlib, re, sys

skills_dir = pathlib.Path(sys.argv[1])
out_path = pathlib.Path(sys.argv[2])
packaged = sorted(sys.argv[3:])

def parse_meta(skill_md: pathlib.Path):
    raw = skill_md.read_text(encoding="utf-8")
    m = re.match(r"^---\n(.*?)\n---\n", raw, re.DOTALL)
    if not m:
        return skill_md.parent.name, ""
    body = m.group(1)
    desc_m = re.search(r"^description:\s*>-\n((?:  .*\n?)+)", body, re.MULTILINE)
    if not desc_m:
        desc_m = re.search(r"^description:\s*(.+)", body, re.MULTILINE)
    desc = re.sub(r"\s+", " ", desc_m.group(1)).strip().strip('"\'') if desc_m else ""
    return skill_md.parent.name, desc

lines = [
    "# 📋 Agensi.io Upload Copy & Metadata Guide",
    "# (Agensi.io 上架文案与元数据快速粘贴指南)",
    "",
    f"> **Generated from live `.agents/skills/`**: {len(packaged)} core packaged skills + `code-craft-bundle.zip` (Pricing: **Free / $0**).",
    "",
    "## 📦 Overview of Generated Packages",
    "",
]
sections = []
for idx, name in enumerate(packaged, 1):
    _, desc = parse_meta(skills_dir / name / "SKILL.md")
    summary = desc[:160] + ("..." if len(desc) > 160 else "")
    lines.append(f"- `{name}.zip` - {summary}")
    sections.extend([
        "---",
        "",
        f"## {idx}. {name}",
        "",
        f"**Title**: `{name}` (Code-Craft Skill)",
        "**Pricing**: Free ($0)",
        "",
        "```text",
        desc,
        "```",
        "",
    ])

lines.extend([
    f"- `code-craft-bundle.zip` - Full Code-Craft Suite ({len(packaged)} core skills + `.agents/rules/coding-standards.md` + `.clang-format` / `.clang-tidy`)",
    "",
    *sections,
])
out_path.write_text("\n".join(lines), encoding="utf-8")
PY

print_ok "Generated listing descriptions at: ${LISTING_DOC}"

print_info ""
print_info "============================================================"
print_ok "🎉 All packaging tasks completed successfully!"
print_info "============================================================"
print_info "Output directory contents:"
ls -lh "${OUTPUT_DIR}"
