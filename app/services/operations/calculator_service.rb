# frozen_string_literal: true

class Operations::CalculatorService
  include CallableConcern

  Result = Data.define(
    :user,
    :operation,
    :positions,
    :total_price,
    :total_discount_summ,
    :allowed_write_off,
    :discount_percent,
    :cashback_percent
  )

  attr_reader :user, :positions, :template
  attr_accessor :result_positions, :total_price, :total_discount_summ, :total_cashback, :noloyalty_sum

  def initialize(user, positions)
    @user = user
    @positions = positions
    @template = @user.template

    @result_positions = []
    @total_price = Money.new(0)
    @total_discount_summ = Money.new(0)
    @total_cashback = Money.new(0)
    @noloyalty_sum = Money.new(0)
  end

  def call
    positions.each do |position|
      result = Operations::PositionProcessorService.call(position: position, template: template)

      self.total_price += result[:subtotal]
      self.total_discount_summ += result[:discount_summ]
      self.total_cashback += result[:cashback]
      self.noloyalty_sum  += result[:subtotal] if result[:noloyalty]

      result_positions << result
    end

    operation = create_operation

    Result[
      user: user,
      operation: operation,
      positions: result_positions,
      total_price: total_price,
      total_discount_summ: total_discount_summ,
      allowed_write_off: total_price - noloyalty_sum,
      discount_percent: discount_percent,
      cashback_percent: cashback_percent
    ]
  end

  private

  def discount_percent
    total_base = total_price + total_discount_summ

    total_base.zero? ? 0 : ((total_discount_summ / total_base) * 100.0).round(2)
  end

  def cashback_percent
    total_price.zero? ? 0 : ((total_cashback / total_price) * 100.0).round(2)
  end

  def create_operation
    Operation.create(
      user_id: @user.id,
      check_summ: total_price.cents,
      discount: total_discount_summ.cents,
      discount_percent: discount_percent,
      cashback: total_cashback.to_f.floor,
      cashback_percent: cashback_percent,
      allowed_write_off: (total_price - noloyalty_sum).cents
    )
  end
end
