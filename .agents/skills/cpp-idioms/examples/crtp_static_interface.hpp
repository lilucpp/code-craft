#pragma once

#include <cstddef>
#include <span>
#include <string_view>

namespace cpp_idioms {

/**
 * @brief CRTP Base Class providing static polymorphism for Stream Writers (C++20).
 */
template <typename Derived>
class DataStreamWriter {
 public:
  void write(std::span<const std::byte> bytes) { underlying().do_write(bytes); }

  void write_string(std::string_view text) {
    auto bytes = std::as_bytes(std::span(text.data(), text.size()));
    write(bytes);
  }

  [[nodiscard]] std::size_t bytes_written() const noexcept { return underlying().do_bytes_written(); }

 protected:
  DataStreamWriter() = default;
  DataStreamWriter(const DataStreamWriter &) = default;
  DataStreamWriter &operator=(const DataStreamWriter &) = default;
  DataStreamWriter(DataStreamWriter &&) noexcept = default;
  DataStreamWriter &operator=(DataStreamWriter &&) noexcept = default;
  ~DataStreamWriter() = default;

 private:
  [[nodiscard]] Derived &underlying() noexcept { return static_cast<Derived &>(*this); }

  [[nodiscard]] const Derived &underlying() const noexcept { return static_cast<const Derived &>(*this); }
};

/**
 * @brief Stateless compression policy demonstrating C++20 [[no_unique_address]] EBO.
 */
struct NoOpCompressionPolicy {
  void compress() const noexcept {}
};

/**
 * @brief Concrete CRTP Implementation.
 */
class MemoryStreamWriter final : public DataStreamWriter<MemoryStreamWriter> {
 public:
  void do_write(std::span<const std::byte> bytes) {
    total_bytes_ += bytes.size();
    policy_.compress();
  }

  [[nodiscard]] std::size_t do_bytes_written() const noexcept { return total_bytes_; }

 private:
  std::size_t total_bytes_{0};
  [[no_unique_address]] NoOpCompressionPolicy policy_{};
};

}  // namespace cpp_idioms
