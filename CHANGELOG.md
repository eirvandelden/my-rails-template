# Changelog

Versions follow semver, as plain `X.Y.Z` tags with no `v` prefix. Every merge to `main` releases one version.

A generated app records the template version it came from as `config.x.template_version` in `config/application.rb`. An app generated before 3.1.0 has no such line. Add it by hand: `config.x.template_version = "3.0.0"`, with the version of the last upgrade you applied. An app that never applied an upgrade uses the newest version dated on or before the day it was generated; an app generated before 1.0.0 starts below it and applies every section.

Apply only the sections newer than your app's template version, oldest first. Work on a branch and commit before each section.

```bash
git checkout -b upgrade-template
```

A section with `### Upgrading` needs action from apps generated earlier. A section without it needs none.

After every section:

```bash
bin/rails test
git diff --check
git diff
```

Deploy only after reviewing the diff and confirming the relevant flow in development.

## 3.1.0 - 2026-12-29

### Added
- **Releases on merge** — every merge to `main` releases a semver version with a tag, a GitHub Release and a `CHANGELOG.md` section. A pull request adds a fragment in `changelog.d/`.
- **Template version** — a generated app records the template version it came from as `config.x.template_version` in `config/application.rb`.

### Changed
- **Changelog** — `UPGRADING.md` moved into `CHANGELOG.md` as versions 1.0.0 to 3.0.0.

## 3.0.0 - 2026-12-08

### Changed
- **Pin appkit and mvpa-css** — apps pin both gems to one semver tag instead of tracking the default branch.

### Upgrading
1. Pin both gems to the same semver tag in the `Gemfile`. Applies to apps upgraded to appkit that track the default branch of `appkit` and `mvpa-css`.

   ```ruby
   gem "mvpa-css", github: "eirvandelden/mvpa.css", tag: "7.0.0"
   gem "appkit", github: "eirvandelden/appkit", tag: "7.0.0"
   ```

   ```bash
   bundle update appkit mvpa-css
   ```
2. Make sure `ApplicationController` includes `Appkit::Authentication` once, above `before_action :set_locale`. Remove a duplicate include.
3. Add the Dependabot auto-merge caller workflow, the one the appkit generator writes. Do not re-run `appkit:install`: it overwrites host files. Save this as `.github/workflows/dependabot-automerge.yml`:

   ```yaml
   name: Dependabot auto-merge
   on:
     pull_request_target:
       branches: [main]
       types: [opened, reopened, synchronize]
   permissions:
     contents: write
     pull-requests: write
   jobs:
     automerge:
       uses: eirvandelden/appkit/.github/workflows/dependabot-automerge.yml@7
       with:
         merge_method: merge
   ```

   The `@7` is the major version of the appkit tag you pinned. It calls appkit's reusable workflow, so do not copy that file itself.
4. From now on, move the `tag:` to take engine fixes. Verify:

   ```bash
   grep -n "tag: \"7.0.0\"" Gemfile
   ls .github/workflows/dependabot-automerge.yml
   bin/rails test
   ```

## 2.0.0 - 2026-11-06

### Changed
- **RuboCop rules** — the rules come from the `rubocop-eirvandelden` gem instead of a copied `.rubocop.yml`.

### Upgrading
1. Applies to apps whose `.rubocop.yml` was copied from the template, which is every app generated before this change. Copies made after 2026-07-14 name `rubocop-yard` without the gem and fail with `cannot load such file -- rubocop-yard`. Copies made after 2026-10-13 also name `rubocop-rbs_inline` without the gem and fail with `cannot load such file -- rubocop-rbs_inline`. In the `Gemfile`, delete these lines:

   ```ruby
   gem "rubocop-minitest", require: false
   gem "rubocop-obsession", require: false
   gem "rubocop-packaging", require: false
   gem "rubocop-rspec", require: false
   ```
2. Keep `gem "rubocop-capybara", require: false`. Add this line inside `group :development do`, then run `bi`:

   ```ruby
   gem "rubocop-eirvandelden", github: "eirvandelden/rubocop-eirvandelden", require: false
   ```
3. Replace `.rubocop.yml` with the block below. Keep any rule the app added itself under that block.

   ```yaml
   inherit_gem:
     rubocop-eirvandelden:
       - config/default.yml
       - config/rails.yml
       - config/capybara.yml
   ```
4. Verify with `bundle exec rubocop`. Expected: no `cannot load such file` error. Then run `bundle exec rubocop -A` and fix what remains by hand. Pre-existing offenses may go into `.rubocop_todo.yml`.

## 1.0.0 - 2026-07-21

### Changed
- **Use appkit** — authentication, preferences, sessions and theme come from the `appkit` engine instead of local code.
- **Locale, timezone and login history** — restored after the move to appkit.
- **Session expiry** — stale sessions expire through a recurring job.

### Upgrading
1. Skip every step the app already has: an app that already uses appkit starts at step 4, so `appkit:install` never overwrites its host files. Applies to apps using this template's old local authentication, preferences, sessions, and theme code. Review the migration before applying it. `template/appkit.rb` rewrites models, layouts, routes, JavaScript, and CSS.

   ```bash
   git show 7883628 -- template/appkit.rb template.rb template/gems.rb
   ```
2. Add appkit and run its installer.

   ```bash
   bundle add appkit --github=eirvandelden/appkit
   bin/rails generate appkit:install
   bin/rails db:migrate
   ```
3. Port the host-app wiring from `template/appkit.rb`: `Appkit::Authenticatable` and `Appkit::UserTheming` on `User`, `Appkit::SessionBehavior` on `Session`, the engine mount, initializer, controller registrations, and CSS imports. Remove the replaced local auth/theme code only after equivalent behavior works.
4. Add the `set_locale` and `set_time_zone` callbacks from `template/appkit.rb` to `ApplicationController`, plus `after_create -> { user.touch(:last_login_at) }` to `Session`.
5. Add this under `production:` in `config/recurring.yml`:

   ```yaml
   appkit_session_expiry:
     class: Appkit::SessionExpiryJob
     schedule: every day at midnight
   ```
6. Verify the routes and the locale flow. Sign in with a user whose locale and timezone differ from the defaults: UI and time formatting must use those preferences, and `last_login_at` must change.

   ```bash
   bin/rails routes | rg 'first_run|session|preferences|service-worker'
   bin/rails runner 'puts YAML.load_file("config/recurring.yml").dig("production", "appkit_session_expiry", "class")'
   bin/rails test
   ```

   Expected output of the `runner` line: `Appkit::SessionExpiryJob`.
