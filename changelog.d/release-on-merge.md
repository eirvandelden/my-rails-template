---
level: minor
---

### Added
- **Releases on merge** — every merge to `main` releases a semver version with a tag, a GitHub Release and a `CHANGELOG.md` section. A pull request adds a fragment in `changelog.d/`.
- **Template version** — a generated app records the template version it came from as `config.x.template_version` in `config/application.rb`.

### Changed
- **Changelog** — `UPGRADING.md` moved into `CHANGELOG.md` as versions 1.0.0 to 3.0.0.
