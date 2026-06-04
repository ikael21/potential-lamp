# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    name { 'Test User' }
    bonus { 1000 }
    template
  end
end
