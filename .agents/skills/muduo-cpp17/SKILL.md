---
name: muduo-cpp17
description: >-
  Guides C++17 server, networking, and KISS-oriented concurrent programming in the style of Shuo Chen's muduo and "Linux Multithreaded Server Programming".
  Use when designing C++17 network/server systems, applying One Loop Per Thread (Reactor), Object-Based callbacks, weak_ptr lifetime guards, Copy-on-Write synchronization, or writing muduo-style C++ code.
  基于陈硕《Linux 多线程服务端编程》与 muduo 工程实践的 C++17 服务端架构与 KISS 编码风格专家技能。
  当用户要求编写 C++17 服务端/网络程序、采用 One Loop Per Thread 模型、使用基于对象（Object-Based）回调取代虚函数、落实线程封闭与极简同步原语、或按 muduo 风格设计与审查 C++ 代码时触发。
---

# Muduo 风格 C++17 服务端与 KISS 工程指南

核心哲学是**“工程减法”**：以线程封闭消解锁竞争，以具体类 + `std::function`/初始化捕获 Lambda 取代重度继承与虚函数。常规禁用（`recursive_mutex`、`std::bind`、C 强转、单参隐式构造）由 `cpp-code-quality` 门禁（`.clang-tidy` / `ast-grep`）机械强制；仅构建底层无锁结构或高并发原子序时切入 `cpp-concurrency`。

## 1. 线程封闭与极简同步

1. **One Loop Per Thread**：连接与状态归属固定 IO 线程，入口调用 `assertInLoopThread()`；`runInLoop()` 同线程直接执行，跨线程经 `queueInLoop()` 入队。
   - **出锁执行与不漏唤醒**：`doPendingFunctors()` 在短锁内将 `pendingFunctors_` `swap()` 至局部 `std::vector`，**解锁后再逐个执行**（防持锁调未知回调死锁、避免阻塞其他线程入队）；当 `(!isInLoopThread() || callingPendingFunctors_)` 时均须 `eventfd` 唤醒，防止当前已退出 `poll()` 时新任务导致下一轮 `poll()` 永久阻塞。
   - **延迟自毁**：连接关闭并从管理表摘除后，将持有 `std::shared_ptr<TcpConnection>` 的销毁闭包经 `queueInLoop()` 投回所属 loop，确保 `Channel::handleEvent()` 调用栈完全退出后再析构。
2. **用 `mutex` + 谓词 `wait(lk, pred)` 与 `shared_ptr` CoW 替代读写锁与信号量**：自定义命名的条件变量（如 `notEmpty_`）会绕过 `ast-grep` 启发式规则，所有 `wait()` 必须传谓词防伪唤醒与信号丢失。CoW 读端短锁内拷贝局部 `std::shared_ptr<const T>` 后锁外读；写端加锁生成新副本修改并替换指针。
   - **关键陷阱**：C++17 已废弃 `unique()`；若改用 `use_count() == 1` 判断原地写，**前提是所有读写受同一锁保护且外部绝无 `weak_ptr`**（`weak_ptr::lock()` 可并发提升计数）——无法保证时一律拷贝新副本替换。
3. **双缓冲（Double Buffering）异步日志**：前端持 `currentBuffer_`、`nextBuffer_` 与队列 `buffers_`，后端备两块复用缓冲与 `buffersToWrite`；锁内仅 `memcpy` 或交换指针，批量落盘与内存回收全在锁外，队列堆积超阈值时主动丢弃防 OOM。

## 2. 所有权与异步生命期守卫

- **值语义 vs 实体语义**：值数据可拷贝、生命周期自包含；连接/线程池/句柄等唯一实体 `= delete` 拷贝，绝不在构造中泄露 `this` 或调 `shared_from_this()`，也绝不用成员 `mutex` 保护析构。
- **弱引用守卫（`Channel::tie` / `WeakCallback`）**：定时器、异步回调与对象池定制删除器禁止强持有宿主 `shared_ptr` 或裸 `this`，统一转存 `std::weak_ptr` 并在调用前 `lock()`：

```cpp
template <typename Class, typename MemFn>
auto makeWeakCallback(const std::shared_ptr<Class> &obj, MemFn func) {
  return [weak = std::weak_ptr<Class>(obj), func](auto &&...args) {
    if (auto self = weak.lock()) { std::invoke(func, self.get(), std::forward<decltype(args)>(args)...); }
  };
}
```

## 3. Object-Based、编译防火墙与链接注入

- **克制虚函数与 `.so` ABI**：对外接口用具体类 + `std::function` 或移动初始化捕获 Lambda（`[self = shared_from_this(), buf = std::move(data)]`），仅封闭内部多态（如 `Poller`）用虚函数；若对外分发稳定 `.so`，采用不含虚函数的 `pimpl` 或纯 C ABI（避免 vtable 偏移破坏二进制兼容）。
- **编译防火墙**：公开头文件只放前向声明与 `std::unique_ptr<Impl>`，**头文件声明 `~Foo();` 并在 `.cc` 中 out-line 定义 `= default`**；每个 `.cc` 首行 `#include` 对应 `.h` 由编译器校验头文件自给自足。
- **链接期系统调用隔离**：参考 `SocketsOps` 将底层 OS 调用集中至独立 `namespace` 自由函数；单元测试链接 Mock `.cc` 替换实现，既无虚表开销也不劫持第三方库（如 SQLite）的 libc 调用。
- **C++17 增量边界**：向 C API 传 `\0` 结尾串时保留轻量 `StringArg`（`std::string_view` 不保证空结尾）；仅在 CI 启用 Clang `-Wthread-safety` 时为 `std::mutex` 包薄壳承载 `GUARDED_BY`/`REQUIRES`；非数值类型慎用运算符重载，以保证重构时的全局精确检索。

## 4. Linux 多线程系统编程红线

- **严禁运行期直接 `fork()`**：多线程下 `fork()` 只复制调用线程，其他线程持有的 `malloc`/日志锁在子进程中永久锁定导致死锁；改用 `posix_spawn()`，或 `fork()` 后仅调 async-signal-safe 函数并立即 `execve()`。
- **信号收敛与 `eventfd`/`timerfd`/`signalfd`**：启动工作线程前用 `pthread_sigmask` 屏蔽信号，由专用线程 `sigwait()` 或用 `signalfd()` 转为可读事件纳入统一 Reactor 事件循环。
- **线程 ID 与底层纪律**：将 `syscall(SYS_gettid)` 缓存至 `thread_local`（不用 `pthread_t` 作日志全局 ID）；高频日志避开 `iostream`（粘滞格式标志 + 流锁开销），用定长缓冲/`snprintf`/`fmt`；**严禁重载全局 `::operator new()`**（防冲突 `jemalloc`/`tcmalloc`，按需用类作用域或 Allocator）；推荐编译门禁 `-Werror -Wconversion -Wshadow -Woverloaded-virtual` 及关键返回值 `[[nodiscard]]`。
