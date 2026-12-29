#!/usr/bin/env bash
# ==============================================================================
# Perf & Benchmark Tooling Pre-flight Check (Zero interactive sudo)
# ==============================================================================
set -euo pipefail

STRICT_PMU=false
for arg in "$@"; do
  case "$arg" in
    --strict) STRICT_PMU=true ;;
    -h|--help)
      echo "Usage: $0 [--strict]"
      echo "  --strict   Fail (exit 1) if hardware perf counters are blocked by kernel perf_event_paranoid"
      exit 0
      ;;
    *) echo "Unknown arg: $arg" >&2; exit 2 ;;
  esac
done

echo "=================================================="
echo "🔍 C++ 性能剖析与微基准环境自检 (Perf Pre-flight)"
echo "=================================================="

MISSING_CORE=()
MISSING_APT_PKGS=()

check_req() {
  local name="$1"
  local cmd="$2"
  local desc="$3"
  local pkg="$4"
  if command -v "$cmd" &>/dev/null; then
    echo "  [OK]       $name ($(command -v "$cmd")) - $desc"
  else
    echo "  ❌ [MISSING] $name - $desc"
    MISSING_CORE+=("$name")
    MISSING_APT_PKGS+=("$pkg")
  fi
}

# 1. Core runtime / inspection prerequisites used by benchmark-checklist
check_req "nproc"   "nproc"   "CPU 核数检测"             "coreutils"
check_req "uptime"  "uptime"  "系统平均负载基线"          "procps"
check_req "objdump" "objdump" "反汇编核查 DCE (Q7)"       "binutils"
check_req "strace"  "strace"  "系统调用统计 (Q1)"         "strace"
check_req "top"     "top"     "进程 CPU 占用观测 (Q1)"    "procps"

# 2. Profiling tools (hardware PMU perf or userspace callgrind fallback)
PERF_READY=false
PARANOID="unknown"
if [ -r /proc/sys/kernel/perf_event_paranoid ]; then
  PARANOID=$(cat /proc/sys/kernel/perf_event_paranoid)
fi

if command -v perf &>/dev/null; then
  if perf stat -e cycles,instructions -- true &>/dev/null; then
    echo "  [OK]       perf (/usr/bin/perf, perf_event_paranoid=$PARANOID) - 硬件 PMU 可用"
    PERF_READY=true
  else
    echo "  ⚠️ [BLOCKED] perf 已安装但硬件 PMU 受限 (perf_event_paranoid=$PARANOID)"
  fi
else
  echo "  ⚠️ [MISSING] perf - Linux 硬件 PMU 剖析器 (linux-tools-common)"
  MISSING_APT_PKGS+=("linux-tools-common")
fi

CALLGRIND_READY=false
if command -v valgrind &>/dev/null; then
  echo "  [OK]       valgrind ($(valgrind --version 2>&1)) - 可作无 PMU 时的 callgrind 指令级剖析兜底"
  CALLGRIND_READY=true
else
  echo "  ⚠️ [MISSING] valgrind - 指令级热点/缓存模拟兜底"
  MISSING_APT_PKGS+=("valgrind")
fi

if command -v pidstat &>/dev/null; then
  echo "  [OK]       pidstat - 进程级 CPU/上下文切换统计"
else
  echo "  [OPTIONAL] pidstat 未安装 (建议补齐: sysstat)"
  MISSING_APT_PKGS+=("sysstat")
fi

# 3. Recommended C++ benchmark & allocation utilities
echo "--------------------------------------------------"
echo "📦 推荐 C++ 微基准与内存剖析扩展（可选）:"
command -v taskset &>/dev/null \
  && echo "  [OK]       taskset - CPU 绑核隔离" \
  || echo "  [OPTIONAL] taskset 未找到 (util-linux)"

if [ -f /usr/include/benchmark/benchmark.h ] || pkg-config --exists benchmark 2>/dev/null; then
  echo "  [OK]       Google Benchmark (libbenchmark-dev)"
else
  echo "  [OPTIONAL] libbenchmark-dev 未安装 (Google Benchmark 正式微基准库)"
fi

for opt in "hyperfine:多轮 CLI 对比基准器" "heaptrack:轻量级堆分配/临时对象定位器"; do
  cmd="${opt%%:*}"
  desc="${opt#*:}"
  if command -v "$cmd" &>/dev/null; then
    echo "  [OK]       $cmd - $desc"
  else
    echo "  [OPTIONAL] $cmd 未安装 ($desc)"
  fi
done

echo "--------------------------------------------------"
echo "📊 主机即时快照: cores=$(nproc 2>/dev/null || echo '?'), $(uptime 2>/dev/null || true)"

NEED_ACTION=false
if [ "${#MISSING_CORE[@]}" -gt 0 ]; then
  NEED_ACTION=true
  echo "❌ 缺失核心检查工具: ${MISSING_CORE[*]}" >&2
fi
if [ "$PERF_READY" = false ] && [ "$CALLGRIND_READY" = false ]; then
  NEED_ACTION=true
  echo "❌ perf（受限/缺失）与 valgrind（callgrind）均不可用，无法完成 Q1 热点剖析" >&2
fi
if [ "$STRICT_PMU" = true ] && [ "$PERF_READY" = false ]; then
  NEED_ACTION=true
  echo "❌ --strict 模式要求硬件 perf PMU 可用 (当前 perf_event_paranoid=$PARANOID)" >&2
fi

if [ "$PERF_READY" = false ]; then
  echo ""
  echo "💡 如需启用硬件 perf 计数 (cycles/cache-misses/branch-misses)，请在宿主机执行:"
  echo "   sudo sysctl kernel.perf_event_paranoid=1"
fi

if [ "${#MISSING_APT_PKGS[@]}" -gt 0 ]; then
  UNIQUE_PKGS=$(printf '%s\n' "${MISSING_APT_PKGS[@]}" | awk '!seen[$0]++' | tr '\n' ' ')
  echo "💡 可选在宿主机安装缺失包:"
  echo "   sudo apt-get update && sudo apt-get install -y ${UNIQUE_PKGS}libbenchmark-dev hyperfine heaptrack"
fi

if [ "$NEED_ACTION" = true ]; then
  exit 1
fi

if [ "$PERF_READY" = false ]; then
  echo "⚠️  [DEGRADED PASS] 核心工具就绪（当前将以 callgrind + strace + objdump 替代硬件 perf）。"
else
  echo "✅ [PASS] 性能剖析与微基准环境完整就绪。"
fi
