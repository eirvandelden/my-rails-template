# Review: release-on-merge

## Round 1 — 2026-12-18 14:06 UTC — e5ccf2b

No REVIEW.md or REVIEW.local.md at the repository root: the reviewer's default passes apply. `rake test`: 149 runs, 0 failures, 0 skips. RuboCop on `script`, `test`, `Rakefile` and `template/config.rb`: no offenses. Generic files `level`, `version`, `release`, `repository`, `shell` are byte-identical to mvpa.css; `fragment.rb` differs only by the removed overrides code; `release.yml` only by the removed `install-gems: true`.

Compliance: every acceptance criterion has a test in the diff, and every test the Proof list names exists (`release_acceptance_test.rb`, `repository_test.rb` with the `Repository::ATTEMPTS` assertion, `release_test.rb`, `fragments_executable_test.rb`, `fragment_test.rb`, `release_workflow_test.rb`, `config_template_test.rb`, `changelog_upgrading_test.rb`, `generic_files_test.rb`, `version_file_test.rb`, `stamp_test.rb`). No existing test was weakened, skipped or deleted. Not provable from the diff, and left to the coordinator's evidence: the scratch `rails new` check, the retroactive tag push, and that `rake` and `minitest` load on the first CI run without `install-gems`.

- [ ] Nit: The 1.0.0 section merges three old chapters, so an app that applied the 5d4f16c chapter but not the two after it has no way to skip steps 1–3; step 2 re-runs `appkit:install`, which the 3.0.0 section warns overwrites host files. The header also gives no version for an app that applied no upgrade ("the version of the last upgrade you applied"). One sentence each would cover both cases — `CHANGELOG.md:112` → fixed (Say where an app starts in the 1.0.0 upgrade and which version an unupgraded app has)
- [ ] Nit: The comment "One PR's changelog entry" uses a glossary Avoid word for Fragment. It is copied from mvpa.css, so changing it costs byte-identity with the source; fix it in mvpa.css first or leave it as a known departure — `script/semver/fragment.rb:4` → dismissed: the agreed design keeps fragment.rb identical to mvpa.css apart from the overrides code; the wording belongs to the source and changes there first
- [ ] Nit: `ConfigRecorder#environment` has no inline RBS signature, although `### Signatures` signs it as `#: (String, **untyped) -> void` — `test/config_template_test.rb:24` → fixed (Sign the recorder's environment method)
- [ ] Nit: `test_no_file_links_to_upgrading` matches only the literal `](UPGRADING.md`, so `](./UPGRADING.md)` or a reference-style link `[x]: UPGRADING.md` passes; the acceptance criterion says no file links to it. A grep today finds no such link — `test/changelog_upgrading_test.rb:66` → fixed (Count relative and reference-style links to UPGRADING.md)

## Round 2 — 2026-12-18 14:10 UTC — fa6a07e

No REVIEW.md or REVIEW.local.md at the repository root: the reviewer's default passes apply. `rake test`: 150 runs, 0 failures, 0 skips. RuboCop on `script`, `test`, `Rakefile` and `template/config.rb`: no offenses. Round 1's three fixes hold: the CHANGELOG header and 1.0.0 step 1 now cover both cases, `ConfigRecorder#environment` carries its signature, and the link test catches relative and reference-style links, proven by a fixture test. Bugs: none in the release, fragment or workflow code beyond round 1. Security: `ci.yml` runs on `pull_request` with `contents: read` and no persisted credentials; the write token reaches only the release step. Compliance: unchanged from round 1; no test weakened, skipped or deleted. Design: no new unsigned public method, Demeter chain, query loop or glossary Avoid word.

- [ ] Nit: `UPGRADING_LINK` is assigned twice on consecutive lines, so every run of the file prints "warning: already initialized constant ChangelogUpgradingTest::UPGRADING_LINK"; `stamped_changelog_test.rb` runs it three more times as a subprocess. Delete one of the two lines — `test/changelog_upgrading_test.rb:9` → fixed (Define the UPGRADING link pattern once)

## Round 3 — 2026-12-18 14:12 UTC — 2528839

No REVIEW.md or REVIEW.local.md at the repository root: the reviewer's default passes apply. `rake test`: 150 runs, 0 failures, 0 skips. RuboCop on `script`, `test`, `Rakefile` and `template/config.rb`: no offenses. Round 2's fix holds: `UPGRADING_LINK` is defined once, and `ruby -w test/changelog_upgrading_test.rb` prints no warning. Bugs: none; `script/semver/` still matches mvpa.css except the agreed `fragment.rb`, `semver.rb` and `stamp.rb` departures. Security: `ci.yml` reads only, with no persisted credentials; only the release step holds the write token. Compliance: unchanged from round 1; no test weakened, skipped or deleted. Design: no new unsigned public method, Demeter chain, query loop or glossary Avoid word beyond the round 1 `fragment.rb` comment, dismissed there.

No findings.
