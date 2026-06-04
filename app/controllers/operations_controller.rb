# frozen_string_literal: true

class OperationsController < ApplicationController
  post '/operation' do
    operation_contract = OperationContract.new.call(json_body)
    halt_errors(operation_contract.errors.to_h) unless operation_contract.success?

    user = User[json_body[:user_id]]
    halt_not_found('User is not found') if user.nil?

    result = Operations::CalculatorService.call(user, json_body[:positions])

    Operations::CalculationSerializer.call(result).to_json
  end

  post '/submit' do
    submit_contract = SubmitContract.new.call(json_body)
    halt_errors(submit_contract.errors.to_h) unless submit_contract.success?

    user = User[json_body[:user][:id]]
    halt_not_found('User is not found') if user.nil?

    operation = user.operations_dataset[json_body[:operation_id]]
    halt_not_found('Operation is not found') if operation.nil?

    result = Operations::SubmitService.call(user, operation, json_body[:write_off])
    halt_errors({ submit: result.message }) if result.error?

    Operations::SubmitSerializer.call(result).to_json
  end
end
