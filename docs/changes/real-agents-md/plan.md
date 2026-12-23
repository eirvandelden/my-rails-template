# Plan: Generate a real AGENTS.md, not a symlink to the dotfiles

Author: Etienne van Delden. Status: accepted (2026-12-23). Type: bugfix. Delivery: step-by-step.

## Problem

`template/config.rb` runs `ln -sf ~/Developer/dotfiles/AGENTS.md agents.md`, so every generated app holds a symlink into the dotfiles repository. A tool that writes `AGENTS.md` in the new app writes through the link and replaces the dotfiles file. This happened while building skill-tree: the dotfiles `agents.md` was overwritten with the app's text. The link also puts a machine-specific absolute path into a public repository.

## Proposed outcome

A generated app has a real `AGENTS.md` that describes the app, with the sections What this is, Domain, Commands and Gotchas, and a `CLAUDE.md` that is a relative symlink to `AGENTS.md`. Nothing in a generated app links outside the app.

## Affected users and systems

- Etienne, when he runs `rails new -m template.rb`.
- Apps generated from now on. Apps generated earlier are not changed (clocky, happiness, journal_administration and sticker-app hold regular files, not links).

## Constraints

- The template text is generic: it uses the app name and tells the owner what to fill in. It names no personal path.
- `CLAUDE.md` links to `AGENTS.md` with a relative link, so it works in a clone and in a worktree.
- Tests are plain Minitest scripts on the template's own output (`ruby test/<name>_test.rb`).

## In scope

- `template/config.rb`: remove the `ln -sf` line, create `AGENTS.md` from a heredoc, and link `CLAUDE.md` to it.
- `template/finish.rb` and `README.md`: say `AGENTS.md` and `CLAUDE.md`, not `agents.md`.
- `TEMPLATE_STRUCTURE.md`: replace the `agents.md Symlink` section and the tree entry.
- A test for the new output.

## Out of scope

- Fixing apps generated earlier.
- An upgrade chapter in `UPGRADING.md`.
- Changing the template's own `AGENTS.md`.

## Acceptance criteria

- Applying `template/config.rb` runs no command that links to the dotfiles repository.
- Applying it creates `AGENTS.md` with the headings What this is, Domain, Commands and Gotchas.
- Applying it links `CLAUDE.md` to `AGENTS.md` with a relative target.
- No file in the repository tells a reader to link `agents.md` to the dotfiles.

## Decisions

- The generated `AGENTS.md` is a real file and `CLAUDE.md` points to it — Etienne's instruction.
- The fix is in my-rails-template, not only in skill-tree — Etienne's instruction.
- Apps generated earlier stay as they are — their files are regular files, so nothing overwrites the dotfiles (a default, not asked).

## Open questions

None.

## Design

Not affected: no object model changes. `template/config.rb` gets one heredoc and one `run "ln -s AGENTS.md CLAUDE.md"`, the way `create_file` already writes `.rubocop.yml` there.

## Files that change

- `template/config.rb`, `template/finish.rb`, `README.md`, `TEMPLATE_STRUCTURE.md`, `test/config_template_test.rb`.

## Order of work

1. Write the tests, run them, watch them fail.
2. Change `template/config.rb`.
3. Update the other files.
4. Run `ruby test/*_test.rb` and the linters.

## Risks

- A symlink created with `run` is not created in the test recorder. The test checks the recorded command, not the file system.

## Proof

- Applying `template/config.rb` runs no command that links to the dotfiles → `test/config_template_test.rb` `config does not link into the dotfiles`
- It creates `AGENTS.md` with the four headings → `test/config_template_test.rb` `config creates a real AGENTS.md`
- It links `CLAUDE.md` to `AGENTS.md` relatively → `test/config_template_test.rb` `config links CLAUDE.md to AGENTS.md`
- No file tells a reader to link into the dotfiles → check: `grep -rn "dotfiles/AGENTS" --exclude-dir=.git --exclude-dir=.worktrees .` prints nothing

Test setup: the existing `ConfigRecorder` records `create_file` and `run` calls.

---
Domain skills applied: None.
