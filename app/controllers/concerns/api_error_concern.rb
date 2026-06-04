# frozen_string_literal: true

module ApiErrorConcern
  def halt_errors(errors_hash, status: :unprocessable_content)
    halt Rack::Utils.status_code(status), { errors: errors_hash }.to_json
  end

  def halt_not_found(message)
    halt_errors([{ type: 'not_found', message: message }], status: :not_found)
  end
end
