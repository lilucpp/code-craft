---
name: benchmark-checklist
description: >-
  Vets performance measurements (limiter, tuning, hardware limits, errors, repeatability, relevance, and DCE/whether work happened) before acting on or reporting numbers.
  Use when running C++ or systems benchmarks, comparing implementations, or reporting performance speedups or regressions.
  C++/系统性能基准测试与加速比核验技能（适配自 cursor/plugins/pstack）。当用户要求编写或审校微基准测试、对比两套实现性能、报告加速比/回归结论、或排查基准虚假优化与环境噪声时触发。
---

# Benchmark checklist

*(Adapted from `cursor/plugins/pstack` by Lauren Tan / `@poteto`, MIT License.)*

Use this when you produce a performance number: a PR's before and after, a regression claim, a benchmark harness, or a library or config choice. Answer each question with evidence from a run, not a guess about the code.

For a quick ballpark the user asked for, one run is enough. Still check questions 4 and 7, and say that it is one run. Skip the rest unless that run looks wrong. A choice between options is never a ballpark.

## Before you run anything

- Run [`./scripts/env_check.sh`](./scripts/env_check.sh) first (`uptime`, `nproc`, `objdump`, `strace`, `perf` PMU permissions via `/proc/sys/kernel/perf_event_paranoid`, `valgrind` fallback, optional `libbenchmark-dev`/`hyperfine`/`heaptrack`). Never run interactive `sudo`; if `perf` is blocked by `perf_event_paranoid` or core tools are missing, inform the user with the printed host command and fall back to `valgrind --tool=callgrind` + `strace` + `objdump`.
- Write down the claim you expect to make, in the words you would ship ("export is 30% faster at p50 on the 60k-row dataset"). The questions test that sentence.
- Read the measurement script. Note what it times, counts, and ignores.
- Check the load average with `uptime` and the core count with `nproc`. If the machine is busy, find out what is running. If you cannot stop it, interleave the sides so both see the same noise, and say so in the report.

## The questions

1. **Why not double?** Name the limiter. Profile in a run you do not report, because profilers and tracers slow the work down. Use CPU per process (`top`, `pidstat`), a runtime profiler (`perf`, `callgrind`), I/O wait, and syscall counts (`strace -c` on Linux), then map the hot spot to source. Watch the load generator too: if it saturates first, you measured the load generator. If a change did not move the number, the limiter explains why, so find it before you call the change useless.
2. **Was it tuned?** Run every side the way production runs it: release builds (`-O2`/`-O3`), production flags and env, batching and transaction settings, `reserve()`/capacity sizing, connection pools, caches as warm or cold as production sees them, and the same versions and data. If one side runs on defaults, you compared configurations, not implementations. A limiter that is a setting (a commit per row, a debug build, a missing index/reserve) means that side is untuned. Tune it and measure again before you pick a winner. If you cannot tune it, do not pick a winner from that run. When the user is choosing what to adopt, narrowing the claim to the code as it ships today does not fix this, because they adopt the option, not today's settings.
3. **Did it break limits?** Do the arithmetic. Compare bytes per second with disk and network bandwidth, operations per second times cost per operation with your cores, and the time saved with the time the changed piece took. Removing a piece that takes 10% of the run can make the run at most about 11% faster. A result past a limit measured something other than the work, such as a cache, a no-op, or a bug.
4. **Did it error?** Count failures and non-success responses, and check that outputs are correct, not just present. Rejections are often fast, and timeouts and retries are slow. If the script does not count errors, add the count.
5. **Does it reproduce?** Run each side at least 5 times, alternating (A, B, A, B, and so on) so warmup, lazy initialization, caches, and drift favor neither. Report the median and range. A gap smaller than the run-to-run variation is no measurable difference. When the call is close, use a rank-sum test or the harness's own statistics.
6. **Does it matter?** Next to any micro result, measure the end-to-end path a user waits on, with realistic data sizes and concurrency, and report the micro result as a share of the whole. A helper that takes 1% of a request can make the request at most 1% faster, however fast the helper gets.
7. **Did it even happen?** Confirm the work ran inside the timed region: the request reached the server, the rows were written, the bytes were read, and the code used the result (`DoNotOptimize` / assembly check via `objdump -d`). Lazy code and DCE (results the compiler can discard) produce numbers for work that never happened.

## Report

- Lead with the verdict: faster, slower, no measurable difference, or inconclusive.
- Give the number with its unit, the run count, the range, and the limiter. For example, "p50 41 ms -> 33 ms, median of 7 runs per side, range 32 to 35 ms after, bound by JSON parsing on one core."
- Call the verdict inconclusive when you claim a difference but cannot name the limiter, when a side ran untuned, or when you could not check questions 4 and 7. Name the gap.
- Keep a PR body to one primary number. Put the runs, range, and limiter evidence in a linked artifact or notes file.
