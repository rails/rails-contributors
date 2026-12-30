namespace :database do
  desc 'Stop the deploy if the SQLite database is not in the shared directory'
  task :check do
    on roles(:app) do
      database = shared_path.join('storage/production.sqlite3')
      unless test("[ -s #{database} ]")
        error "#{database} does not exist. No release was created, see doc/production.md."
        exit 1
      end
    end
  end
end

# Otherwise db:migrate would create an empty database and the website would lose
# all its contributors. Rollbacks do not create a release path, so they skip this.
before 'deploy:new_release_path', 'database:check'
