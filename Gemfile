source "https://rubygems.org"

ruby file: ".ruby-version"

gem "bootsnap", require: false
gem "devise"
gem "importmap-rails"
gem "pg"
gem "propshaft"
gem "puma"
gem "rails"
# 取り込んだ Hound の CSS とフォームビルダーのバージョンをそろえるため固定する。
gem "railsui", "3.4.3", require: false
gem "stimulus-rails"
gem "tailwindcss-rails"
gem "turbo-rails"

group :development, :test do
  # デバッガを使わないときの起動を軽くするため、最初のブレークポイントまで初期化を遅らせる。
  # JRuby では binding.irb で変数などを確認できる。
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "factory_bot_rails"
  gem "rspec-rails"
end

group :test do
  gem "axe-core-capybara", require: "axe-capybara"
  gem "axe-core-rspec", require: "axe-rspec"
  gem "capybara"
  gem "selenium-webdriver"
end

group :security, optional: true do
  gem "brakeman"
  gem "bundler-audit"
end

group :lint, optional: true do
  # カスタム Cop などの spec でも RuboCop 本体を使うため、テストにも含める。
  gem "rubocop", group: :test, require: false
  gem "rubocop-erb", require: false
  gem "rubocop-factory_bot"
  gem "rubocop-rails-omakase"
  gem "rubocop-rspec"
end
