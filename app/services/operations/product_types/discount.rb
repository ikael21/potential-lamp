# frozen_string_literal: true

class Operations::ProductTypes::Discount < Operations::ProductTypes::Base
  MAX_DISCOUNT_PERCENT = 1.0

  def call
    discount_percent = [loyalty_discount + product_modifier_bonus, MAX_DISCOUNT_PERCENT].min
    discount_summ = base_price * discount_percent
    discounted = base_price - discount_summ
    cashback = discounted * loyalty_cashback

    position.merge(
      type: type,
      value: (product_modifier_bonus * 100).round(2),
      type_desc: product_modifier_description,
      discount_percent: (discount_percent * 100).round(2),
      discount_summ: discount_summ,
      subtotal: discounted,
      cashback: cashback
    )
  end
end
