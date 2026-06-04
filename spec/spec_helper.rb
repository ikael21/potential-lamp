# frozen_string_literal: true

ENV['APP_ENV'] = 'test'

require_relative '../config/environment'
require 'rspec'
require 'rack/test'

RSpec.configure do |config|
  config.include Rack::Test::Methods
  config.include FactoryBot::Syntax::Methods

  FactoryBot.find_definitions

  def app
    ApplicationController.new
  end

  config.before(:suite) do
    DB.run('PRAGMA foreign_keys = OFF;')
    DatabaseCleaner[:sequel, db: DB].strategy = :transaction
    DatabaseCleaner[:sequel, db: DB].clean_with(:truncation)
    DB.run('PRAGMA foreign_keys = ON;')
  end

  config.around do |example|
    DatabaseCleaner[:sequel, db: DB].cleaning { example.run }
  end
end

FactoryBot.define do
  to_create(&:save)
end
