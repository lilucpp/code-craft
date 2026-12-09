---
name: secure-cpp
description: >-
  Guides secure C and C++ coding, vulnerability mitigation, banned-API replacement, and security code auditing based on Robert C. Seacord's Secure Coding in C and C++ (2nd Ed), SEI CERT C/C++, Microsoft SDL, and OpenSSF Hardening Guidelines.
  Use when writing C/C++ code handling untrusted inputs, replacing unsafe C APIs, preventing buffer overflows, UAF, integer overflows, format string or TOCTOU bugs, auditing C/C++ vulnerabilities, or configuring compiler hardening.
  基于 Robert C. Seacord《Secure Coding in C and C++ (第2版)》、SEI CERT 规范、Microsoft SDL 与 OpenSSF 加固指南的 C/C++ 安全编码与漏洞审计专家技能。
  当用户要求编写高安全边界 C/C++ 代码、替换高危禁用函数、防御内存破坏/整数溢出/格式化字符串/TOCTOU 等安全漏洞、进行安全代码审查或配置编译期安全加固时触发。包含“主动防御设计”与“漏洞诊断审计”双重引擎。
---

# C/C++ 安全编码与漏洞防御指南

专注不可信输入边界（网络包、文件解析、CLI、环境变量）、整型/内存破坏利用链与编译期纵深加固；常规 RAII/并发/测试流由 `effective-cpp`、`cpp-concurrency`、`cpp-testing` 覆盖。`cpp-banned-c-api`（`gets/strcpy/strcat/strncpy/strncat/sprintf/system/popen/fork/rand/alloca/atoi/strtok/...`）、`cpp-ignored-fs-error-code` 及启发式密钥/边界规则由 `cpp-code-quality`（`ast-grep` + `.clang-tidy cert-*`）门禁拦截，`gitleaks` 负责密钥与隐私路径扫描；未约束变量名与语义污点仍需人工防线。

## 1. 主动安全防御六条红线

1. **门禁盲区 API 与底层边界**：
   - 禁无宽度 `%s`（`scanf`/`sscanf`/`fscanf`）；C 拷贝/格式化首选 `snprintf(dst, sizeof(dst), ...)` 并校验截断（`n < 0 || static_cast<size_t>(n) >= sizeof(dst)`）。C 整数解析调 `strtol` 前须置 `errno = 0`，并校验 `endptr != str && *endptr == '\0' && errno != ERANGE`（C++17 用 `std::from_chars`）。加密 Token/密钥用 OS CSPRNG（`getrandom`/`BCryptGenRandom`），非加密用 `std::mt19937` + `std::random_device`。
   - `memcpy`/`memmove(dst, src, n)` 必须校验 `dst != nullptr && src != nullptr`（即使 `n == 0` 传空指针也是 UB），且 `n <= dst_rem && n <= src_rem`；重叠区间必用 `memmove` 或 `std::copy`。
   - `realloc` 严禁自赋值 `p = realloc(p, sz)`（失败返回 `NULL` 致原指针泄漏），必用临时指针承接；堆/栈分配前校验 `0 < size <= MAX_ALLOC_BYTES`（`malloc(0)` 行为由实现定义）。
2. **字符串与敏感内存**：
   - 传给 C API 时，`std::string` 需防内嵌 `\0` 截断攻击；`std::string_view` 不保证 `\0` 结尾且不拥有内存，严禁把 `.data()` 直接喂给期望 C 串的系统调用；接口边界 C++17 用 `(const T *, size_t)` / `string_view`，C++20 起优先用 `std::span`。
   - 释放裸指针后作用域未尽即置 `nullptr`；释放密钥/口令前在 Linux/BSD 用 `explicit_bzero`（Windows `SecureZeroMemory`，`memset_s` 在 glibc 默认未提供，无原语时用 `volatile` 指针擦除；自定义命名如 `buf` 会绕过 `ast-grep`，严禁用普通 `memset` 防 `-O2` 死存储消除 DSE）。
3. **整型安全与指针控制流**：
   - 严禁依赖有符号溢出回绕校验（`a + b < a` 在有符号 UB 下会被编译器直接删除）及混合有符号/无符号长度比较（如负 `int` 转超大 `size_t`）；分配算术与索引表分发 `handlers[cmd_id]` 必须在运算前校验（`__builtin_mul_overflow` / `a > MAX - b` / 无符号 `cmd_id < std::size(handlers)`）。
   - 结构体禁止将固定字符数组置于函数指针/状态标志之前，避免邻接溢出直写控制流。
4. **格式化串与命令/信号安全**：
   - 格式化串必须为编译期常量字面量；C++20 用 `std::format`，严禁将外部字符串传入运行期 `std::vformat` 或 `printf`/`syslog` 首参。
   - 进程执行用 `posix_spawn()` / `execve()` 参数数组绕过 Shell 并清理不可信 `PATH`/`LD_PRELOAD`；POSIX 信号回调只允许设 `volatile sig_atomic_t`/lock-free `atomic` 或写 1 字节到 `self-pipe`/`eventfd`，严禁 `malloc`/`printf`/加锁/抛异常。
5. **文件 I/O、TOCTOU 与目录穿越**：
   - 禁止 `access()`/`stat()` 后再 `open()`；统一使用目录句柄逐级 `openat(dirfd, name, O_NOFOLLOW | O_CREAT | O_EXCL, 0600)` + `fstat(fd)` 校验 `S_ISREG`，临时文件仅用 `mkstemp()`/`O_TMPFILE`。
   - 目录穿越禁止仅检查 `".."`；先对候选路径与根目录同时 `weakly_canonical`（或 `realpath`），再求 `auto rel = cand.lexically_relative(root);`，**必须同时校验 `!rel.empty() && *rel.begin() != ".."`**（防相对路径返回空串绕过及 `/var/app_secret` 误匹配 `/var/app`，同时避免前缀字符串误杀 `..hidden` 文件名）。
6. **OpenSSF 编译、链接与标准库加固基线**：
   - **Release 编译/链接**：`-Wall -Wextra -Werror=format-security -Wconversion -fstack-protector-strong -fstack-clash-protection -ftrivial-auto-var-init=zero -O2 -D_FORTIFY_SOURCE=3 -fPIE -pie -Wl,-z,relro,-z,now -Wl,-z,noexecstack`（纯 C 源码追加 `-Werror=implicit-function-declaration`；glibc `< 2.34` 用 `=2`）。
   - **CFI 与硬化标准库**：Clang `-fsanitize=cfi -flto -fvisibility=hidden`（跨动态库追加 `-fsanitize-cfi-cross-dso`，GCC x86_64 用 `-fcf-protection`）；libstdc++ 开启 `-D_GLIBCXX_ASSERTIONS`，libc++ 18+ 开启 `-D_LIBCPP_HARDENING_MODE=_LIBCPP_HARDENING_MODE_EXTENSIVE`；Sanitizer 审计构建与 Release `_FORTIFY_SOURCE` 分离，使用 `-fsanitize=address,undefined,signed-integer-overflow,unsigned-integer-overflow -fno-omit-frame-pointer -O1 -g`。

## 2. 安全代码审计四步流

1. **确定性扫描**：先运行 `./.agents/skills/cpp-code-quality/scripts/run_check.sh --mode=all --tool=ast-grep` 与 `--tool=gitleaks`，再人工扫盲区（`%s` 格式读取、`std::vformat`、路径拼接与系统调用）。
2. **污点追踪**：从 `argv`/`getenv`/`recv`/`read`/文件头追踪外部长度、计数与索引，核查至 `memcpy`/`malloc`/`reserve`/数组下标前是否经过符号位转换、整型截断或回绕。
3. **生命周期与竞争**：排查早退/异常分支 UAF、Double-Free、`access+open` TOCTOU 窗口与非 async-signal-safe 信号回调。
4. **结构化报告**：每条发现按 **`[严重级别] 漏洞类型 (CWE / CERT) + 位置 + 触发机理 + 最小修复 Diff`** 输出，并附带 Sanitizer 复现编译命令。
