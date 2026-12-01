# shared

Shared setup for all projects, used as a GitHub template: semantic versioning and GitHub releases from the pull request title.

## New project

1. **Use this template** → create the repository.
2. Settings → Actions → General → Workflow permissions → **Read and write permissions**.
3. Open PRs with a [Conventional Commits](https://www.conventionalcommits.org) title; merging releases the version.

To add it to an existing repository, copy `.github/workflows/pr-title.yml` and `release.yml`.

## Versioning from the PR title

| PR title | Release |
|---|---|
| `type!: …` (e.g. `feat!:`) or `BREAKING CHANGE:` in the description | major |
| `feat: …` | minor |
| `fix: …` / `perf: …` / `refactor: …` | patch |
| `docs:` / `chore:` / `ci:` / `test:` / `style:` / `build:` / `revert:` | none |

Scope is optional: `feat(api): …`. The first `feat` in a repository without tags releases `v0.1.0`.

On merge, `release.yml` tags the merge commit with the next version and creates the GitHub release with the PR description as notes. Files listed in `files` get the version stamped in (`{{VERSION}}`), are attached to the release and kept as a workflow artifact.

## Workflows

| File | Role |
|---|---|
| `semver-pr-title.yml` | Reusable: checks the PR title, reports the bump |
| `semver-release.yml` | Reusable: next version, tag, GitHub release, release files |
| `pr-title.yml`, `release.yml` | Callers copied into every project; they call the reusable ones `@main` (the copies of `semver-*.yml` in a new project are unused and can be deleted) |

Projects call `@main`, so every change merged here applies to all projects at their next run — keep `main` working (changes go through PRs). To stay on one major version instead, call `@v1` / `@v2`; those tags follow the latest release of that major.

### Inputs

| Input | Default | Meaning |
|---|---|---|
| `tag-prefix` | `v` | Tag prefix |
| `initial-version` | `0.0.0` | Base when the repo has no tag yet |
| `minor-types` / `patch-types` | `feat` / `fix perf refactor` | Types per bump; `!` or `BREAKING CHANGE:` is always major |
| `types` (title check) | `feat fix perf refactor docs chore ci test style build revert` | Allowed types |
| `require-scope` (title check) | `false` | Require `type(scope):` |
| `files` | none | Files to attach, one per line |
| `stamp-placeholder` | `{{VERSION}}` | Replaced by the tag inside `files`; empty = no stamping |
| `artifact-name` / `retention-days` | `release-files` / `90` | Workflow artifact for `files` |
| `major-tag` | `false` | Move a floating major tag (`v1`) to the new release |

Outputs: `bump` (both), `tag` (release).

## This repository is private

Other repositories can call its workflows only when **Settings → Actions → General → Access** is set to *Accessible from repositories owned by the user* (or the organisation). This repository releases itself with the same workflows and moves `v1`, `v2`… to each release of that major. Latest release: [releases/latest](https://github.com/whO-1/shared/releases/latest).
