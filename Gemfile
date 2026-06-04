# frozen_string_literal: true

source 'https://rubygems.org'

ruby '4.0.3'

gem 'puma'
gem 'rackup'
gem 'sinatra'

# database
gem 'sequel'
gem 'sqlite3'

# utils
gem 'dry-validation'
gem 'json'
gem 'logger'
gem 'money'
gem 'pry'
gem 'reline'
gem 'zeitwerk'

group :development do
  gem 'rubocop'
  gem 'rubocop-sequel'
end

group :test do
  gem 'database_cleaner-sequel'
  gem 'rack-test'
  gem 'rspec'
end

group :development, :test do
  gem 'awesome_print'
  gem 'debug'
  gem 'factory_bot'
end
