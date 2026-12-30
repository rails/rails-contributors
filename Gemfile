ruby file: '.ruby-version'

source 'https://rubygems.org'
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

gem 'rails', '~> 8.1.4'

gem 'propshaft'
gem 'importmap-rails'
gem 'turbo-rails'

gem 'sqlite3'
gem 'puma', '~> 7.2'
gem 'rugged', '1.9.6'
gem 'unf'
gem 'actionpack-page_caching', '1.2.6'

group :development do
  gem 'web-console', '>= 3.3.0'
end

group :test do
  gem 'rails-controller-testing'
end

group :deployment do
  gem 'capistrano', '~> 3.20',        require: false
  gem 'capistrano-rails', '~> 1.7',   require: false
  gem 'capistrano-rvm', '0.1.2',      require: false
  gem 'capistrano3-puma', '~> 8.1.0', require: false
  gem 'rbnacl', '>= 3.2', '< 8.0'
  gem 'rbnacl-libsodium'
  gem 'bcrypt_pbkdf', '>= 1.0', '< 2.0'
  gem 'ed25519'
end
