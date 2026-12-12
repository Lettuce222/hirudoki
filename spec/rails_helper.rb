require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'

abort("The Rails environment is running in production mode!") if Rails.env.production?

require 'rspec/rails'
require "capybara/rspec"
require "selenium-webdriver"
require_relative "support/chrome_storage_reset"
require_relative "support/system_viewport"

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end

RSpec.configure do |config|
  config.include FactoryBot::Syntax::Methods
  config.include ActiveSupport::Testing::TimeHelpers

  config.include SystemViewport, type: :system
  config.after(type: :system) { reset_viewport }

  config.before(type: :system) do
    driven_by :selenium, using: :headless_chrome, screen_size: [ 1280, 900 ] do |options|
      options.binary = ENV["CHROME_BINARY"] if ENV["CHROME_BINARY"].present?
      options.add_argument("--disable-dev-shm-usage")
    end
  end

  config.fixture_paths = [
    Rails.root.join('spec/fixtures')
  ]

  config.use_transactional_fixtures = true

  config.filter_rails_from_backtrace!
end
