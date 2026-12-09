#pragma once

#include <atomic>
#include <memory>

namespace cpp_concurrency {

/**
 * @brief Lock-free-style concurrent stack with split reference counting (C++17).
 * Note: 16-byte `std::atomic<CountedNodePtr>` requires `-latomic` and is NOT `is_always_lock_free`
 * on GCC x86-64 (falls back to libatomic sharded locks). For true hardware lock-freedom, prefer
 * single-word tagged pointers or Hazard Pointers (`std::atomic<Node*>`).
 */
template <typename T>
class LockFreeStack {
 public:
  LockFreeStack() { head_.store(CountedNodePtr{0, nullptr}, std::memory_order_relaxed); }

  ~LockFreeStack() {
    while (pop()) {
    }
  }

  LockFreeStack(const LockFreeStack &) = delete;
  LockFreeStack &operator=(const LockFreeStack &) = delete;
  LockFreeStack(LockFreeStack &&) = delete;
  LockFreeStack &operator=(LockFreeStack &&) = delete;

  void push(const T &data) {
    auto node_owner = std::make_unique<Node>(std::make_shared<T>(data));
    const CountedNodePtr new_node{1, node_owner.get()};
    new_node.ptr->next_ = head_.load(std::memory_order_relaxed);

    while (!head_.compare_exchange_weak(new_node.ptr->next_, new_node, std::memory_order_release,
                                        std::memory_order_relaxed)) {
    }
    node_owner.release();
  }

  std::shared_ptr<T> pop() {
    CountedNodePtr old_head = head_.load(std::memory_order_relaxed);
    for (;;) {
      if (!increase_head_count(old_head)) {
        return {};
      }
      Node *const ptr = old_head.ptr;
      if (head_.compare_exchange_strong(old_head, ptr->next_, std::memory_order_relaxed)) {
        std::shared_ptr<T> res;
        res.swap(ptr->data_);
        release_ref(ptr, old_head.external_count - 2);
        return res;
      }
      release_ref(ptr, -1);
    }
  }

 private:
  class Node;

  struct CountedNodePtr {
    int external_count{0};
    Node *ptr{nullptr};
  };

  class Node {
   public:
    explicit Node(std::shared_ptr<T> item) : data_(std::move(item)) {}

   private:
    friend class LockFreeStack;
    std::shared_ptr<T> data_;
    std::atomic<int> internal_count_{0};
    CountedNodePtr next_;
  };

  std::atomic<CountedNodePtr> head_;

  static void release_ref(Node *ptr, int delta) {
    if (ptr->internal_count_.fetch_add(delta, std::memory_order_acq_rel) == -delta) {
      delete ptr;
    }
  }

  bool increase_head_count(CountedNodePtr &old_counter) {
    while (old_counter.ptr != nullptr) {
      CountedNodePtr new_counter = old_counter;
      ++new_counter.external_count;
      if (head_.compare_exchange_strong(old_counter, new_counter, std::memory_order_acquire,
                                        std::memory_order_relaxed)) {
        old_counter.external_count = new_counter.external_count;
        return true;
      }
    }
    return false;
  }
};

}  // namespace cpp_concurrency
