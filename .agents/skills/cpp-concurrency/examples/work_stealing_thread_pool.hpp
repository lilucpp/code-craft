#pragma once

#include <atomic>
#include <cstddef>
#include <deque>
#include <functional>
#include <future>
#include <memory>
#include <mutex>
#include <thread>
#include <type_traits>
#include <utility>
#include <vector>

namespace cpp_concurrency {

/**
 * @brief Thread-safe double-ended queue supporting work-stealing.
 */
class WorkStealingQueue {
 public:
  WorkStealingQueue() = default;
  ~WorkStealingQueue() = default;
  WorkStealingQueue(const WorkStealingQueue &) = delete;
  WorkStealingQueue &operator=(const WorkStealingQueue &) = delete;
  WorkStealingQueue(WorkStealingQueue &&) = delete;
  WorkStealingQueue &operator=(WorkStealingQueue &&) = delete;

  void push(std::function<void()> data) {
    const std::lock_guard<std::mutex> lock(mutex_);
    deque_.push_front(std::move(data));
  }

  [[nodiscard]] bool empty() const {
    const std::lock_guard<std::mutex> lock(mutex_);
    return deque_.empty();
  }

  bool try_pop(std::function<void()> &res) {
    const std::lock_guard<std::mutex> lock(mutex_);
    if (deque_.empty()) {
      return false;
    }
    res = std::move(deque_.front());
    deque_.pop_front();
    return true;
  }

  bool try_steal(std::function<void()> &res) {
    const std::lock_guard<std::mutex> lock(mutex_);
    if (deque_.empty()) {
      return false;
    }
    res = std::move(deque_.back());
    deque_.pop_back();
    return true;
  }

 private:
  mutable std::mutex mutex_;
  std::deque<std::function<void()>> deque_;
};

/**
 * @brief Scalable Work-Stealing Thread Pool using C++20 std::jthread.
 */
class WorkStealingThreadPool {
 public:
  explicit WorkStealingThreadPool(std::size_t thread_count = 0) {
    if (thread_count == 0) {
      thread_count = std::thread::hardware_concurrency();
      if (thread_count == 0) {
        thread_count = 2;
      }
    }

    queues_.reserve(thread_count);
    for (std::size_t idx = 0; idx < thread_count; ++idx) {
      queues_.push_back(std::make_unique<WorkStealingQueue>());
    }

    threads_.reserve(thread_count);
    try {
      for (std::size_t idx = 0; idx < thread_count; ++idx) {
        threads_.emplace_back(&WorkStealingThreadPool::worker_thread, this, idx);
      }
    } catch (...) {
      done_.store(true, std::memory_order_relaxed);
      throw;
    }
  }

  ~WorkStealingThreadPool() { done_.store(true, std::memory_order_relaxed); }

  WorkStealingThreadPool(const WorkStealingThreadPool &) = delete;
  WorkStealingThreadPool &operator=(const WorkStealingThreadPool &) = delete;
  WorkStealingThreadPool(WorkStealingThreadPool &&) = delete;
  WorkStealingThreadPool &operator=(WorkStealingThreadPool &&) = delete;

  void run_pending_task() {
    Task task;
    if (pop_task_from_local_queue(task) || pop_task_from_other_thread_queue(task)) {
      task();
    } else {
      std::this_thread::yield();
    }
  }

  template <typename FunctionType, typename... Args>
  auto submit(FunctionType &&func, Args &&...args) -> std::future<std::invoke_result_t<FunctionType, Args...>> {
    using result_type = std::invoke_result_t<FunctionType, Args...>;

    auto task = std::make_shared<std::packaged_task<result_type()>>(
        [callable = std::forward<FunctionType>(func),
         ... captured = std::forward<Args>(args)]() mutable -> result_type {
          return std::invoke(std::move(callable), std::move(captured)...);
        });
    std::future<result_type> res = task->get_future();

    if (local_work_queue_ != nullptr) {
      local_work_queue_->push([task]() { (*task)(); });
    } else {
      queues_[0]->push([task]() { (*task)(); });
    }

    return res;
  }

 private:
  using Task = std::function<void()>;

  std::atomic<bool> done_{false};
  std::vector<std::unique_ptr<WorkStealingQueue>> queues_;
  std::vector<std::jthread> threads_;

  static inline thread_local WorkStealingQueue *local_work_queue_{nullptr};
  static inline thread_local std::size_t my_index_{0};

  void worker_thread(std::size_t my_index) {
    my_index_ = my_index;
    local_work_queue_ = queues_[my_index].get();

    while (!done_.load(std::memory_order_relaxed)) {
      run_pending_task();
    }
  }

  static bool pop_task_from_local_queue(Task &task) {
    return local_work_queue_ != nullptr && local_work_queue_->try_pop(task);
  }

  bool pop_task_from_other_thread_queue(Task &task) {
    const std::size_t count = queues_.size();
    for (std::size_t idx = 0; idx < count; ++idx) {
      const std::size_t victim = (my_index_ + idx + 1) % count;
      if (queues_[victim]->try_steal(task)) {
        return true;
      }
    }
    return false;
  }
};

}  // namespace cpp_concurrency
