# frozen_string_literal: true

class Operations::ProductTypes::Default < Operations::ProductTypes::Base
  def call
    discount_summ = base_price * loyalty_discount
    discounted = base_price - discount_summ
    cashback = discounted * loyalty_cashback

    position.merge(
      type: nil,
      value: nil,
      type_desc: nil,
      discount_percent: (loyalty_discount * 100).round(2),
      discount_summ: discount_summ,
      subtotal: discounted,
      cashback: cashback
    )
  end
end
