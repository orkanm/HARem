# Releasing

[Release Please](https://github.com/googleapis/release-please-action) sets the version number, updates `CHANGELOG.md` and publishes releases. Don't change the version or create version tags by hand.

## How a release is made

1. Changes are merged into `main` with commit messages in the format below.
2. Release Please opens a release pull request, or updates the one that is already open. It contains the next version and its changelog entry.
3. Install the firmware from `main` on a remote and try it.
4. Merge the release pull request. This creates the tag and the GitHub release, then builds the firmware and adds the `.factory.bin` file to the release a few minutes later.

If the firmware build fails after step 4, open the failed run under **Actions** and choose **Re-run failed jobs**.

## Commit messages

Release Please reads the start of each commit message:

| Commit message | Example: next version after 0.8.0 |
| :--- | :--- |
| `fix: scrollbar shows the wrong length` | 0.8.1 |
| `feat: add favourites` | 0.9.0 |
| `feat!: change the menu events` (an old blueprint or firmware stops working) | 1.0.0 |
| `docs:`, `chore:`, `ci:`, `refactor:` | No release |

A message without one of these prefixes doesn't count towards a release. If you squash a pull request, its title becomes the commit message, so the title needs the prefix.

To edit a changelog entry, change it in the release pull request just before merging. Release Please rewrites the entry whenever `main` changes.

## One-time GitHub setting

Under **Settings > Actions > General > Workflow permissions**, turn on **Allow GitHub Actions to create and approve pull requests**. Without it, Release Please can't open the release pull request.

GitHub doesn't run the build check on the release pull request itself, because an action opened it. That pull request changes only the version and the changelog, and the same code was already built on `main`.

## Files

- `release-please-config.json`: settings.
- `.release-please-manifest.json`: the last released version. Release Please updates it.
- `remote_controller.yaml`: the `x-release-please-*` comments mark the version numbers it updates, so keep them.
- `.github/workflows/build_and_release.yml`: runs Release Please and builds the firmware.
