# Delivery account: release-on-merge

## Behaviour delivered

- Every merge to `main` releases a semver version `X.Y.Z` (no `v` prefix): `release.yml` runs `script/semver/release`, which stamps `VERSION` and `CHANGELOG.md`, deletes the consumed `changelog.d/` fragments, runs `rake test`, commits `Release X.Y.Z`, pushes commit and tag atomically and creates the GitHub Release.
- A pull request adds `changelog.d/<branch-slug>.md` with `level: patch|minor|major`; `ci.yml` validates every fragment with `script/semver/fragments` and runs `rake test`.
- `script/semver/` and `test/semver/` are copied from mvpa.css; generic files stay identical apart from the removed surface-check and overrides code; `stamp.rb` is the repo-specific file.
- `UPGRADING.md` is gone; its chapters are sections 1.0.0, 2.0.0 and 3.0.0 of `CHANGELOG.md` in the fragment step format, with SHAs on `main`. Tags 1.0.0 (7883628), 2.0.0 (2089e0f) and 3.0.0 (422f8b7) are on origin.
- `template/config.rb` writes `config.x.template_version` from the template's `VERSION` into a new app's `config/application.rb`.
- This change's fragment is `level: minor`, so the merge releases 3.1.0.

## Evidence

- tests `rake-test`: 150 runs, 637 assertions, 0 failures, 0 skips.
- lint `rubocop`: 68 files, no offenses. lint `yamllint --strict` on the workflows: clean. lint `ruby-syntax`: clean.
- check `template-version-in-generated-app`: `rails new --no-rc --skip-bundle` with a template that applies this branch's `template/config.rb` wrote `config.x.template_version = "3.0.0"` into `config/application.rb`; exit 0.
- check `retroactive-tags`: `git ls-remote --tags origin` shows the three tags on the approved commits.

## Review outcome

Claude reviewer only (Codex: no). Round 1: four nits, three fixed, one dismissed (a glossary-avoided word in a comment copied byte-identically from mvpa.css). Round 2: one nit (a duplicated constant), fixed. Round 3: clean.

## Limitations

- A full `rails new -m template.rb` did not run: the consent guard refuses its `bundle install`. The config line was proven through the real generator with `--skip-bundle`.
- `release.yml` has not run yet; the first release happens on merge. That `rake` and `minitest` load without `install-gems` is first proven by `ci.yml` on the pull request.
- During implementation a `strscan` 3.1.8 gem in Ruby 4.0.10's gem directory segfaulted on load; it was uninstalled with Etienne's approval. An `rdoc` 8.1.0 in the same directory still prints constant-redefinition warnings.
