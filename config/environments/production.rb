require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = false

  config.eager_load = true

  config.consider_all_requests_local = false

  config.action_controller.perform_caching = true

  config.public_file_server.headers = { "cache-control" => "public, max-age=#{1.year.to_i}" }

  config.active_storage.service = :local

  config.assume_ssl = true

  config.force_ssl = true

  config.ssl_options = { redirect: { exclude: ->(request) { request.path == "/up" } } }

  config.log_tags = [ :request_id ]
  config.logger   = ActiveSupport::TaggedLogging.logger(STDOUT)

  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")

  config.silence_healthcheck_path = "/up"

  config.active_support.report_deprecations = false

  config.action_mailer.default_url_options = {
    host: ENV.fetch("RENDER_EXTERNAL_HOSTNAME", "hirudoki.onrender.com"), protocol: "https"
  }

  # 確認メールの再送に失敗しても直前の登録リンクが使えるよう、配送エラーを伝えて送信日時の更新をロールバックする。
  # 登録確認メールの送信処理 https://github.com/Lettuce222/hirudoki/blob/d978b96cd41aca948537755bd4fec3c5d6fe1390/app/models/registration_invitation.rb#L17-L26
  config.action_mailer.raise_delivery_errors = true

  config.action_mailer.smtp_settings = {
    address: ENV.fetch("SMTP_ADDRESS", "smtp-relay.brevo.com"),
    port: Integer(ENV.fetch("SMTP_PORT", "587")),
    user_name: ENV["SMTP_USERNAME"], password: ENV["SMTP_PASSWORD"],
    authentication: :login, enable_starttls: true, open_timeout: 5, read_timeout: 8
  }

  config.i18n.fallbacks = true

  config.active_record.dump_schema_after_migration = false

  config.active_record.attributes_for_inspect = [ :id ]
end
