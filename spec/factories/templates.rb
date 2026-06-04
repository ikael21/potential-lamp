# frozen_string_literal: true

FactoryBot.define do
  factory :template do
    name { Template::BRONZE }
    discount { 0 }
    cashback { 5 }

    trait :silver do
      name { Template::SILVER }
      discount { 5 }
      cashback { 5 }
    end

    trait :gold do
      name { Template::GOLD }
      discount { 15 }
      cashback { 0 }
    end
  end
end
