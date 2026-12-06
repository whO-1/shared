# shared

Shared setup for all projects, used as a GitHub template: build and test on every PR, semantic versioning and GitHub releases from the pull request title.

## New project

1. **Use this template** → create the repository.
2. Settings → Actions → General → Workflow permissions → **Read and write permissions**.
3. Settings → Rules → Rulesets → New ruleset → **Import a ruleset** → `.github/rulesets/main.json` → Create.
4. Settings → General → Pull Requests: only **Allow squash merging** (default message: *Pull request title and description*), ☑ **Automatically delete head branches**.
5. Edit `ci/build.sh` and `ci/test.sh` for the project (keep them, even as no-ops).
6. Open PRs with a [Conventional Commits](https://www.conventionalcommits.org) title; merging releases the version.

To add it to an existing repository, copy `.github/workflows/checks.yml`, `release.yml`, `.github/rulesets/main.json` and `ci/`.

## Build and test

`checks.yml` (workflow **checks**) has two jobs, shown in a PR as `checks / pr-title` and `checks / build-test`:

- **`pr-title`** (PRs only): the title follows Conventional Commits.
- **`build-test`** (every PR to `main` and every push to `main`): **build** (`ci/build.sh`), then **test** (`ci/test.sh`). The check fails if either fails, or if a project has no `ci/build.sh` / `ci/test.sh`. Both run from the repository root on Ubuntu with `bash -eo pipefail`.

| Input | Default | Meaning |
|---|---|---|
| `build-command` | `bash ci/build.sh` | Build command |
| `test-command` | `bash ci/test.sh` | Test command |
| `working-directory` | `.` | Where both run |
| `python-version` / `node-version` / `dotnet-version` | none | Set up that language first (`actions/setup-*`) |

## Rules for `main` (`.github/rulesets/main.json`)

- Changes only through a pull request, **squash merge** only (the commit keeps the PR title the release reads); no approvals needed.
- Required checks: **`pr-title`** (title format) and **`build-test`** (build + tests), from GitHub Actions only.
- No force-push, no deleting `main`. Admins can bypass inside a PR only.

Templates don't copy settings: import the ruleset in every new repository. Rulesets on **private** repositories need GitHub Pro (or Team).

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
| `actions/pr-title` | Composite action: checks the PR title, reports the bump |
| `actions/build-test` | Composite action: build command, then test command |
| `semver-pr-title.yml` | Reusable workflow (older callers): checks the PR title |
| `semver-release.yml` | Reusable: next version, tag, GitHub release, release files |
| `build-test.yml` | Reusable workflow (older callers): build, then test |
| `checks.yml`, `release.yml` | Copied into every project; they use the actions and `semver-release.yml` from here `@main` (the copies of `actions/`, `build-test.yml` and `semver-*.yml` in a new project are unused and can be deleted) |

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
