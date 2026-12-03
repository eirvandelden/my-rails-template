# Delivery account: pin-appkit-and-mvpa-7-0-0

## Behaviour delivered

- New apps pin `appkit` and `mvpa-css` to tag `7.0.0`.
- A generated `ApplicationController` includes `Appkit::Authentication` once, with the locale and time zone callbacks below it.
- New apps keep the `dependabot-automerge.yml` caller workflow that the appkit generator writes.
- The printed next-steps text says to move the pinned tag, not to run `bundle update appkit`.
- The unused `template/theme_system.rb` is deleted, so the pre-existing red test passes.
- `UPGRADING.md` has a chapter that takes an older app to the same state.

## Evidence

- All 15 test files pass, including `test_deleted_template_files_are_gone`. Rubocop reports no offenses on 43 files. Both are recorded with `delivery-evidence`.
- A throwaway `rails new` with the template on Rails 8.1.4.1 produced pinned gems, one authentication include above the callbacks, and both `ci.yml` and `dependabot-automerge.yml`.
- The `UPGRADING.md` caller YAML matches the generator template at tag 7.0.0, and tag `7` exists upstream.

## Review outcome

- Round 1: two findings, both fixed. The coordinator found the second while fixing the first: the chapter copied appkit's reusable workflow instead of the caller workflow.
- Round 2: one nit, fixed. A comment still named the deleted `theme_system.rb`.
- No third round ran after that comment-only fix.

## Limitations

- The generated app was not booted, so callback order comes from the generated source and not from a request.
- The repository has no Gemfile, so Brakeman and Bundler Audit do not apply.
- The `commit-review` commit subject is cut at a backtick: `docs: review findings for The \`gh api`.
