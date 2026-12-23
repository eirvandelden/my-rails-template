# Review: real-agents-md

## Round 1 — 2026-12-23T14:13Z — 335d29e

No `REVIEW.md` or `REVIEW.local.md` at the repository root: the reviewer's default passes apply. All 15 test files pass (`ruby test/<name>_test.rb`); RuboCop reports no offenses on the three changed Ruby files.

Bugs: none. `app_name` is already used by `template/lint_toolchain.rb`, so the generator exposes it in templates. `bin/setup`, `bin/rails test` and `bin/rubocop` all exist in a generated Rails 8.1 app. `ln -sf AGENTS.md CLAUDE.md` runs in the app root, where the old `ln -sf` also ran.

Security: none. The commit removes the absolute dotfiles path from the public template. The generated `AGENTS.md` holds no path or secret, and `test_config_agents_md_names_no_personal_path` guards that.

Compliance:
- No command links to the dotfiles → `test/config_template_test.rb` `test_config_does_not_link_into_the_dotfiles`
- `AGENTS.md` has the four headings → `test_config_creates_a_real_agents_md`
- `CLAUDE.md` links to `AGENTS.md` relatively → `test_config_links_claude_md_to_agents_md`
- No file tells a reader to link into the dotfiles → grep check; see the second nit
- No existing test is weakened, skipped or deleted.

Design: no object model, no public Ruby method, no query. No `GLOSSARY.md` exists.

- [ ] Nit: `plan.md` scope says "replace the `agents.md Symlink` section and the tree entry", but the tree entry is only deleted. The repository's own `AGENTS.md` and `CLAUDE.md -> AGENTS.md` are now missing from the structure tree. Add them next to `README.md` — `TEMPLATE_STRUCTURE.md:31` → fixed (List AGENTS.md and CLAUDE.md in the structure tree)
- [ ] Nit: the Proof check `grep -rn "dotfiles/AGENTS" --exclude-dir=.git --exclude-dir=.worktrees .` does not print nothing: it matches `plan.md` itself (lines 7 and 78). Exclude `docs/changes` in the check, or record the evidence as "matches only the change folder" — `docs/changes/real-agents-md/plan.md:78` → dismissed: deliver removes docs/changes/real-agents-md in its own commit, so after delivery the grep prints nothing, and the match is the plan quoting the old line

## Round 2 — 2026-12-23T14:40Z — 99c4210

No `REVIEW.md` or `REVIEW.local.md` at the repository root: the reviewer's default passes apply. All 15 test files pass (`ruby test/<name>_test.rb`); RuboCop reports no offenses on the three changed Ruby files. No uncommitted change besides this file.

Round 1 follow-up: `99c4210` adds `AGENTS.md` and `CLAUDE.md -> AGENTS.md` to the structure tree at `TEMPLATE_STRUCTURE.md:31-32`. Both entries match the index: `AGENTS.md` is a regular file (mode 100644) and `CLAUDE.md` is a symlink (mode 120000) to `AGENTS.md`. The `README.md` link `[AGENTS.md](AGENTS.md)` now resolves to a tracked file. The dismissal of the grep nit holds: the only matches are in `docs/changes/real-agents-md/`, which deliver removes.

Bugs: none. The fix commit touches only documentation.

Security: none.

Compliance: all four acceptance criteria hold, as in round 1. No existing test is weakened, skipped or deleted.

Design: no change since round 1.

No findings.
