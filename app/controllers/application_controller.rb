# frozen_string_literal: true

class ApplicationController < Sinatra::Base
  set :default_content_type, :json

  helpers ApiErrorConcern

  before do
    json_body
  rescue JSON::ParserError
    halt_errors([{ type: 'invalid_json', message: 'Invalid JSON' }], status: :bad_request)
  end

  def json_body = @json_body ||= JSON.parse(request.body.read, symbolize_names: true)
end
