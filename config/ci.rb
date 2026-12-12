CI.run do
  step "Setup", "bin/setup --skip-server"
  step "Test preparation", "bin/rails db:prepare RAILS_ENV=test"
  step "Build CSS", "bin/rails tailwindcss:build"
  step "Tests", "bundle exec rspec"

  step "Style: Ruby", "bin/rubocop"
  step "Style: Ruby comments", "bin/check-ruby-comments"

  step "Security: Gem audit", "bin/bundler-audit"
  step "Security: Importmap vulnerability audit", "bin/importmap audit"
  step "Security: Brakeman code analysis", "bin/brakeman --quiet --no-pager --exit-on-warn --exit-on-error"
end
