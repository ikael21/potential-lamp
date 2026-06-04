# frozen_string_literal: true

class Operations::ProductTypes::Noloyalty < Operations::ProductTypes::Base
  def call
    position.merge(
      type: type,
      value: nil,
      type_desc: product_modifier_description,
      discount_percent: 0.0,
      discount_summ: Money.new(0),
      subtotal: base_price,
      cashback: Money.new(0),
      noloyalty: true
    )
  end
end
