# frozen_string_literal: true

class Operations::CalculationSerializer
  include SerializableConcern

  def initialize(result)
    @result = result
  end

  def serialize
    {
      status: 200,
      user: user_payload,
      operation_id: result.operation.id,
      summ: result.total_price.to_f,
      positions: positions_payload,
      discount: discount_payload,
      cashback: cashback_payload
    }
  end

  private

  attr_reader :result

  def user_payload
    {
      id: result.user.id,
      template_id: result.user.template_id,
      name: result.user.name,
      bonus: result.user.bonus.to_f.to_s
    }
  end

  def positions_payload
    position_attrs = %i[id price quantity type value type_desc discount_percent discount_summ]

    result.positions.map do |position|
      position.slice(*position_attrs).tap do |hash|
        hash[:discount_summ] = hash[:discount_summ].to_f
      end
    end
  end

  def discount_payload
    {
      summ: result.total_discount_summ.to_f,
      value: "#{result.discount_percent}%"
    }
  end

  def cashback_payload
    {
      existed_summ: result.user.bonus.to_f,
      allowed_summ: result.allowed_write_off.to_f,
      value: "#{result.cashback_percent}%",
      will_add: result.operation.cashback.to_i
    }
  end
end
