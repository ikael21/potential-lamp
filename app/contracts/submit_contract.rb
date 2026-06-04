# frozen_string_literal: true

class SubmitContract < Dry::Validation::Contract
  params do
    required(:user).hash do
      required(:id).filled(:integer)
    end

    required(:operation_id).filled(:integer)
    required(:write_off).filled(:integer)
  end
end
