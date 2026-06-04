# frozen_string_literal: true

class Operations::PositionProcessorService
  include CallableConcern

  PRODUCT_TYPES = {
    default: Operations::ProductTypes::Default,
    discount: Operations::ProductTypes::Discount,
    increased_cashback: Operations::ProductTypes::IncreasedCashback,
    noloyalty: Operations::ProductTypes::Noloyalty
  }.freeze

  def initialize(position:, template:)
    @position = position
    @template = template
    @product = Product[position[:id]]
  end

  def call
    product_type = @product&.type || :default

    PRODUCT_TYPES[product_type].call(position: @position, product: @product, template: @template)
  end
end
