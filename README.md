# sure-hardened

Hardened container images for [Sure](https://github.com/we-promise/sure), the community fork of Maybe Finance,
as self-hosted on an Unraid server. This repository only holds build files; the application code is Sure's.

> Sure is based on Maybe Finance and is **not affiliated with or endorsed by Maybe Finance Inc.**
> "Maybe" is a trademark of Maybe Finance Inc. This repository is not affiliated with the Sure maintainers either.

## Images

| Image | Built from | What changes |
|---|---|---|
| `ghcr.io/sidimam/sure-hardened:<sure version>` | Sure at the stable tag in `VERSION` | `apt-get upgrade`, no test gems (`BUNDLE_WITHOUT=development:test`, removes selenium-manager), gems from `gem-updates.txt` bumped to the versions already fixed on Sure's `main` |
| `ghcr.io/sidimam/sure-postgres:18` | `postgres:18-alpine` | `apk upgrade`, `gosu` removed, runs as `postgres` (70) |
| `ghcr.io/sidimam/sure-redis:8` | `redis:8-alpine` | `apk upgrade`, runs as `redis` (999) |

Each image is also tagged `<version>-<yyyymmdd>` (for rollback) and `latest`.

## How it builds

GitHub Actions (`.github/workflows/build.yml`) builds every image on push and **every Saturday from scratch** (Unraid auto-updates containers on Sunday at 00:00),
scans it with Trivy (pinned version) and pushes it only if no HIGH/CRITICAL vulnerability with an available fix
is left. HIGH/CRITICAL findings without an upstream fix (mostly Debian libraries pulled in by libvips) are shown in
the job log and picked up by the next weekly rebuild once Debian ships the fix.

`prepare.sh` clones Sure at the tag in `VERSION`, applies the Gemfile change from Sure commit `36f1cf8bb`
(image_processing 2.2 + explicit ruby-vips), runs `bundle lock --update <gems> --conservative` and copies the
`Dockerfile` of this repository (Sure's own, plus the changes above).

## Updating

- **New Sure release:** set `VERSION` to the new stable tag (never `-alpha`), drop from `gem-updates.txt` the gems
  that the release already ships fixed, compare Sure's `Dockerfile` with ours, push.
- **New vulnerable gem:** the Trivy step fails; add the gem to `gem-updates.txt` if `bundle lock --conservative`
  can fix it within Sure's constraints.

## License

AGPL-3.0, like Sure (see `LICENSE`).
