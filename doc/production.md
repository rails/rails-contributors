# Production setup

## Ruby

Needs the Ruby version in `.ruby-version`, installed on the server by hand with RVM.

## System dependencies

```
# rugged
$ sudo apt-get install cmake pkg-config
```

## Rails repository mirror

```
git clone --mirror https://github.com/rails/rails.git
```

## Ruby dependencies

```
bundle install
```

## Database setup

The database is a SQLite file. In production it is `storage/production.sqlite3` in Capistrano's `shared` directory, which releases link to. SQLite itself comes with the `sqlite3` gem.

Deploys stop if that file is missing, so create it before the first one. In a checkout of the application on the server, with `rails.git` in place, run

```
$ mkdir -p ~/rails-contributors/shared/storage
$ RAILS_ENV=production bin/rails db:prepare
$ RAILS_ENV=production bin/rails runner Repo.sync
$ mv storage/production.sqlite3* ~/rails-contributors/shared/storage/
```

While the application runs there may be `-wal` and `-shm` files next to the database. They are part of it: do not delete them, and do not copy the database with `cp`. To copy it at any time use

```
$ bin/rails runner -e production "ActiveRecord::Base.connection.execute(%q(VACUUM INTO '/path/to/copy.sqlite3'))"
```

Most data can be rebuilt from `rails.git`, but not all: some credited commits are no longer reachable from any branch or tag.

## Moving from PostgreSQL to SQLite

This is done once, for the first deploy with SQLite. Delete this section and `bin/postgresql-to-sqlite` when PostgreSQL is gone.

### Before

* Check that nothing else uses the PostgreSQL server: `sudo -u postgres psql -l`.
* Check that `DATABASE_URL` is not set for the application, since it overrides `config/database.yml`. Look in `~/.profile` and in `systemctl cat rails-contributors_puma_production`.

### Cutover

The website stays up. On the server, as the `rails` user, unless noted:

1. Run `crontab -e` and comment out the `rails_master_hook.sh` line, so that nothing writes to the database. Wait until neither `$LOCK_FILE` nor `$CONTRIB_APP_LOCK_FILE` exists.
2. Dump the database, and copy the dump to another machine. It is the only backup:

   ```
   $ pg_dump -Fc -f ~/rails-contributors.dump DATABASE
   ```

3. Copy the data. This needs the new code, which is not deployed yet:

   ```
   $ git clone https://github.com/rails/rails-contributors.git ~/sqlite-cutover
   $ cd ~/sqlite-cutover
   $ mkdir -p ~/rails-contributors/shared/storage
   $ bin/postgresql-to-sqlite postgres:///DATABASE ~/rails-contributors/shared/storage/production.sqlite3
   ```

   It has to end with `OK`. Otherwise it creates nothing: stop here, and enable cron again.
4. From your machine, `cap production deploy`.
5. Back on the server, sync and check the website:

   ```
   $ cd ~/rails-contributors/current && bin/rails runner -e production Repo.sync
   ```

   The home page should list as many people as before, and https://contributors.rubyonrails.org/contributors/wilig/commits should exist.
6. Enable cron again with `crontab ~/rails-docs-server/config/crontab`.

Keep PostgreSQL and `shared/config/database.yml` for two weeks.

### Rollback

1. Disable cron as above.
2. From your machine, go back to the last release that used PostgreSQL, which is one of `ls ~/rails-contributors/releases` on the server:

   ```
   $ cap production deploy:rollback ROLLBACK_RELEASE=20261226000000
   ```

   Only five releases are kept. If it is gone, revert the change in `main` and deploy.
3. On the server, in `~/rails-contributors/current`, run `Repo.sync` as above. It imports what was pushed since the cutover.
4. Move `~/rails-contributors/shared/storage/production.sqlite3*` to another directory. That copy gets out of date, and without it deploys of `main`, which still has the change, stop instead of switching to it.
5. Enable cron again.

Do not delete the file you moved. `Repo.sync` only finds commits that are still in a branch or tag, so a commit imported since the cutover and then removed from the Rails repository, for example with a force push, is only there.

To try again, repeat the cutover from its first step.

### After two weeks

Remove the PostgreSQL server if nothing else uses it, `shared/config/database.yml`, and `~/sqlite-cutover`. Keep the dump.
