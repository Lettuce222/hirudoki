require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_mailbox/engine"
require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"

Bundler.require(*Rails.groups)

module Hirudoki
  class Application < Rails::Application
    config.load_defaults 8.1
    config.time_zone = "Tokyo"
    config.i18n.default_locale = :ja
    config.action_mailer.default_options = { from: ENV.fetch("MAIL_FROM", "ひるどき <registration@example.test>") }

    # 本番でRuboCopがなくてもRailsを起動できるよう、独自のCopを自動読み込みから除外する。
    config.autoload_lib(ignore: %w[assets tasks rubocop])

    config.generators.system_tests = nil
  end
end
