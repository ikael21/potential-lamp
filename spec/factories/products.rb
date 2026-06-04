# frozen_string_literal: true

FactoryBot.define do
  factory :product do
    name { 'Test Product' }
    type { nil }
    value { nil }

    trait :discount do
      type { Product::DISCOUNT }
      value { '15' }
    end

    trait :increased_cashback do
      type { Product::INCREASED_CASHBACK }
      value { '10' }
    end

    trait :noloyalty do
      type { Product::NOLOYALTY }
    end
  end
end
