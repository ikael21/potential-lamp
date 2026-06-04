# frozen_string_literal: true

class OperationContract < Dry::Validation::Contract
  params do
    required(:user_id).filled(:integer)
    required(:positions).array(:hash) do
      required(:id).filled(:integer)
      required(:price).filled(:integer)
      required(:quantity).filled(:integer)
    end
  end
end
