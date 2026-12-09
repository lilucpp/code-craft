#pragma once

#include <condition_variable>
#include <memory>
#include <mutex>
#include <utility>

namespace cpp_concurrency {

/**
 * @brief Thread-safe queue using fine-grained head/tail mutexes and a dummy node (C++17).
 */
template <typename T>
class ThreadSafeQueue {
 public:
  ThreadSafeQueue() : head_(std::make_unique<Node>()), tail_(head_.get()) {}

  ~ThreadSafeQueue() = default;
  ThreadSafeQueue(const ThreadSafeQueue &) = delete;
  ThreadSafeQueue &operator=(const ThreadSafeQueue &) = delete;
  ThreadSafeQueue(ThreadSafeQueue &&) = delete;
  ThreadSafeQueue &operator=(ThreadSafeQueue &&) = delete;

  void push(T new_value) {
    auto new_data = std::make_shared<T>(std::move(new_value));
    auto dummy_tail = std::make_unique<Node>();
    Node *const new_tail = dummy_tail.get();

    {
      const std::lock_guard<std::mutex> tail_lock(tail_mutex_);
      tail_->data = std::move(new_data);
      tail_->next = std::move(dummy_tail);
      tail_ = new_tail;
    }

    data_cond_.notify_one();
  }

  std::shared_ptr<T> wait_and_pop() {
    std::unique_ptr<Node> const old_head = wait_pop_head();
    return old_head->data;
  }

  bool try_pop(T &value) {
    const std::lock_guard<std::mutex> head_lock(head_mutex_);
    if (head_.get() == get_tail()) {
      return false;
    }
    value = std::move(*head_->data);
    pop_head();
    return true;
  }

  std::shared_ptr<T> try_pop() {
    const std::lock_guard<std::mutex> head_lock(head_mutex_);
    if (head_.get() == get_tail()) {
      return {};
    }
    std::unique_ptr<Node> const old_head = pop_head();
    return old_head->data;
  }

  [[nodiscard]] bool empty() {
    const std::lock_guard<std::mutex> head_lock(head_mutex_);
    return head_.get() == get_tail();
  }

 private:
  struct Node {
    std::shared_ptr<T> data;
    std::unique_ptr<Node> next;
  };

  std::mutex head_mutex_;
  std::unique_ptr<Node> head_;

  std::mutex tail_mutex_;
  Node *tail_{nullptr};

  std::condition_variable data_cond_;

  Node *get_tail() {
    const std::lock_guard<std::mutex> tail_lock(tail_mutex_);
    return tail_;
  }

  std::unique_ptr<Node> pop_head() {
    std::unique_ptr<Node> old_head = std::move(head_);
    head_ = std::move(old_head->next);
    return old_head;
  }

  std::unique_lock<std::mutex> wait_for_data() {
    std::unique_lock<std::mutex> head_lock(head_mutex_);
    data_cond_.wait(head_lock, [this] { return head_.get() != get_tail(); });
    return head_lock;
  }

  std::unique_ptr<Node> wait_pop_head() {
    const std::unique_lock<std::mutex> head_lock(wait_for_data());
    return pop_head();
  }
};

}  // namespace cpp_concurrency
