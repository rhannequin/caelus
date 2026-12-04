source "https://rubygems.org"

gem "appsignal"
gem "astronoby", github: "rhannequin/astronoby", branch: "main"
gem "bootsnap", require: false
gem "importmap-rails"
gem "kamal", require: false
gem "propshaft"
gem "puma"
gem "rack-attack"
gem "rails"
gem "skymap", "~> 0.5.0"
gem "solid_cable"
gem "solid_cache"
gem "solid_queue"
gem "sqlite3"
gem "stimulus-rails"
gem "tailwindcss-rails"
gem "thruster", require: false
gem "turbo-rails"
gem "view_component"

group :development, :test do
  gem "brakeman", require: false
  gem "debug", platforms: %i[mri], require: "debug/prelude"
end

group :development do
  gem "standard", ">= 1.35.1"
  gem "web-console"
end

group :test do
  gem "capybara"
  gem "selenium-webdriver"
  gem "shoulda-matchers"
end

group :development, :test do
  gem "bundler-audit", require: false
  gem "dotenv-rails"
  gem "factory_bot_rails"
  gem "rspec-rails"
  gem "rubocop-capybara", require: false
  gem "rubocop-rails", require: false
end
