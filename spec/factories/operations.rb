# frozen_string_literal: true

FactoryBot.define do
  factory :operation do
    association :user
    check_summ { 100_000 }
    cashback { 0 }
    cashback_percent { 0 }
    discount { 0 }
    discount_percent { 0 }
    done { false }
    allowed_write_off { 100_000 }
    write_off { 0 }

    trait :done do
      done { true }
    end
  end
end
