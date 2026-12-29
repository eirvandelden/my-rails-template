# Glossary

- **Fragment** — one `changelog.d/<branch-slug>.md` file a pull request adds: a `level` in front matter and `### Added`, `### Changed`, `### Fixed` and `### Upgrading` sections. Avoid: changelog entry (for the file), changeset.
- **Level** — `patch`, `minor` or `major`, the size of a change for the next version; the highest level of the fragments wins. Major: apps generated earlier must act, so the fragment has numbered Upgrading steps. Minor: new or changed generated output, no step required. Patch: a fix in generated output, docs, tests, CI or release tooling. Avoid: bump type, label.
- **Release commit** — a commit on `main` with the subject `Release X.Y.Z` that changes only `VERSION`, `CHANGELOG.md` and `changelog.d/`. Avoid: version bump commit.
- **Template version** — the `X.Y.Z` in the root `VERSION` file; a generated app records it as `config.x.template_version`. Avoid: app version, gem version.
