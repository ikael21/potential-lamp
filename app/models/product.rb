# frozen_string_literal: true

class Product < Sequel::Model
  plugin :enum

  INCREASED_CASHBACK = 'increased_cashback'
  DISCOUNT = 'discount'
  NOLOYALTY = 'noloyalty'

  enum :type, {
    increased_cashback: INCREASED_CASHBACK,
    discount: DISCOUNT,
    noloyalty: NOLOYALTY
  }

  def value
    self[:value].to_i
  end

  def value_description
    {
      increased_cashback: "Дополнительный кэшбек #{value}%",
      discount: "Дополнительная скидка #{value}%",
      noloyalty: 'Не участвует в системе лояльности'
    }[type]
  end
end
