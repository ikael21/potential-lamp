# frozen_string_literal: true

class Operations::ProductTypes::Base
  include CallableConcern

  attr_reader :position, :product, :template

  def initialize(position:, product:, template:)
    @position = position
    @product = product
    @template = template
  end

  def call = raise NotImplementedError

  protected

  def type
    product.type.to_s
  end

  def product_modifier_bonus
    product.value.to_i / 100.0
  end

  def product_modifier_description
    product.value_description
  end

  def loyalty_discount
    template.bronze? ? 0.0 : template.discount / 100.0
  end

  def loyalty_cashback
    template.gold? ? 0.0 : template.cashback / 100.0
  end

  def base_price
    Money.new(position[:price] * position[:quantity] * 100)
  end
end
