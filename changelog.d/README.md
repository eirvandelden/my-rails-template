# Changelog fragments

A pull request adds one file here, `changelog.d/<branch-slug>.md`, and never edits `CHANGELOG.md`. The release workflow reads every fragment on `main`, stamps the next version and deletes the fragments it used.

```markdown
---
level: minor
---

### Added
- **Name** — what an app gets.
```

`level` is `patch`, `minor` or `major`. A `major` fragment needs a numbered `### Upgrading` section; a lower level must not have one. A step may continue on lines indented by at least two spaces, such as a fenced snippet; blank lines inside the section are dropped, and any other line there is refused. Sections are `### Added`, `### Changed`, `### Fixed` and `### Upgrading`.

The level says what apps generated earlier must do:

- `major`: they must act, so the fragment has numbered `### Upgrading` steps.
- `minor`: new or changed generated output, no step required.
- `patch`: a fix in generated output, docs, tests, CI or release tooling.
