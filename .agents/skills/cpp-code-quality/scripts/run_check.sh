#!/usr/bin/env bash
# ==============================================================================
# C++ 格式化与静态检查调度脚本 (Run C++ Checks: Diff vs All)
# 默认启用严格门禁（发现错误返回非零退出码）；老项目渐进扫描可使用 --warn-only
# ==============================================================================
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RULES_DIR="$(cd "${SCRIPT_DIR}/../rules" && pwd)"

MODE="diff"        # diff (增量模式) 或 all (全量模式)
PROFILE="strict"   # strict (新项目全套门禁) 或 legacy (老项目免风格只查逻辑/内存/并发/边界)
DO_FIX=false       # 是否自动应用修复 (clang-format -i)
WARN_ONLY=false    # true: 仅扫描汇报不阻断 (exit 0)；false: 严格门禁 (默认)
CHECK_UI_I18N=false # 是否开启表现层硬编码中文字符串校验
TOOL="all"         # all, format, tidy, cppcheck, ast-grep, gitleaks, query, repo
CPP_STD="c++17"    # 默认 C++ 标准 (无 compile_commands.json 时生效)
CPP_STD_EXPLICIT=false
TARGET_DIR="."
CUSTOM_BUILD_DIR=""
CUSTOM_DIFF_BASE=""

show_help() {
  echo "用法: $0 [选项]"
  echo "选项:"
  echo "  --mode=diff        增量模式（默认）：检查未提交改动；若工作区干净则自动对比 HEAD~1..HEAD"
  echo "  --mode=all         全量模式：对项目中所有的业务源码执行全面检查"
  echo "  --profile=<name>   检查档位：strict (默认，全套+格式) 或 legacy (老项目，跳过格式与风格，聚焦缺陷/内存/并发)"
  echo "  --diff-base=<ref>  增量模式下的基准 git ref（如 PR base SHA），默认自动探测"
  echo "  --fix              自动修复（应用 clang-format 排版，legacy 档自动跳过）"
  echo "  --warn-only        仅扫描汇报不阻断（返回 exit 0，适合历史老项目摸底）"
  echo "  --check-ui-i18n    开启表现层控件/弹窗硬编码中文字符串拦截"
  echo "  --std=<std>        指定无编译数据库时的 C++ 标准（默认: c++17）"
  echo "  --build-dir=<dir>  指定含 compile_commands.json 的构建目录（默认自动探测 build/build-asan/build-debug）"
  echo "  --tool=<name>      指定运行工具：all (默认), format, tidy, cppcheck, ast-grep, gitleaks, query, repo"
  echo "  --dir=<path>       指定目标项目根目录（默认当前目录）"
  echo "  -h, --help         显示帮助信息"
  exit 0
}

for arg in "$@"; do
  case "$arg" in
    --mode=diff)       MODE="diff" ;;
    --mode=all)        MODE="all" ;;
    --profile=*)       PROFILE="${arg#*=}" ;;
    --diff-base=*)     CUSTOM_DIFF_BASE="${arg#*=}" ;;
    --fix)             DO_FIX=true ;;
    --warn-only)       WARN_ONLY=true ;;
    --check-ui-i18n)   CHECK_UI_I18N=true ;;
    --std=*)           CPP_STD="${arg#*=}"; CPP_STD_EXPLICIT=true ;;
    --build-dir=*)     CUSTOM_BUILD_DIR="${arg#*=}" ;;
    --tool=*)          TOOL="${arg#*=}" ;;
    --dir=*)           TARGET_DIR="${arg#*=}" ;;
    -h|--help)         show_help ;;
    *) echo "未知参数: $arg"; show_help ;;
  esac
done

case "$PROFILE" in
  strict|legacy) ;;
  *) echo "❌ 无效的 --profile 参数: $PROFILE (可选: strict, legacy)" >&2; exit 2 ;;
esac

case "$TOOL" in
  all|format|tidy|cppcheck|ast-grep|gitleaks|query|repo) ;;
  *) echo "❌ 无效的 --tool 参数: $TOOL (可选: all, format, tidy, cppcheck, ast-grep, gitleaks, query, repo)" >&2; exit 2 ;;
esac

CALLER_PWD="$PWD"
cd "$TARGET_DIR"

if [ "$CPP_STD_EXPLICIT" = false ] && [ -f "CMakeLists.txt" ]; then
  if grep -qE 'CMAKE_CXX_STANDARD\s+20' CMakeLists.txt 2>/dev/null; then
    CPP_STD="c++20"
  elif grep -qE 'CMAKE_CXX_STANDARD\s+23' CMakeLists.txt 2>/dev/null; then
    CPP_STD="c++23"
  fi
fi

GATE_LABEL="严格门禁(阻塞)"
if [ "$WARN_ONLY" = true ]; then
  GATE_LABEL="仅告警(--warn-only)"
fi

echo "=================================================="
echo "🛡️  执行 C++ 质量检查 [模式: $MODE | 档位: $PROFILE | 工具: $TOOL | 修复: $DO_FIX | 门禁: $GATE_LABEL | 标准: $CPP_STD]"
echo "=================================================="

EXCLUDE_REGEX='(^|/)(third_party|vendor|external|build|build[_-][^/]+|cmake-build[^/]*|_deps|\.agents|\.git)/|\.(pb|capnp)\.(cc|c\+\+|cpp|h|hpp)$'

# 1. 获取需要检查的源文件列表
get_untracked_files() {
  git ls-files --others --exclude-standard 2>/dev/null | \
    grep -E '\.(cpp|cc|cxx|h|hpp)$' | \
    grep -vE "$EXCLUDE_REGEX" || true
}

DIFF_BASE_REF="HEAD"
if [ -n "$CUSTOM_DIFF_BASE" ]; then
  DIFF_BASE_REF="$CUSTOM_DIFF_BASE"
elif [ "$MODE" = "diff" ] && git rev-parse --is-inside-work-tree &>/dev/null; then
  if ! git rev-parse --verify HEAD &>/dev/null; then
    DIFF_BASE_REF="--cached"
  else
    DIRTY_CPP=$(
      {
        git diff --relative --name-only --diff-filter=ACMR HEAD 2>/dev/null || true
        get_untracked_files
      } | grep -E '\.(cpp|cc|cxx|h|hpp)$' | grep -vE "$EXCLUDE_REGEX" || true
    )
    if [ -z "$DIRTY_CPP" ] && git rev-parse --verify HEAD~1 &>/dev/null; then
      DIFF_BASE_REF="HEAD~1"
      echo "ℹ️  当前工作区无未提交 C++ 改动，自动回退检查最近一次提交 (HEAD~1..HEAD)"
    fi
  fi
fi

get_tracked_diff_files() {
  git diff --relative --name-only --diff-filter=ACMR "$DIFF_BASE_REF" 2>/dev/null | \
    grep -E '\.(cpp|cc|cxx|h|hpp)$' | \
    grep -vE "$EXCLUDE_REGEX" || true
}

get_source_files() {
  if [ "$MODE" = "diff" ]; then
    if git rev-parse --is-inside-work-tree &>/dev/null; then
      {
        get_tracked_diff_files
        get_untracked_files
      } | sort -u
    else
      echo "⚠️ 当前目录非 git 仓库，自动退化为全量文件扫描模式" >&2
      find . -maxdepth 6 -type f \( -name "*.cpp" -o -name "*.h" -o -name "*.hpp" -o -name "*.cc" -o -name "*.cxx" \) | \
        sed 's|^\./||' | grep -vE "$EXCLUDE_REGEX" | sort -u || true
    fi
  else
    find . -maxdepth 6 -type f \( -name "*.cpp" -o -name "*.h" -o -name "*.hpp" -o -name "*.cc" -o -name "*.cxx" \) | \
      sed 's|^\./||' | grep -vE "$EXCLUDE_REGEX" | sort -u || true
  fi
}

mapfile -t FILES < <(get_source_files)

FORMAT_ERRORS=0
TIDY_ERRORS=0
CPPCHECK_ERRORS=0
AST_GREP_ERRORS=0
GITLEAKS_ERRORS=0
QUERY_ERRORS=0
REPO_ERRORS=0
MISSING_TOOL_ERRORS=0

BUILD_ARGS=()
if [ -n "$CUSTOM_BUILD_DIR" ]; then
  if [ -f "$CUSTOM_BUILD_DIR/compile_commands.json" ]; then
    BUILD_ARGS=(-p "$CUSTOM_BUILD_DIR")
  elif [ -f "$CALLER_PWD/$CUSTOM_BUILD_DIR/compile_commands.json" ]; then
    BUILD_ARGS=(-p "$CALLER_PWD/$CUSTOM_BUILD_DIR")
  else
    echo "   ⚠️ 指定的 --build-dir ($CUSTOM_BUILD_DIR) 下未找到 compile_commands.json，尝试自动探测..."
  fi
fi
if [ ${#BUILD_ARGS[@]} -eq 0 ]; then
  for cand in build build-asan build_asan build-debug build_debug .; do
    if [ -f "$cand/compile_commands.json" ]; then
      BUILD_ARGS=(-p "$cand")
      break
    fi
  done
fi

if [ ${#FILES[@]} -eq 0 ]; then
  echo "ℹ️  当前模式下未发现需要检查的 C++ 源文件。"
else
  echo "📋 待处理的目标文件清单 (${#FILES[@]} 个):"
  printf '   - %s\n' "${FILES[@]}"
  echo "--------------------------------------------------"
fi

check_files_format_full() {
  local target_files=("$@")
  for f in "${target_files[@]}"; do
    [ -f "$f" ] || continue
    if [ "$DO_FIX" = true ]; then
      clang-format -i "$f"
    else
      if ! clang-format --dry-run --Werror "$f"; then
        echo "   ❌ 文件格式违规: $f (运行 --fix 可自动修复)"
        FORMAT_ERRORS=$((FORMAT_ERRORS + 1))
      fi
    fi
  done
}

# 2. 执行 clang-format 代码格式化
if [ ${#FILES[@]} -gt 0 ] && { [ "$TOOL" = "all" ] || [ "$TOOL" = "format" ]; }; then
  if [ "$PROFILE" = "legacy" ]; then
    echo "🎨 [1/6] 跳过 clang-format（legacy 档位不强制代码风格）。"
  elif command -v clang-format &>/dev/null; then
    echo "🎨 [1/6] 执行 clang-format 格式化校验..."
    if [ "$MODE" = "diff" ] && git rev-parse --is-inside-work-tree &>/dev/null && \
       (command -v clang-format-diff &>/dev/null || command -v clang-format-diff.py &>/dev/null); then
      CMD="clang-format-diff"
      command -v clang-format-diff &>/dev/null || CMD="clang-format-diff.py"

      mapfile -t TRACKED_FILES < <(get_tracked_diff_files)
      mapfile -t UNTRACKED_FILES < <(get_untracked_files)

      if [ ${#TRACKED_FILES[@]} -gt 0 ]; then
        if [ "$DO_FIX" = true ]; then
          echo "   -> 正在使用 $CMD 增量修复已跟踪文件的修改行..."
          git diff --relative -U0 --no-color "$DIFF_BASE_REF" -- "${TRACKED_FILES[@]}" | "$CMD" -p1 -i
        else
          DIFF_OUT=$(git diff --relative -U0 --no-color "$DIFF_BASE_REF" -- "${TRACKED_FILES[@]}" | "$CMD" -p1 || true)
          if [ -n "$DIFF_OUT" ]; then
            echo "   ❌ 检测到代码格式不符合规范的改动行:"
            echo "$DIFF_OUT" | head -n 40
            echo "   💡 提示: 可添加 --fix 参数自动修复这些改动行"
            FORMAT_ERRORS=$((FORMAT_ERRORS + 1))
          fi
        fi
      fi

      if [ ${#UNTRACKED_FILES[@]} -gt 0 ]; then
        echo "   -> 检测到 ${#UNTRACKED_FILES[@]} 个未跟踪的新增文件，执行全文件格式校验..."
        check_files_format_full "${UNTRACKED_FILES[@]}"
      fi

      if [ "$DO_FIX" = true ]; then
        echo "   ✅ 增量及新增文件格式化修复完毕。"
      elif [ "$FORMAT_ERRORS" -eq 0 ]; then
        echo "   ✅ 所有变动行及新增文件代码格式均符合规范！"
      fi
    else
      check_files_format_full "${FILES[@]}"
      if [ "$DO_FIX" = true ]; then
        echo "   ✅ 文件格式化修复完毕。"
      elif [ "$FORMAT_ERRORS" -eq 0 ]; then
        echo "   ✅ 所有源文件格式化检查通过！"
      fi
    fi
  else
    echo "❌ [1/6] 未安装 clang-format（当前执行环境无 root 权限，无法自动安装）"
    echo "   👉 请在宿主机终端手动运行: sudo apt-get install -y clang-format"
    if command -v docker &>/dev/null && docker ps &>/dev/null; then
      echo "   🐳 或使用 Docker 免安装格式化: docker run --rm -v \"\$(pwd):/src\" -w /src ghcr.io/muttleyxd/clang-tools:18 clang-format -i \$FILES"
    fi
    MISSING_TOOL_ERRORS=$((MISSING_TOOL_ERRORS + 1))
  fi
fi

# 3. 执行 clang-tidy 静态语义分析
if [ ${#FILES[@]} -gt 0 ] && { [ "$TOOL" = "all" ] || [ "$TOOL" = "tidy" ]; }; then
  if command -v clang-tidy &>/dev/null; then
    echo "🔍 [2/6] 执行 clang-tidy 静态分析 [档位: $PROFILE]..."
    if [ ${#BUILD_ARGS[@]} -eq 0 ]; then
      echo "   ℹ️ 未找到 compile_commands.json，采用通用参数扫描 (-std=$CPP_STD，建议使用 cmake -DCMAKE_EXPORT_COMPILE_COMMANDS=ON)"
    fi

    TIDY_PROFILE_ARGS=()
    if [ "$PROFILE" = "legacy" ]; then
      TIDY_PROFILE_ARGS=(
        "--checks=-*,bugprone-*,cert-*,clang-analyzer-core.*,clang-analyzer-cplusplus.*,clang-analyzer-deadcode.*,clang-analyzer-nullability.*,clang-analyzer-security.*,clang-analyzer-unix.*,concurrency-*,performance-*,-bugprone-easily-swappable-parameters,-performance-avoid-endl"
        "--warnings-as-errors=-*,bugprone-*,cert-*,clang-analyzer-core.*,clang-analyzer-cplusplus.*,clang-analyzer-security.*,clang-analyzer-unix.*,concurrency-*,performance-*,-performance-avoid-endl"
      )
    fi

    FALLBACK_ARGS=("-std=$CPP_STD")
    for inc_dir in include src modules/*/include modules/*/src libs/*/include libs/*/src packages/*/include packages/*/src components/*/include components/*/src; do
      [ -d "$inc_dir" ] && FALLBACK_ARGS+=("-I$inc_dir")
    done

    for f in "${FILES[@]}"; do
      [ -f "$f" ] || continue
      echo "   正在分析: $f"
      if [ ${#BUILD_ARGS[@]} -gt 0 ]; then
        if ! clang-tidy "${BUILD_ARGS[@]}" "${TIDY_PROFILE_ARGS[@]}" "$f" --quiet; then
          echo "   ❌ clang-tidy 发现阻断性错误: $f"
          TIDY_ERRORS=$((TIDY_ERRORS + 1))
        fi
      else
        if ! clang-tidy "${TIDY_PROFILE_ARGS[@]}" "$f" --quiet -- "${FALLBACK_ARGS[@]}"; then
          echo "   ❌ clang-tidy 发现阻断性错误: $f"
          TIDY_ERRORS=$((TIDY_ERRORS + 1))
        fi
      fi
    done

    if [ "$TIDY_ERRORS" -eq 0 ]; then
      echo "   ✅ clang-tidy 静态分析检查通过！"
    fi
  else
    echo "❌ [2/6] 未安装 clang-tidy（当前执行环境无 root 权限，无法自动安装）"
    echo "   👉 请在宿主机终端手动运行: sudo apt-get install -y clang-tidy"
    MISSING_TOOL_ERRORS=$((MISSING_TOOL_ERRORS + 1))
  fi
fi

# 4. 执行 Cppcheck 轻量排查
if [ ${#FILES[@]} -gt 0 ] && { [ "$TOOL" = "all" ] || [ "$TOOL" = "cppcheck" ]; }; then
  if command -v cppcheck &>/dev/null; then
    echo "⚡ [3/6] 执行 Cppcheck 内存越界与未定义行为排查..."
    if ! cppcheck --language=c++ --std="$CPP_STD" \
                  --enable=warning,performance,portability \
                  --error-exitcode=1 \
                  --inline-suppr \
                  --suppress=missingIncludeSystem \
                  --suppress=unmatchedSuppression \
                  --suppress=unknownMacro \
                  -Dslots= -Dsignals= \
                  -i third_party/ -i vendor/ -i external/ -i build/ -i build-win64/ \
                  --quiet \
                  "${FILES[@]}"; then
      echo "   ❌ Cppcheck 检出阻断性缺陷！"
      CPPCHECK_ERRORS=$((CPPCHECK_ERRORS + 1))
    else
      echo "   ✅ Cppcheck 扫描通过。"
    fi
  else
    echo "❌ [3/6] 未安装 cppcheck（当前执行环境无 root 权限，无法自动安装）"
    echo "   👉 请在宿主机终端手动运行: sudo apt-get install -y cppcheck"
    MISSING_TOOL_ERRORS=$((MISSING_TOOL_ERRORS + 1))
  fi
fi

# 5. 执行 ast-grep 声明式 AST 结构规则扫描
if [ ${#FILES[@]} -gt 0 ] && { [ "$TOOL" = "all" ] || [ "$TOOL" = "ast-grep" ]; }; then
  if command -v ast-grep &>/dev/null; then
    echo "🚨 [4/6] 执行 ast-grep 声明式 C++ AST 规则扫描..."
    SG_CFG="$RULES_DIR/sgconfig.yml"
    [ -f "sgconfig.yml" ] && SG_CFG="sgconfig.yml"
    if ! ast-grep scan --config "$SG_CFG" "${FILES[@]}"; then
      AST_GREP_ERRORS=$((AST_GREP_ERRORS + 1))
    fi
    if [ "$CHECK_UI_I18N" = true ] && [ "$PROFILE" = "strict" ] && [ -f "$RULES_DIR/sgconfig-ui.yml" ]; then
      if ! ast-grep scan --config "$RULES_DIR/sgconfig-ui.yml" "${FILES[@]}"; then
        AST_GREP_ERRORS=$((AST_GREP_ERRORS + 1))
      fi
    fi
    if [ "$AST_GREP_ERRORS" -eq 0 ]; then
      echo "   ✅ ast-grep 声明式 AST 检查通过 (0 违规)。"
    fi
  else
    echo "❌ [4/6] 未安装 ast-grep（请运行: npm install -g --allow-scripts=@ast-grep/cli @ast-grep/cli）"
    MISSING_TOOL_ERRORS=$((MISSING_TOOL_ERRORS + 1))
  fi
fi

# 6. 执行 Gitleaks 密钥与隐私路径扫描
if [ "$TOOL" = "all" ] || [ "$TOOL" = "gitleaks" ]; then
  if command -v gitleaks &>/dev/null; then
    echo "🔐 [5/6] 执行 Gitleaks 密钥与本地隐私路径扫描..."
    GL_SEC_CFG="$RULES_DIR/gitleaks.toml"
    [ -f ".gitleaks.toml" ] && GL_SEC_CFG=".gitleaks.toml"
    GL_PRIV_CFG="$RULES_DIR/gitleaks-privacy.toml"
    [ -f ".gitleaks-privacy.toml" ] && GL_PRIV_CFG=".gitleaks-privacy.toml"

    if [ "$MODE" = "all" ]; then
      if ! gitleaks dir -l warn --no-banner --redact --config "$GL_SEC_CFG" . || \
         ! gitleaks dir -l warn --no-banner --redact --config "$GL_PRIV_CFG" .; then
        GITLEAKS_ERRORS=$((GITLEAKS_ERRORS + 1))
      fi
    else
      if git rev-parse --is-inside-work-tree &>/dev/null; then
        mapfile -t LEAK_FILES < <(
          {
            git diff --relative --name-only --diff-filter=ACMR "$DIFF_BASE_REF" 2>/dev/null || true
            git ls-files --others --exclude-standard 2>/dev/null || true
          } | grep -vE "$EXCLUDE_REGEX" | sort -u || true
        )
      else
        LEAK_FILES=("${FILES[@]}")
      fi
      for gf in "${LEAK_FILES[@]}"; do
        [ -f "$gf" ] && [ ! -L "$gf" ] || continue
        if ! gitleaks dir -l warn --no-banner --redact --config "$GL_SEC_CFG" "$gf" || \
           ! gitleaks dir -l warn --no-banner --redact --config "$GL_PRIV_CFG" "$gf"; then
          GITLEAKS_ERRORS=$((GITLEAKS_ERRORS + 1))
          break
        fi
      done
    fi
    if [ "$GITLEAKS_ERRORS" -eq 0 ]; then
      echo "   ✅ Gitleaks 密钥与隐私路径扫描通过。"
    fi
  else
    echo "❌ [5/6] 未安装 gitleaks（请从 GitHub Releases 下载放到 ~/.local/bin/gitleaks）"
    MISSING_TOOL_ERRORS=$((MISSING_TOOL_ERRORS + 1))
  fi
fi

# 7. 执行 clang-query 语义 AST Matcher 检查（存在编译数据库或显式 --tool=query 时触发）
CQ_BIN=""
command -v clang-query-18 &>/dev/null && CQ_BIN="clang-query-18"
[ -z "$CQ_BIN" ] && command -v clang-query &>/dev/null && CQ_BIN="clang-query"
CQ_FILE="$RULES_DIR/cpp-semantic.query"
[ -f "rules/cpp-semantic.query" ] && CQ_FILE="rules/cpp-semantic.query"

if [ ${#FILES[@]} -gt 0 ] && { [ "$TOOL" = "query" ] || { [ "$TOOL" = "all" ] && [ ${#BUILD_ARGS[@]} -gt 0 ]; }; }; then
  if [ -n "$CQ_BIN" ] && [ -f "$CQ_FILE" ]; then
    echo "🔬 [6/6] 执行 clang-query 语义 AST Matcher 检查..."
    for f in "${FILES[@]}"; do
      [ -f "$f" ] || continue
      if [ ${#BUILD_ARGS[@]} -gt 0 ]; then
        CQ_OUT=$("$CQ_BIN" "${BUILD_ARGS[@]}" -f "$CQ_FILE" "$f" 2>&1 || true)
      else
        CQ_OUT=$("$CQ_BIN" -f "$CQ_FILE" "$f" -- "-std=$CPP_STD" 2>&1 || true)
      fi
      if printf '%s' "$CQ_OUT" | grep -q "Match #"; then
        echo "$CQ_OUT" >&2
        echo "   ❌ clang-query 语义规则命中违规: $f" >&2
        QUERY_ERRORS=$((QUERY_ERRORS + 1))
      fi
    done
    if [ "$QUERY_ERRORS" -eq 0 ]; then
      echo "   ✅ clang-query 语义 AST 检查通过。"
    fi
  elif [ "$TOOL" = "query" ]; then
    echo "❌ [6/6] 未找到 clang-query / clang-query-18 或查询文件 $CQ_FILE"
    MISSING_TOOL_ERRORS=$((MISSING_TOOL_ERRORS + 1))
  fi
fi

# 8. 可选：项目级自定义扩展脚本 (scripts/lint_repo.py)
if [ -f "scripts/lint_repo.py" ] && { [ "$TOOL" = "all" ] || [ "$TOOL" = "repo" ]; }; then
  if command -v python3 &>/dev/null; then
    echo "🔎 [扩展] 执行项目自定义扩展检查 (scripts/lint_repo.py)..."
    REPO_ARGS=("--mode=$MODE" "--profile=$PROFILE")
    [ -n "$DIFF_BASE_REF" ] && [ "$MODE" = "diff" ] && REPO_ARGS+=("--diff-base=$DIFF_BASE_REF")
    if ! python3 "scripts/lint_repo.py" "${REPO_ARGS[@]}"; then
      REPO_ERRORS=$((REPO_ERRORS + 1))
    fi
  else
    echo "❌ [扩展] 未找到 python3，无法执行 scripts/lint_repo.py"
    MISSING_TOOL_ERRORS=$((MISSING_TOOL_ERRORS + 1))
  fi
fi

TOTAL_ERRORS=$((FORMAT_ERRORS + TIDY_ERRORS + CPPCHECK_ERRORS + AST_GREP_ERRORS + GITLEAKS_ERRORS + QUERY_ERRORS + REPO_ERRORS + MISSING_TOOL_ERRORS))

echo "=================================================="
if [ "$TOTAL_ERRORS" -eq 0 ]; then
  echo "🎉 C++ 质量检查门禁全部通过！"
  echo "=================================================="
  exit 0
fi

echo "📊 检查汇总: format=$FORMAT_ERRORS, tidy=$TIDY_ERRORS, cppcheck=$CPPCHECK_ERRORS, ast_grep=$AST_GREP_ERRORS, gitleaks=$GITLEAKS_ERRORS, query=$QUERY_ERRORS, repo=$REPO_ERRORS, missing_tools=$MISSING_TOOL_ERRORS"
if [ "$WARN_ONLY" = true ]; then
  echo "⚠️  [--warn-only] 检测到 $TOTAL_ERRORS 项问题，按老项目只扫描不阻断模式放行 (exit 0)。"
  echo "=================================================="
  exit 0
else
  echo "❌ 质量门禁未通过（共 $TOTAL_ERRORS 项阻断问题），禁止交付！"
  echo "   💡 若为历史老项目初次摸底，可显式追加 --warn-only 参数只扫描不阻断。"
  echo "=================================================="
  exit 1
fi
