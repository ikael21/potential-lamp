# frozen_string_literal: true

class Operations::ProductTypes::IncreasedCashback < Operations::ProductTypes::Base
  def call
    cashback_percent = loyalty_cashback + product_modifier_bonus
    discount_summ = base_price * loyalty_discount
    discounted = base_price - discount_summ
    cashback = discounted * cashback_percent

    position.merge(
      type: type,
      value: (product_modifier_bonus * 100).round(2),
      type_desc: product_modifier_description,
      discount_percent: (loyalty_discount * 100).round(2),
      discount_summ: discount_summ,
      subtotal: discounted,
      cashback: cashback
    )
  end
end
