#pragma once

#include <iostream>
#include <memory>
#include <string>
#include <type_traits>
#include <utility>

namespace cpp_idioms {

/**
 * @brief Non-intrusive polymorphic wrapper implementing Type Erasure (C++20).
 */
class AnyDrawable {
 public:
  template <typename T>
    requires(!std::is_same_v<std::decay_t<T>, AnyDrawable>)
  explicit AnyDrawable(T value) : concept_(std::make_unique<Model<T>>(std::move(value))) {}

  AnyDrawable(const AnyDrawable &other) : concept_(other.concept_ ? other.concept_->clone() : nullptr) {}

  AnyDrawable &operator=(const AnyDrawable &other) {
    if (this != &other) {
      concept_ = other.concept_ ? other.concept_->clone() : nullptr;
    }
    return *this;
  }

  AnyDrawable(AnyDrawable &&other) noexcept = default;
  AnyDrawable &operator=(AnyDrawable &&other) noexcept = default;
  ~AnyDrawable() = default;

  void draw() const {
    if (concept_) {
      concept_->do_draw();
    }
  }

  [[nodiscard]] explicit operator bool() const noexcept { return concept_ != nullptr; }

 private:
  class Concept {
   public:
    Concept() = default;
    Concept(const Concept &) = delete;
    Concept &operator=(const Concept &) = delete;
    Concept(Concept &&) = delete;
    Concept &operator=(Concept &&) = delete;
    virtual ~Concept() = default;

    virtual void do_draw() const = 0;
    [[nodiscard]] virtual std::unique_ptr<Concept> clone() const = 0;
  };

  template <typename T>
  class Model final : public Concept {
   public:
    explicit Model(T val) : value_(std::move(val)) {}

    void do_draw() const override { value_.draw(); }

    [[nodiscard]] std::unique_ptr<Concept> clone() const override { return std::make_unique<Model<T>>(value_); }

   private:
    T value_;
  };

  std::unique_ptr<Concept> concept_;
};

class Circle {
 public:
  explicit Circle(double radius) : radius_(radius) {}

  void draw() const { std::cout << "Drawing Circle with radius: " << radius_ << '\n'; }

 private:
  double radius_;
};

struct Dimensions {
  double width;
  double height;
};

class Rectangle {
 public:
  explicit Rectangle(Dimensions dims) : dims_(dims) {}

  void draw() const { std::cout << "Drawing Rectangle: " << dims_.width << " x " << dims_.height << '\n'; }

 private:
  Dimensions dims_;
};

class TextLabel {
 public:
  explicit TextLabel(std::string text) : text_(std::move(text)) {}

  void draw() const { std::cout << "Rendering TextLabel: \"" << text_ << "\"\n"; }

 private:
  std::string text_;
};

}  // namespace cpp_idioms
