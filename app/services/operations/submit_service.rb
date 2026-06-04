# frozen_string_literal: true

class Operations::SubmitService
  include CallableConcern

  Result = Data.define(:operation, :write_off, :check_summ, :cashback, :message) do
    def error? = false
  end

  ErrorResult = Data.define(:message) do
    def error? = true
  end

  InsufficientBonusError = Class.new(StandardError)

  attr_reader :user, :operation, :write_off

  def initialize(user, operation, write_off)
    @user = user
    @operation = operation
    @write_off = Money.new(write_off * 100)
  end

  def call
    return ErrorResult[message: 'Операция уже проведена!'] if operation.done

    DB.transaction(mode: :immediate) do
      locked_user = User[user.id]
      locked_operation = locked_user.operations_dataset[operation.id]

      allowed_write_off = Money.new(locked_operation.allowed_write_off)
      user_bonus = Money.new(locked_user.bonus * 100)

      has_insufficient_bonus = write_off > allowed_write_off || write_off > user_bonus
      raise InsufficientBonusError, 'Недостаточно баллов для списания!' if has_insufficient_bonus

      check_summ = Money.new(locked_operation.check_summ)
      cashback = Money.new(locked_operation.cashback * 100)
      check_summ_diff = check_summ - write_off
      user_bonus_diff = user_bonus - write_off + cashback

      locked_operation.update(check_summ: check_summ_diff.cents, done: true, write_off: write_off.cents)
      locked_user.update(bonus: user_bonus_diff.amount)

      Result[
        operation: locked_operation,
        write_off: write_off,
        check_summ: check_summ_diff,
        cashback: cashback,
        message: 'Данные успешно обработаны!'
      ]
    end
  rescue InsufficientBonusError => e
    ErrorResult[message: e.message]
  end
end
