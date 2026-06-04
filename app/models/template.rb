# frozen_string_literal: true

class Template < Sequel::Model
  plugin :enum

  one_to_many :users

  BRONZE = 'Bronze'
  SILVER = 'Silver'
  GOLD = 'Gold'

  enum :name, {
    bronze: BRONZE,
    silver: SILVER,
    gold: GOLD
  }
end
