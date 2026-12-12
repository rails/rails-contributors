lock '~> 3.10'

set :application, 'rails-contributors'
set :branch, 'main'
set :repo_url, 'https://github.com/rails/rails-contributors.git'

set :deploy_to, '/home/rails/rails-contributors'

set :log_level, :info

set :linked_files, %w{config/database.yml config/master.key}
set :linked_dirs, %w{log tmp/pids tmp/cache tmp/sockets public/system public/assets rails.git}

set :keep_releases, 5

# The shared public/assets still holds the Sprockets manifest, which capistrano-rails
# would otherwise back up for rollbacks instead of Propshaft's.
set :assets_manifests, -> { [release_path.join('public', fetch(:assets_prefix), '.manifest.json')] }

set :bundle_without, %w{development test deployment}.join(' ')
set :bundle_gemfile, -> { release_path.join('Gemfile') }

set :puma_bind, "unix://#{shared_path}/tmp/sockets/puma.sock"
set :puma_systemctl_user, :system
