# frozen_string_literal: true

APP_ENV = ENV.fetch('APP_ENV', 'development')
ENV['RACK_ENV'] = APP_ENV

require 'bundler/setup'

Bundler.require(:default, APP_ENV)

Money.default_currency = Money::Currency.new('RUB')
Money.rounding_mode = BigDecimal::ROUND_HALF_EVEN

APP_ROOT = File.expand_path('..', __dir__)

loader = Zeitwerk::Loader.new
loader.push_dir("#{APP_ROOT}/app/models")
loader.push_dir("#{APP_ROOT}/app/services")
loader.push_dir("#{APP_ROOT}/app/serializers")
loader.push_dir("#{APP_ROOT}/app/controllers")
loader.push_dir("#{APP_ROOT}/app/contracts")
loader.collapse("#{APP_ROOT}/app/controllers/concerns")
loader.collapse("#{APP_ROOT}/app/services/concerns")
loader.collapse("#{APP_ROOT}/app/serializers/concerns")
loader.setup

DB = Sequel.sqlite("db/#{APP_ENV}.db")
DB.loggers << Logger.new($stdout) unless APP_ENV == 'test'
