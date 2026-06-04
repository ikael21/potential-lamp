# frozen_string_literal: true

class Operations::SubmitSerializer
  include SerializableConcern

  def initialize(result)
    @result = result
  end

  def serialize
    {
      status: 200,
      message: result.message,
      operation: operation_payload
    }
  end

  private

  attr_reader :result

  def operation_payload
    {
      user_id: result.operation.user_id,
      cashback: result.cashback.amount.to_i,
      cashback_percent: result.operation.cashback_percent.to_f,
      discount: Money.new(result.operation.discount).to_f,
      discount_percent: result.operation.discount_percent.to_f.to_s,
      write_off: result.write_off.to_f,
      check_summ: result.check_summ.to_f
    }
  end
end
