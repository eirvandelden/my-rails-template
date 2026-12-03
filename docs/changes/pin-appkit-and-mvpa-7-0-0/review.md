## Round 1 — 2026-12-03T08:16Z — 6f9a098

- [ ] Nit: The `gh api ...dependabot-automerge.yml?ref=7.0.0` command is unquoted, so zsh fails with "no matches found" on the `?`. Quote the URL. — `UPGRADING.md:134` → fixed (Give the UPGRADING chapter the auto-merge caller workflow, not the reusable one)
- [ ] Important: The chapter's `gh api` path fetched appkit's reusable workflow (`workflow_call`), not the caller workflow the generator writes, so an old app got no working auto-merge. Found by the coordinator while fixing the nit. — `UPGRADING.md:134` → fixed (Give the UPGRADING chapter the auto-merge caller workflow, not the reusable one)

Compliance: every acceptance criterion maps to a test in the Proof list or to the `grep` check for UPGRADING; all exist and pass. No existing test was weakened. All test files and rubocop are green. Bugs, Security and Design: nothing found.

## Round 2 — 2026-12-03T09:00Z — e45bfd3

- [ ] Nit: A comment still names the deleted `theme_system.rb` as if it existed ("replacing the home-grown ThemeHelper/flash markup theme_system.rb/home.rb"). It reads as history, but a `grep theme_system` now finds a file that is gone. — `template/appkit.rb:209` → fixed (Stop naming the deleted theme_system.rb in a template comment)

Compliance: every acceptance criterion maps to a test in the Proof list or to the `grep` check for UPGRADING; all exist and pass. No existing test was weakened. All 15 test files and rubocop are green. `test_deleted_template_files_are_gone` now passes and the AGENTS.md gotcha is removed.
UPGRADING chapter `ee8e7e0`: the caller YAML matches appkit's `dependabot-automerge.yml.tt` at tag 7.0.0 (identical to main). `@7` is the major of `Appkit::VERSION` 7.0.0 and tag `7` exists upstream (same commit as `7.0.0`). The tag also holds the reusable `workflow_call` file the caller uses. The `ee8e7e0` SHA is the commit that changed `template/gems.rb`. The pin, duplicate-include, "do not re-run appkit:install" and verify steps are accurate. Bugs, Security and Design: nothing found.
