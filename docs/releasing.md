# Releasing

[Release Please](https://github.com/googleapis/release-please-action) sets the version number, updates `CHANGELOG.md` and publishes releases. Don't change the version or create version tags by hand.

## How a release is made

1. Changes are merged into `main` with commit messages in the format below.
2. Release Please opens a release pull request, or updates the one that is already open. It contains the next version and its changelog entry.
3. Install the firmware from `main` on a remote and try it. Compile `harem_public.yaml` too if you changed it or `harem_hotspot.yaml`.
4. Merge the release pull request. This creates the tag and the GitHub release, then builds the public firmware. A few minutes later the `.factory.bin` file is on the release and the [install page](https://orkanm.github.io/HARem/) offers the new version. Remotes installed from that page show the update in Home Assistant.

If the firmware build fails after step 4, open the failed run under **Actions** and choose **Re-run failed jobs**. Don't choose **Re-run all jobs**: the release already exists by then, so the publishing jobs are skipped.

To publish the install page again for an existing release, open **Actions > Build and Release Firmware**, choose **Run workflow** and enter its tag, such as `v0.8.0`. This doesn't change the release itself.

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

## One-time GitHub settings

**Install page:** under **Settings > Pages**, set **Source** to **GitHub Actions**. Without it, the **Publish Install Page** job fails. Change the setting, then publish the page again as described above.

**Release pull request:** under **Settings > Actions > General > Workflow permissions**, turn on **Allow GitHub Actions to create and approve pull requests**. Without it, Release Please can't open the release pull request.

GitHub doesn't run the build check on the release pull request itself, because an action opened it. That pull request changes only the version and the changelog, and the same code was already built on `main`.

## Files

- `release-please-config.json`: settings.
- `.release-please-manifest.json`: the last released version. Release Please updates it.
- `harem_base.yaml`: the `x-release-please-*` comments mark the version numbers it updates, so keep them.
- `harem_public.yaml`: the only firmware that is published. Never put a password, key or Wi-Fi name in it or in the files it includes.
- `harem_custom.yaml`: loaded from `main` by everyone who chose **Take control** in ESPHome Device Builder, so changes on `main` reach them without a release. Don't rename it.
- `web/index.html` and `.github/scripts/build_site.sh`: the install page and the script that adds the firmware to it.
- `.github/workflows/build_and_release.yml`: runs Release Please, builds the firmware and publishes the install page.
