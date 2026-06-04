# frozen_string_literal: true

class Operation < Sequel::Model
  many_to_one :user

  def before_create
    self.check_summ ||= 0

    self.cashback ||= 0
    self.cashback_percent ||= 0

    self.discount ||= 0
    self.discount_percent ||= 0

    self.done = false if done.nil?

    super
  end
end
