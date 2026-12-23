#!/usr/bin/env bash
# Puts the install page together: the page, the firmware, and the manifest that both
# the installer and the remote's Update button read.
# Usage: build_site.sh <tag> <folder with the firmware> <output folder>
set -euo pipefail

tag="$1"
firmware="$2"
out="$3"
repo_url="https://github.com/orkanm/HARem"
root="$(cd "$(dirname "$0")/../.." && pwd)"

mkdir -p "$out"
cp "$root/web/index.html" "$root/home_assistant/harem_package.yaml" "$root/Case/HARem-1.png" "$out/"
cp "$firmware/firmware.factory.bin" "$out/harem-$tag.factory.bin"
cp "$firmware/firmware.ota.bin" "$out/harem-$tag.ota.bin"

# "name" must equal the project name in the firmware, or the installer treats an update as
# a new device and erases its Wi-Fi.
# "version" must equal fw_version in the firmware, or the remote always offers an update
jq -n \
  --arg version "$tag" \
  --arg md5 "$(md5sum "$out/harem-$tag.ota.bin" | cut -d' ' -f1)" \
  --arg release "$repo_url/releases/tag/$tag" \
  '{
    name: "orkanm.harem",
    version: $version,
    home_assistant_domain: "esphome",
    builds: [{
      chipFamily: "ESP32-C3",
      parts: [{path: "harem-\($version).factory.bin", offset: 0}],
      ota: {
        path: "harem-\($version).ota.bin",
        md5: $md5,
        release_url: $release,
        summary: "Press the knob to wake the remote before you install. Then re-import the blueprint in Home Assistant."
      }
    }]
  }' > "$out/manifest.json"
