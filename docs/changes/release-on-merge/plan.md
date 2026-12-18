# Plan: Release a semver version on every merge to main

Author: Etienne van Delden de la Haije. Status: accepted (2026-12-18). Type: feature. Delivery: autonomous. Codex: no.

## Problem

The template has no versions. A merge to `main` gets no tag, no GitHub Release and no changelog entry. `UPGRADING.md` keys its chapters by commit SHA and tells an app to "apply only chapters newer than your app's template version", but no template version exists, and a generated app does not record which template state it came from. Three of the five chapter SHAs (5d4f16c, 71d332e, 1ef40f9) are not on `main`: PR #9 squashed them into 7883628.

## Proposed outcome

Every merge to `main` releases a semver version `X.Y.Z` (no `v` prefix): a git tag, a GitHub Release and a `## X.Y.Z - YYYY-MM-DD` section in `CHANGELOG.md`. A pull request declares its level in a `changelog.d/<branch-slug>.md` fragment; a pull-request check refuses an invalid fragment or a red test. `CHANGELOG.md` holds the whole history, the old upgrade chapters included, as versions 1.0.0 to 3.0.0 with tags. A newly generated app records the template version it came from as `config.x.template_version`.

## Affected users and systems

- Etienne, as the template's only maintainer: writes one fragment per pull request.
- Apps generated from the template: new apps carry `config.x.template_version`; existing apps read upgrade steps in `CHANGELOG.md` instead of `UPGRADING.md`.
- GitHub: a new release workflow with `contents: write` on `main`, a new read-only CI workflow on pull requests, tags `1.0.0`, `2.0.0`, `3.0.0` and every later release.

## Constraints

- Same mechanism as `mvpa.css` (appkit releases the same way with a different script layout): `script/semver/` in Ruby, `changelog.d/` fragments, `release.yml`. mvpa.css is the only source of the copy. Copied, not extracted into a shared gem (no new dependency).
- No Gemfile at the root and no new gem: the scripts use Ruby's standard library and the `minitest` and `rake` bundled gems that ship with Ruby.
- `main` is unprotected and has no rulesets, so the `GITHUB_TOKEN` bot can push the release commit.
- Approved permissions (playbook rule 13 and outward-facing actions):
  - Add `.github/workflows/release.yml` and `.github/workflows/ci.yml`.
  - Push tags `1.0.0` (7883628), `2.0.0` (2089e0f) and `3.0.0` (422f8b7) to `origin`. This table is fixed in the plan; Etienne's acceptance of the plan approves it. The coordinator pushes the tags after the review closes and before `deliver`.
- No other permission is approved: a gem, a system tool or any other deploy file is a stop-and-ask.

## In scope

- The release half of mvpa.css's `script/semver/`, with the surface check and the fragment `overrides` key left out.
- A root `VERSION` file; the release stamps it and `CHANGELOG.md`.
- `changelog.d/README.md` with the fragment format and the level rule.
- `.github/workflows/release.yml` (push to `main`) and `.github/workflows/ci.yml` (pull requests: validate fragments, run every test).
- A `Rakefile` and a `.ruby-version` so CI and the release run the tests the same way.
- `CHANGELOG.md` with retroactive sections 1.0.0, 2.0.0, 3.0.0 built from the `UPGRADING.md` chapters; `UPGRADING.md` deleted; README and AGENTS.md links and wording updated.
- Retroactive tags 1.0.0, 2.0.0, 3.0.0, without GitHub Releases.
- The template writes `config.x.template_version = "X.Y.Z"` into a new app's `config/application.rb`, from the template's `VERSION`.
- This change's own fragment, `level: minor`: the first release is 3.1.0.
- `GLOSSARY.md` with the agreed terms.
- Tests for all of the above.

## Out of scope

- The "public surface removed below major" check and its workflow.
- A shared semver gem across mvpa.css, appkit and this repo.
- An Upgrading step that makes existing apps add `config.x.template_version`; the CHANGELOG header only explains how to add it by hand.
- GitHub Releases for the retroactive tags.
- Branch protection or rulesets on `main`.
- Running the template from a URL instead of a local checkout.
- Porting any divergence back to mvpa.css or appkit.

## Acceptance criteria

- Merging a pull request with a `level: minor` fragment onto `main` at 3.0.0 produces a commit `Release 3.1.0` that stamps `VERSION` as `3.1.0`, puts a dated `## 3.1.0` section above `## 3.0.0` in `CHANGELOG.md`, deletes the fragment, and pushes tag `3.1.0` with a GitHub Release holding that section.
- Merging a pull request without a fragment releases the next patch version.
- Two fragments, `minor` and `major`, merged before one run, release one major version whose notes hold both entries and the numbered Upgrading steps.
- A pull request whose fragment says `level: major` without numbered `### Upgrading` steps fails the CI check; so does a `minor` fragment with an Upgrading section, an unknown level, or a failing template test.
- When a test fails during the release run, nothing is committed, tagged or published.
- A release push rejected because `main` moved is retried on the new tip, at most three times; a release commit whose tag or GitHub Release is missing gets them on the next run.
- `rails new myapp -m template.rb` from a checkout whose `VERSION` reads `3.1.0` produces `config.x.template_version = "3.1.0"` in `config/application.rb`.
- `CHANGELOG.md` holds sections 3.0.0, 2.0.0 and 1.0.0 with the old chapters' upgrade steps, and its `git show` references name commits on `main`; tags `1.0.0`, `2.0.0`, `3.0.0` point at 7883628, 2089e0f and 422f8b7.
- No file in the repository links to `UPGRADING.md` any more.

## Decisions

- Every merge to `main` releases a version — "merging new features bump the version as well".
- Follow semver; tags and versions are plain `X.Y.Z` with no `v` prefix — Etienne's explicit requirement.
- Copy the strategy of an existing personal repository that releases on merge — "apply the same strategy here".
- Move the UPGRADING chapters into CHANGELOG.md and delete UPGRADING.md — one file for all history.
- Give each old chapter a retroactive major, one per commit on `main`: 1.0.0 = 7883628, 2.0.0 = 2089e0f, 3.0.0 = 422f8b7, tags only — a pin on a commit outside `main` would miss later fixes in the same PR.
- Level rule: major = apps generated earlier must act (Upgrading steps needed); minor = new or changed generated output with no step required; patch = fix in generated output, docs, tests, CI, release tooling — keeps the retroactive majors consistent with the rule.
- Drop the surface check — a template has no mechanical public surface like CSS tokens.
- Add a pull-request CI check that validates fragments and runs the tests — the release run then never meets an invalid fragment.
- Record the template version in generated apps within this change — the first release should already stamp new apps.
- Record it as `config.x.template_version` in `config/application.rb` — the app can read and show its template version through Rails config.
- Existing apps get an optional note, not an Upgrading step; this change is `level: minor` — nothing breaks in old apps.
- Approve both new workflows and pushing the three retroactive tags now — recorded under Constraints; the table in this plan is the one approved.
- Deliver autonomously without Codex — a fresh Claude critiques the plan and Claude alone reviews the code.
- Design A: generic files byte-identical to mvpa.css, `stamp.rb` the only repo-specific script file — keeps the copies diffable, matching "apply the same strategy here".
- Glossary terms Fragment, Level, Release commit and Template version — agreed at the design gate.

## Open questions

None.

## Design

### Domain terms

New `GLOSSARY.md` (none exists yet), terms agreed:

- **Fragment** — one `changelog.d/<branch-slug>.md` file a pull request adds: a `level` in front matter and `### Added`, `### Changed`, `### Fixed` and `### Upgrading` sections. Avoid: changelog entry (for the file), changeset.
- **Level** — `patch`, `minor` or `major`, the size of a change for the next version; the highest level of the fragments wins. Major: apps generated earlier must act, so the fragment has numbered Upgrading steps. Minor: new or changed generated output, no step required. Patch: a fix in generated output, docs, tests, CI or release tooling. Avoid: bump type, label.
- **Release commit** — a commit on `main` with the subject `Release X.Y.Z` that changes only `VERSION`, `CHANGELOG.md` and `changelog.d/`. Avoid: version bump commit.
- **Template version** — the `X.Y.Z` in the root `VERSION` file; a generated app records it as `config.x.template_version`. Avoid: app version, gem version.

Used in this plan without a glossary entry: **retroactive release** (sections 1.0.0 to 3.0.0 and their tags, no GitHub Release) and **generic file** (a file under `script/semver/` or `test/semver/` copied from mvpa.css that names nothing from this repository).

### Diagrams

Before: no release code exists. `template/config.rb` writes configuration files into a new app; `test/config_template_test.rb` drives it through `ConfigRecorder`.

After:

```mermaid
classDiagram
  class ReleaseScript["script/semver/release"]
  class FragmentsScript["script/semver/fragments (new)"]
  class Repository {
    +unreleased?() bool
    +latest_version() Version
    +fragments() Array~Fragment~
    +publish() Version?
    +reconcile() void
  }
  class Release {
    +plan(latest, fragments, date)$ Release
    +notes() String
    +consumed() Array~String~
  }
  class Fragment {
    +read(path)$ Fragment
    +level() Level
    +upgrading_steps() Array~String~
    +validate() void
  }
  class Level
  class Version
  class Shell
  class Stamp {
    VERSION_PATH = "VERSION"
    CHECKS = [rake test]
    +version_in(source)$ String
    +version_source(source, version)$ String
    +changelog_text(text, release)$ String
  }
  class ConfigModule["template/config.rb"]
  class VersionFile["VERSION"]
  ReleaseScript --> Repository : publish
  FragmentsScript --> Repository : fragments
  Repository --> Release : plan
  Repository --> Fragment : read
  Repository --> Stamp : stamps, runs CHECKS
  Repository --> Shell : call
  Fragment --> Level : parse
  Release --> Version : bump
  Stamp --> VersionFile : reads and writes
  ConfigModule --> VersionFile : reads
```

Pull request check:

```mermaid
sequenceDiagram
  participant CI as ci.yml (pull_request)
  participant FS as script/semver/fragments
  participant R as Repository
  participant F as Fragment
  CI ->> FS: run
  FS ->> R: fragments
  R ->> F: read(path), once per fragment
  F -->> FS: Fragment, or raises Invalid
  FS -->> CI: exit 0 "N changelog fragments are valid" / exit 1 with the message
  CI ->> CI: rake test
```

Release on push to `main` (unchanged from mvpa.css):

```mermaid
sequenceDiagram
  participant W as release.yml
  participant R as Repository
  participant S as Stamp
  participant Sh as Shell
  W ->> R: publish
  loop at most 3 attempts
    R ->> Sh: git fetch, git reset --hard origin/main
    R ->> R: reconcile, unreleased?
    R ->> S: version_source(VERSION), changelog_text(CHANGELOG.md)
    R ->> Sh: rake test
    R ->> Sh: git commit "Release X.Y.Z" [skip ci], push --atomic with the tag
  end
  R ->> Sh: gh release create X.Y.Z --verify-tag
```

### Signatures

Copied byte-identical from `/Users/etienne.vandelden/Developer/mvpa.css/script/semver/`: `level.rb`, `version.rb`, `release.rb`, `repository.rb`, `shell.rb`, `release`. Their signatures stay as in mvpa.css (`Repository#publish #: () -> Version?`, `Release.plan #: (latest: Version, fragments: Array[Fragment], date: Date) -> Release`, `Version#bump #: (Level) -> Version`).

`Semver::Stamp` (`script/semver/stamp.rb`) — repo-specific: the files a release stamps and how. Four lines differ from mvpa.css.

```ruby
VERSION_PATH = "VERSION"
CHANGELOG_PATH = "CHANGELOG.md"
PATHS = [ VERSION_PATH, CHANGELOG_PATH ].freeze
CHECKS = [ %w[rake test] ].freeze

#: (String) -> String
def self.version_in(source)        # source[/\A(\d+\.\d+\.\d+)$/, 1].to_s
#: (String, Version) -> String
def self.version_source(source, version)   # source.sub(/\A\d+\.\d+\.\d+/, version.to_s)
#: (String, Release) -> String
def self.changelog_text(text, release)     # byte-identical to mvpa.css
```

`Semver::Fragment` (`script/semver/fragment.rb`) — one pull request's changelog entry, validated on read. Copied with the `overrides` method, its call in `validate` and the private `validate_overrides` deleted. Public: `Fragment.read #: (String) -> Fragment`, `#level #: () -> Level`, `#upgrading_steps #: () -> Array[String]`, `#sections #: Hash[String, String]`, `#path #: String`, `#validate #: () -> void`.

`script/semver/semver.rb` — the loader, without the `snapshot`, `surface_change`, `pull_request` and `rules` requires.

`script/semver/fragments` — new generic executable; validates every fragment through the existing `Repository#fragments`:

```ruby
#!/usr/bin/env ruby
require_relative "semver"

begin
  puts "#{Semver::Repository.new.fragments.size} changelog fragments are valid"
rescue Semver::Fragment::Invalid => error
  abort error.message
end
```

`template/config.rb` gains one generator call (it never requires `Semver`). It reads `VERSION` relative to `__dir__`, not through `TEMPLATE_ROOT`: no template module uses `TEMPLATE_ROOT` today, and `apply` evaluates the file with its path, so `__dir__` is `template/` in a real `rails new` and in the recorder test alike:

```ruby
environment %(config.x.template_version = "#{File.read(File.expand_path("../VERSION", __dir__)).strip}")
```

`ConfigRecorder` (`test/config_template_test.rb`) gains `attr_reader :environments` and `#environment #: (String, **untyped) -> void`, which records the line.

`Rakefile` — mvpa.css's Rakefile without `require "bundler/gem_tasks"`: `Rake::TestTask` over `test/**/*_test.rb`, `libs << "test"`, `warning = false`, default task `test`.

Not checked: the repository has no Steepfile; signatures are inline RBS comments only.

### Complexity

- Fragment check: one `git ls-files`, then one `git log --diff-filter=A` and one file read per fragment; a branch usually holds one fragment. It stops at the first invalid fragment.
- Release: as mvpa.css — a fixed number of git and gh calls per attempt, one `git log` per fragment, one `rake test` per attempt (the biggest cost), at most three attempts.
- Template apply: one extra `File.read` of `VERSION`.
- Query count: not applicable, no database.

### Invariants

- `main` and the release tag move together or not at all — `git push --atomic` in `Repository`.
- No release commit is pushed when a test fails — `Stamp::CHECKS` runs before `git commit`; `rollback` runs on any error.
- A release commit holds only `VERSION`, `CHANGELOG.md` and `changelog.d/` — `Repository#verify_commit`.
- `VERSION` holds exactly one `X.Y.Z` line — `test/semver/version_file_test.rb` (rewritten for this repo); `Stamp.version_source` only replaces the leading version.
- `template/config.rb` and `Stamp.version_in` read the same version from `VERSION` — `test/config_template_test.rb` asserts the written value equals `Semver::Stamp.version_in(File.read("VERSION"))`.
- A major fragment has numbered Upgrading steps and a lower level has none — `Fragment#validate`, run by `script/semver/fragments` in CI and by `Repository#fragments` in the release.
- A `CHANGELOG.md` section with `### Upgrading` is an `X.0.0` version, also after a stamped release — `test/changelog_upgrading_test.rb`, run against stamped changelogs by `test/semver/stamped_changelog_test.rb`.
- The `CHANGELOG.md` header holds no line that starts with `## <digit>`, so `Stamp.changelog_text` always inserts above the newest release — `test/changelog_upgrading_test.rb`.
- A generated app's `config.x.template_version` equals the template's `VERSION` — `template/config.rb`.
- Only the release step gets the write token; CI only reads — `release.yml` step-level `GH_TOKEN`, `persist-credentials: false`, concurrency group `release`; `ci.yml` `permissions: contents: read`.
- Generic files name nothing from this repository — `test/semver/generic_files_test.rb`, adapted: its `GENERIC` list is `level`, `version`, `fragment`, `release`, `repository`, `shell`, `semver` (`fragment` and `semver` are generic but no longer byte-identical: they lose the surface code); its forbidden words are this repo's (`template`, `rails`, `config.x`, `VERSION`); its comment names mvpa.css as the source, not appkit.

### Alternatives

- **A — diffable copy of mvpa.css (chosen).** Generic files byte-identical; `stamp.rb` holds the four repo-specific lines; about 25 script lines and 35 test lines differ, nearly all deletions. Cost: all tests run in one `rake test` process, and two places read the `VERSION` format (`Stamp` and `template/config.rb`), each pinned by its own test.
- **B — smallest merged code.** One `script/semver.rb` of about 300 lines, `Level` as an array, `Stamp` folded into `Repository`, a per-file `script/test` runner, fragment validation as a test. Rejected: a fix in mvpa.css or appkit then needs a hand port, which breaks "the same strategy" in practice, and `Repository` grows past the 100-line class limit.

## Design decisions

- `Stamp::CHECKS` is `rake test` from a new `Rakefile`; rake and minitest are bundled gems of Ruby, so no Gemfile and no dependency approval are needed. The first CI run must show both load without `install-gems`.
- `.ruby-version` holds `4.0.10`, the same as mvpa.css, because `setup-rv` with `ruby-version: current` reads it.
- `release.yml` is mvpa.css's file without `install-gems: true`; `spinel-coop/setup-rv` stays pinned to the same commit SHA in both new workflows.
- `ci.yml` runs on `pull_request` with `contents: read`, checkout with `persist-credentials: false`, then `script/semver/fragments`, then `rake test`.
- `VERSION` reads `3.0.0` on this branch; the release stamps `3.1.0`.
- Chapters 5d4f16c, 71d332e and 1ef40f9 merge into one 1.0.0 section dated 2026-07-21. Every retroactive Upgrading section is rewritten into the fragment step format: unnumbered paragraphs and column-0 `Verify:` fences become numbered steps with indented continuation lines and fences. Every SHA reference is rewritten, in commands and prose (`git show 5d4f16c -- …` becomes `git show 7883628 -- …`; "upgraded to appkit by 5d4f16c" becomes "upgraded to appkit by 1.0.0"). 2.0.0 (2026-11-06) holds the RuboCop chapter, 3.0.0 (2026-12-08) the pin chapter. The "After every chapter" text moves into the `CHANGELOG.md` header.
- `config.x.template_version` is written by `template/config.rb`, the module that already owns app-level configuration and has a recorder test.
- Retroactive tags are lightweight tags, like mvpa.css's, pushed by the coordinator with `git push origin <sha>:refs/tags/<tag>` after the review closes and before `deliver`; the plan's table is the approved one, so no stage waits for Etienne.
- Departure found while building: `Repository` (generic) names `Stamp::VERSION_PATH`, so the generic-files test forbids the quoted filename `"VERSION"` instead of the bare word `VERSION`.

## Integration points

- GitHub Actions: `release.yml` on push to `main` and `workflow_dispatch`; `ci.yml` on `pull_request`.
- `gh release list` and `gh release create` with `GITHUB_TOKEN`.
- `spinel-coop/setup-rv` and `actions/checkout`, pinned as in mvpa.css.
- Rails generator DSL `environment` in `template/config.rb`.
- Source of the copy: `/Users/etienne.vandelden/Developer/mvpa.css/script/semver/`, `test/semver/`, `.github/workflows/release.yml`, `changelog.d/README.md`, `Rakefile`, `test/changelog_upgrading_test.rb`.

## Files that change

- `script/semver/{level,version,release,repository,shell}.rb`, `script/semver/release` — copied unchanged.
- `script/semver/semver.rb` — copied, four surface requires removed.
- `script/semver/fragment.rb` — copied, `overrides` code removed.
- `script/semver/stamp.rb` — copied, `VERSION_PATH`, `CHECKS`, `version_in`, `version_source` changed.
- `script/semver/fragments` — new fragment-check executable.
- `test/semver/helper.rb` and `test/semver/{level,version,release,release_acceptance,repository,stamp,fragment,generic_files,release_workflow,stamped_changelog}_test.rb` — copied; surface tests left out; the helper's fake runner stubs every first word of `Stamp::CHECKS` and writes `Stamp::VERSION_PATH`; `MVPA_CHANGELOG` becomes `TEMPLATE_CHANGELOG`; the surface workflow test becomes a `ci.yml` test; `generic_files_test.rb` adapted as the Invariants say; `repository_test.rb` gains an assertion that the atomic push is tried exactly `Repository::ATTEMPTS` times; `release_acceptance_test.rb` gains a lone-minor test from 3.0.0 that asserts `gh release create 3.1.0` gets the `## 3.1.0` section as `--notes`.
- `test/semver/version_file_test.rb` — rewritten, not copied (mvpa's reads its gem version file): `VERSION` is one `X.Y.Z` line and `Stamp.version_in` returns it.
- `test/semver/fragments_executable_test.rb` — new: valid fragment exits 0, a bad level exits 1, no fragments passes.
- `test/changelog_upgrading_test.rb` — adapted from mvpa.css: heading format, Upgrading only in `X.0.0`, retroactive sections present, header has no `## <digit>` line, every `### Upgrading` section (retroactive ones included) uses the fragment step format — numbered steps, continuation lines and fences indented — and no markdown link targets `UPGRADING.md` (it matches `](UPGRADING.md` only, and skips `docs/changes/` and the test file itself, so the change's own plan and fragment do not fail it).
- `.github/workflows/release.yml`, `.github/workflows/ci.yml` — new (approved).
- `Rakefile`, `.ruby-version`, `VERSION` — new.
- `CHANGELOG.md` — new: header (semver note, tag pins, how an older app adds `config.x.template_version` by hand, after-every-upgrade checks), sections 3.0.0, 2.0.0, 1.0.0.
- `UPGRADING.md` — deleted.
- `changelog.d/README.md` — copied, overrides paragraph removed, level rule added.
- `changelog.d/release-on-merge.md` — this change's `level: minor` fragment.
- `template/config.rb`, `test/config_template_test.rb` — the `environment` line and its test.
- `README.md`, `AGENTS.md` — links to `CHANGELOG.md`; AGENTS.md documents `rake test`, fragments, the level rule and "`script/semver/` and `test/semver/` copy mvpa.css; diff against it before editing a generic file".
- `GLOSSARY.md` — new, the four agreed terms (committed at plan acceptance).

## Order of work

1. Copy `test/semver/helper.rb` and `release_acceptance_test.rb`, adapted; run it, watch it fail (no `script/semver/`).
2. Copy the generic `script/semver/` files and the adapted `fragment.rb`, `semver.rb`, `stamp.rb`; add `VERSION`, `Rakefile`, `.ruby-version`; make the acceptance test pass.
3. Copy the remaining `test/semver/` unit tests, adapted, except `stamped_changelog_test.rb`; make them pass.
4. Add `script/semver/fragments` with `fragments_executable_test.rb`, red then green.
5. Write `CHANGELOG.md` from the `UPGRADING.md` chapters, delete `UPGRADING.md`, add `test/changelog_upgrading_test.rb` and `test/semver/stamped_changelog_test.rb`; update `README.md` and `AGENTS.md`.
6. Add `changelog.d/README.md` and `changelog.d/release-on-merge.md`.
7. Add `release.yml` and `ci.yml` with `release_workflow_test.rb`.
8. Add the `config.x.template_version` line to `template/config.rb`, test first in `test/config_template_test.rb`.
9. Run `rake test` and every `ruby test/<file>.rb` alone; run RuboCop on every touched Ruby file; `yamllint --strict` on the workflows when available.
10. Generate a scratch app from the template (`rails new` into the scratchpad) and read `config.x.template_version` from its `config/application.rb`. This check is required proof.
11. Coordinator, after the review closes and before `deliver`: push tags 1.0.0 (7883628), 2.0.0 (2089e0f), 3.0.0 (422f8b7) and verify them with `git ls-remote --tags origin`.

## Risks

- The release job pushes to `main` with write access; a bug could push a wrong commit. Mitigated by `verify_commit`, the atomic push, rollback and the copied tests.
- `rake` or `minitest` may be missing from the Ruby that `setup-rv` installs without `install-gems`; the first CI run on the pull request shows it.
- One `rake test` process loads every test file; two files could clash on a top-level constant. Today none do (checked); a green `rake test` proves it.
- A repository rule added to `main` later would block the bot push; out of scope, noted in AGENTS.md.
- An app generated between a merge and its release commit records the previous version.
- Rejected: design B (hand ports), a shared gem (dependency), GitHub Releases for retroactive tags.

## Proof

- Minor fragment releases 3.1.0 with tag, release and changelog → `test/semver/release_acceptance_test.rb` `test_a_minor_fragment_releases_3_1_0_with_its_notes` (new: from 3.0.0, asserts tag, `## 3.1.0` above `## 3.0.0`, `VERSION`, and the section passed as `--notes` to `gh release create`), plus `test/semver/repository_test.rb` `test_a_minor_merge_releases_the_next_minor_and_deletes_the_fragment`
- No fragment releases a patch → `test/semver/repository_test.rb` `test_a_merge_without_a_fragment_releases_a_patch`
- Minor plus major release one major with both entries and the Upgrading steps → `test/semver/release_acceptance_test.rb` `test_two_fragments_release_one_major_version`, `test/semver/release_test.rb` (notes merge, numbered Upgrading)
- Invalid fragment fails the PR check → `test/semver/fragments_executable_test.rb`, `test/semver/fragment_test.rb`; check: `ci.yml` runs `script/semver/fragments` then `rake test`, asserted by `test/semver/release_workflow_test.rb`
- Failing test blocks the release → `test/semver/repository_test.rb` `test_failing_tests_push_no_commit_and_no_tag`
- Retry on a moved `main` and reconcile of a missing tag or release → `test/semver/repository_test.rb` `test_a_major_fragment_arriving_mid_run_is_in_the_retried_release`, `test_a_rejected_push_leaves_the_branch_and_the_tag_unchanged` (extended: the atomic push is tried exactly `Repository::ATTEMPTS` times), `test_a_missing_release_is_repaired_before_the_next_release`
- Generated app records the template version → `test/config_template_test.rb` `test_config_records_the_template_version_from_the_version_file` (asserts equality with `Semver::Stamp.version_in(File.read("VERSION"))`); check (required): a scratch `rails new -m template.rb` shows the line in `config/application.rb`
- Retroactive sections and tags → `test/changelog_upgrading_test.rb`; check: `git ls-remote --tags origin 1.0.0 2.0.0 3.0.0` shows 7883628, 2089e0f, 422f8b7
- No link to `UPGRADING.md` remains → `test/changelog_upgrading_test.rb` `test_no_file_links_to_upgrading`
- First real release after merge → check: the release commit subject reads `Release 3.1.0`, `git ls-remote --tags origin 3.1.0` shows it, `gh release view 3.1.0` shows its notes, `changelog.d/` holds only `README.md`, `VERSION` reads `3.1.0`
- Invariant: release commit holds only stamped paths, enforced by `Repository#verify_commit` → `test/semver/repository_test.rb` `test_the_release_commit_holds_only_the_stamped_paths`
- Invariant: only the release step gets the write token, CI only reads → `test/semver/release_workflow_test.rb`
- Invariant: generic files name nothing from this repository → `test/semver/generic_files_test.rb`
- Query count: not applicable, the change has no database.

Per changed file, the unit tests expected, named as behaviour:
- `script/semver/stamp.rb`: `Stamp.version_in reads the VERSION file`, `Stamp.version_source writes a new version`, `Stamp.changelog_text inserts above the newest release`, `refuses an existing heading`.
- `script/semver/fragment.rb`: as mvpa.css minus the overrides tests.
- `test/changelog_upgrading_test.rb`: `retroactive Upgrading sections use the step format`, `no markdown link targets UPGRADING.md`.
- `script/semver/fragments`: `exits 0 and counts valid fragments`, `exits 1 on an unknown level`, `passes with no fragments`.
- `template/config.rb`: `records the template version from the VERSION file`.
- `VERSION`: `holds one X.Y.Z line` (`test/semver/version_file_test.rb`).

Test setup: `test/semver/helper.rb` builds a throwaway git repository with a bare origin, runs `gh` as a recording fake and stubs `rake`; everything else is real git. `ConfigRecorder` records generator calls.

---
Domain skills applied: software-design, glossary, diagrams, dependencies (no new dependency), ruby-style, rails-testing.

## Critique

### Round 1 (claude -p --model opus)

- Constraints say "same mechanism as mvpa.css and appkit", but appkit's layout differs; the generic-files test comment says "copied to appkit" → fixed (Constraints name mvpa.css as the only source; the copied test comment names mvpa.css)
- The `generic_files_test.rb` adaptation is missing: its GENERIC list and forbidden words are mvpa's → fixed (Invariants state the new list and this repo's forbidden words)
- The Proof row for a lone minor release cites a minor-plus-major test; nothing checks the GitHub Release notes from 3.0.0 → fixed (new acceptance test with `--notes` assertion, cites `test_a_minor_merge_releases_the_next_minor_and_deletes_the_fragment`)
- `stamped_changelog_test.rb` in step 3 needs `CHANGELOG.md` and `changelog_upgrading_test.rb`, which arrive in step 5 → fixed (moved to step 5)
- Step 11 makes a stage wait for Etienne mid-run and conflicts with "approved now" → fixed (the plan's table is the approved one; the coordinator pushes the tags after review, before `deliver`)
- A plain substring scan for `UPGRADING.md` fails on the PR's own plan, fragment and changelog → fixed (match link targets only, skip `docs/changes/` and the test file)
- The `VERSION` invariant names `Stamp.version_source` as enforcer; mvpa's `version_file_test.rb` cannot be copied → fixed (enforcer is the rewritten `version_file_test.rb`; config test asserts equality with `Stamp.version_in`)
- `TEMPLATE_ROOT` in `template/config.rb` resolves differently in the recorder test and in `rails new` → fixed (`template/config.rb` reads `VERSION` relative to `__dir__`; scratch-app check made required proof)
- Retroactive Upgrading sections keep unnumbered paragraphs, column-0 fences and SHA prose → fixed (rewritten into the fragment step format, all SHA references rewritten, asserted by `changelog_upgrading_test.rb`)
- No test asserts the three-attempt cap → fixed (`test_a_rejected_push_leaves_the_branch_and_the_tag_unchanged` extended to count `Repository::ATTEMPTS` pushes)
- Files list names a nonexistent `helper_test.rb` → fixed (helper listed once as `helper.rb`)
