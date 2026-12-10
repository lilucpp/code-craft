#pragma once

#include <iostream>
#include <stdexcept>
#include <string>
#include <string_view>

namespace cpp_idioms {

class OrderAttorney;

/**
 * @brief Domain Entity demonstrating the Attorney-Client idiom.
 */
class Order {
 public:
  Order(std::string_view order_id, double amount) : order_id_(order_id), amount_(amount) {
    if (amount <= 0.0) {
      throw std::invalid_argument("Order amount must be positive.");
    }
  }

  [[nodiscard]] std::string_view get_id() const noexcept { return order_id_; }
  [[nodiscard]] double get_amount() const noexcept { return amount_; }
  [[nodiscard]] bool is_settled() const noexcept { return is_settled_; }

 private:
  friend class OrderAttorney;

  void mark_as_settled_by_audit() noexcept { is_settled_ = true; }

  [[nodiscard]] std::string get_internal_security_token() const { return "SECRET_TOKEN_" + order_id_; }

  std::string order_id_;
  double amount_;
  bool is_settled_{false};
  std::string sensitive_credit_card_hash_{"sha256_hash_987654321"};
};

/**
 * @brief Attorney class acting as a fine-grained access gatekeeper.
 */
class OrderAttorney {
 private:
  friend class PaymentAuditInspector;

  static void settle_order(Order &order) noexcept { order.mark_as_settled_by_audit(); }
};

/**
 * @brief External collaborator interacting with Order exclusively through OrderAttorney.
 */
class PaymentAuditInspector {
 public:
  static void audit_and_settle(Order &order) {
    if (order.get_amount() > 0.0) {
      OrderAttorney::settle_order(order);
    }
  }
};

/**
 * @brief Abstract Base Class demonstrating the Non-Virtual Interface (NVI) idiom.
 */
class PaymentProcessor {
 public:
  PaymentProcessor() = default;
  PaymentProcessor(const PaymentProcessor &) = delete;
  PaymentProcessor &operator=(const PaymentProcessor &) = delete;
  PaymentProcessor(PaymentProcessor &&) = delete;
  PaymentProcessor &operator=(PaymentProcessor &&) = delete;
  virtual ~PaymentProcessor() = default;

  bool process_transaction(Order &order) {
    if (order.is_settled()) {
      throw std::logic_error("Cannot re-process an already settled order.");
    }

    std::cout << "[NVI Pre-Condition] Validating order: " << order.get_id() << '\n';
    const bool success = do_process_transaction(order);
    if (success) {
      std::cout << "[NVI Post-Condition] Order " << order.get_id() << " succeeded.\n";
    } else {
      std::cerr << "[NVI Post-Condition] Order " << order.get_id() << " failed!\n";
    }
    return success;
  }

 private:
  [[nodiscard]] virtual bool do_process_transaction(Order &order) = 0;
};

/**
 * @brief Concrete derived implementation overriding private virtual hook.
 */
class CreditCardProcessor final : public PaymentProcessor {
 private:
  [[nodiscard]] bool do_process_transaction(Order &order) override {
    std::cout << "  -> Charging $" << order.get_amount() << " via Credit Card Gateway\n";
    return true;
  }
};

}  // namespace cpp_idioms
