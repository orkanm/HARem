# Changelog

All notable changes to the HARem project will be documented in this file.

## [0.8.1](https://github.com/orkanm/HARem/compare/v0.8.0...v0.8.1) (2026-12-23)


### Bug Fixes

* make Take control work in ESPHome Device Builder ([644cba6](https://github.com/orkanm/HARem/commit/644cba6884f7fa9f7a3f22b217d2c8ee99dbda1a))

## [0.8.0](https://github.com/orkanm/HARem/compare/v0.7.1...v0.8.0) (2026-12-23)


### Features

* Add Press & Twist bulk room power control with confirmation prompt ([c1046b3](https://github.com/orkanm/HARem/commit/c1046b384cd5738ffcc315173f52612422243c23))
* Add Press & Twist bulk room power control with confirmation prompt ([b23fead](https://github.com/orkanm/HARem/commit/b23fead3b8f0b1b031251219860da8592391fe7c))
* ask for confirmation before unlocking a lock ([5e626f6](https://github.com/orkanm/HARem/commit/5e626f608390a1fc0690a07e3578ee844ff0b566))
* **blueprint:** add 5s inactivity timeout for device dimming/volume control overlays ([1580885](https://github.com/orkanm/HARem/commit/15808853eccb8e3bc7c540176b1c2d01268cb469))
* **case:** Add updated FreeCAD design (v2.0) ([30a77e7](https://github.com/orkanm/HARem/commit/30a77e7a69b64c6c0c938a4ec50f40c90e693457))
* install from the browser with no shared passwords ([abe394f](https://github.com/orkanm/HARem/commit/abe394f38094ddf7470fc9bec93281f268ac1bfa))
* **remote:** implement standalone Demo Mode for offline demonstration ([9c10490](https://github.com/orkanm/HARem/commit/9c104907fda9bb61e29fccdaffa61d6734a223b9))
* **remote:** implement standalone Demo Mode for offline demonstration ([4afe85b](https://github.com/orkanm/HARem/commit/4afe85bcd2731fb04148c614fa3a94b7226af279))
* show a QR code for joining the setup hotspot ([ee4b771](https://github.com/orkanm/HARem/commit/ee4b7714393b999d78baf453a81f00d0cf4daaf4))


### Bug Fixes

* **blueprint:** dismiss active overlay on click without triggering navigation or toggles ([d18b5c2](https://github.com/orkanm/HARem/commit/d18b5c2fbf4b69e89ea411ccfc97cd1500139430))
* **blueprint:** dismiss active overlay on long press without exiting room menu ([cf915ed](https://github.com/orkanm/HARem/commit/cf915ed935a43803ae4f231af58ba5169821cde9))
* **blueprint:** preserve optimistic percentage status and fix false off fallback ([857e5d6](https://github.com/orkanm/HARem/commit/857e5d643908522b67f01e48929bb01950b13f0d))
* **blueprint:** synchronize line 5 rendering on overlay dismissal ([7d27b6d](https://github.com/orkanm/HARem/commit/7d27b6db6b7f8e56fc4c68b6986acb2e09a4274f))
* keep the sleep timer running after a press on the hotspot screen ([0d35ffa](https://github.com/orkanm/HARem/commit/0d35ffa7a09aee27ce6142db577331df63d3ac6e))
* make clicks work on locks and covers ([4a4c47f](https://github.com/orkanm/HARem/commit/4a4c47f28f4116a2a044ad978687c9f9fad56854))
* recover when a Wi-Fi update fails partway ([e3f42b3](https://github.com/orkanm/HARem/commit/e3f42b3b00a5c2cecb177431e117ce5df8704b7b))
* release LOCK after press-and-twist on items that can't be adjusted ([7445f7b](https://github.com/orkanm/HARem/commit/7445f7b1ea540076f132a674374410269e140efe))
* **remote:** add 5s timeout, long-press exit, and overlay control_mode sync for bulk room power mode ([844c260](https://github.com/orkanm/HARem/commit/844c26093a65ca6802979d2647b28d8e2a460438))
* **remote:** add ON/OFF toggle support for dimmable light and speaker entities in Demo Mode ([07cb53c](https://github.com/orkanm/HARem/commit/07cb53c553573ec284ec48841d5e97e01475d380))
* **remote:** fix bulk room power control event sending and confirmation click ([#42](https://github.com/orkanm/HARem/issues/42)) ([fdb8631](https://github.com/orkanm/HARem/commit/fdb863105128e6bd4ab8b419d7165d0f6efc73e8))
* **remote:** prevent settings/menu changes behind wifi failed overlay ([#42](https://github.com/orkanm/HARem/issues/42)) ([6bb2371](https://github.com/orkanm/HARem/commit/6bb237171f16e8002256e4f8053dd9bed509b033))
* reset the PIN flow on every exit and lock out repeated wrong PINs ([4c89d2e](https://github.com/orkanm/HARem/commit/4c89d2e4f2100287aae2a2cc118e21c4b4d00e8e))
* restore the right room when going back in Guest Mode ([ebe69cc](https://github.com/orkanm/HARem/commit/ebe69ccd4062fe7e88458c26409c4593a482a596))
* show current on/off state after waking ([3b06f6f](https://github.com/orkanm/HARem/commit/3b06f6f6bb76e7a49cfcdd27a57f46ea32e382cd))
* show the configured hotspot password instead of a fixed one ([97cb6d3](https://github.com/orkanm/HARem/commit/97cb6d3b77c093b3b35f540b5c56768f8760a0e9))
* size the scrollbar from the list being shown ([fdb2113](https://github.com/orkanm/HARem/commit/fdb2113b13833e9ed823bc418483bb63eb798ebf))
* use color_temp_kelvin when dimming ([8d2e680](https://github.com/orkanm/HARem/commit/8d2e68044a8f46b0227bd2eba2e8784410f085b1))

## [v0.8.0] Upgrade notes and details

> [!IMPORTANT]
> Update **both** parts: install the firmware on the remote, and replace the blueprint file in Home Assistant and reload Automations. See [Updating](docs/installation.md#updating).

**What works differently now**
- Clicking a lock or cover operates it. Before, nothing happened.
- Unlocking needs a second click.
- Five wrong Guest Mode PINs block PIN entry for 60 seconds.

### Added
- **Install from the browser**: The [install page](https://orkanm.github.io/HARem/) installs HARem over USB and asks for your own Wi-Fi. The download no longer contains shared passwords: Home Assistant creates a key for each remote, and each remote makes its own hotspot password. New versions appear as an update in Home Assistant.
- **First setup**: A remote with no Wi-Fi saved shows `WIFI SETUP` and stays awake for 10 minutes.
- **Hotspot QR code**: The `WIFI SETUP` and `WIFI FAILED!` screens show a QR code that joins the hotspot, next to its name and password.
- **Unlock confirmation**: Clicking a locked lock now shows `Unlock <name>?` and only a second click unlocks it. The prompt closes after 5 seconds, on turning the knob, or on a long press. Double clicks and old prompts are ignored. Locking still takes one click.

### Changed
- **Blueprint cleanup**: The room and device lists are each defined once and reused, with no change in behavior.
- **Version name**: The firmware version no longer ends in `-DEMO-MODE`. Demo Mode itself is still in the settings menu.
- **Releases**: Release Please now sets the version number, updates this changelog and publishes the firmware. See [Releasing](docs/releasing.md).
- **Docs**: Reviewed against the code and the PCB design. Corrected timings, low-battery behavior, display power and charging circuit, and Python version. Added update steps, bulk control and Guest Mode setup, and the default PIN. Setup steps now live in one place.

### Fixed
- **Guest PIN bypass**: Cancelling "Change PIN" with a long press left the flow half-finished, so the next person could set a new PIN without knowing the old one. Every way out of the PIN screen (long press, 4s settings hold, hotspot screen, screen standby) now resets it.
- **PIN guessing**: Five wrong PINs (guest unlock or verify-old) lock PIN entry for 60 seconds and show `TOO MANY TRIES`. The count survives deep sleep. After a lockout, each further wrong PIN locks again until the correct one is entered.
- **Release build**: Tagged builds failed because of a misplaced option, and the firmware file was looked for in the wrong folder. A missing file now fails the build instead of passing unnoticed.
- **Failed updates**: If a Wi-Fi update fails or its connection drops, the remote shows `Update failed` and works again instead of ignoring all input until a restart.
- **Hotspot password**: The `WIFI FAILED!` screen shows the password you configured (`harem_ap_password`) instead of a fixed one, which was also printed in the docs.
- **Locks and covers**: Clicking them now locks/unlocks or opens/closes. Starting to move counts as success, with a longer wait (15s locks, 30s covers) before `Failed!`.
- **Stuck LOCK**: Press & Twist on an item that can't be adjusted, or in an empty room, now shows `Not Supported !` for 1.5s and releases LOCK. A long press also releases it.
- **Old state after waking**: The remote now sends `wake` instead of `refresh` when it wakes, and the blueprint recomputes the item's status. `refresh` still keeps the last status right after dimming.
- **Scrollbar size**: `menu_total` is set from the list being shown, including after entering or leaving a room, toggling Guest Mode, and for empty lists. Going back in Guest Mode returns to the right room.
- **Color temperature while dimming**: Uses `color_temp_kelvin` instead of the removed `color_temp`.
- **Hotspot screen battery drain**: Pressing the knob on `WIFI FAILED!` no longer stops the sleep timer for good. Turning the knob during an OTA update no longer restarts it.

## [v0.7.2] - 2026-07-31

### Added
- **Demo Mode Settings Selection**: Refactored Demo Mode in the Settings menu to function consistently with other editable settings. Clicking selects the item (`Demo: [ON]` / `Demo: [OFF]`), dial rotation toggles the state, and clicking again confirms the selection.

### Fixed
- **Hotspot Overlay Input Protection (Issue #42)**: Added input guards for rotary rotation and encoder button presses when the Wi-Fi AP active (`wifi_component.is_ap_active()`) or OTA active (`ota_active`) overlay screen is displayed, preventing background settings or menu modifications. Active settings modes (`settings_mode`, `edit_mode`, `guest_pin_mode`, `control_mode`) are automatically reset to `false` upon entering hotspot mode.
- **Bulk Room Power Control & Click Confirmation**: Removed restrictive local dimmable `st.find("*")` check on ESP32 so Press & Twist events (`rotate_cw_hold` / `rotate_ccw_hold`) are forwarded to Home Assistant on both room items and dimmable items. Updated short-click handler in control mode to execute `send_click_event` when a confirmation prompt (`Turn ON Room?` / `Turn OFF Room?`) is active, enabling Home Assistant to execute the bulk room power command.
- **Linear Scrolling**: Fixed a bug where short menus (fewer than 5 items) padded the display with empty lines that wrapped improperly, causing blank gaps. Changed the logic to clamp list elements in short menus while retaining infinite circular scrolling for larger ones.
- **Dimming Status Evaluation**: Fixed an issue where the remote reported dimmable lights as "Not Supported !" because the entity was missing a `friendly_name` and the status template scoping prevented the dimming support asterisk (`*`) from rendering properly. Jinja loops scoping was simplified to directly fetch by modulus. Added a fallback to `object_id` when `friendly_name` is missing to prevent invisible elements.
- **Overlay Click Passthrough**: Fixed an issue where pressing the button while an active feedback overlay (e.g., "Living Room ON", "Living Room OFF", "Turning Off...") was displayed caused the remote to navigate into the room menu and toggle a device inside that room. Button presses while an active feedback overlay is showing now cleanly dismiss the overlay without triggering menu navigation or entity state changes.
- **Stale Status String Overwrite**: Fixed an issue where adjusting entity percentage (brightness/volume) caused the status string on the right of the entity to revert to an old value upon exiting control mode. The Blueprint now preserves the optimistic status string during `refresh` events and prevents active (`on`/`playing`) entities from falling back to `(off)` when Home Assistant attribute updates are delayed.
- **Line 5 Rendering Lag**: Fixed a visual delay where Line 5 appeared slightly after Lines 1–4 when returning from overlay screens in room menus. Removed premature `line_5` clearing service calls during overlay dismissal so that ESPHome renders all 5 menu lines simultaneously.
- **Bulk Room Power Timeout & Long Press Exit**: Extended bulk power confirmation prompt timeout to 5 seconds of inactivity and added support for long pressing the dial (`action: back`) on `ROOT` to immediately dismiss the prompt without executing the action.
- **Device Dimming & Volume Overlay Timeout**: Added a 5-second inactivity timeout for individual device brightness and volume adjustments. When dial rotation ceases for 5 seconds (or upon click/long-press), the overlay automatically clears and ESPHome exits control mode.
- **Long Press Overlay Dismissal in Rooms**: Fixed an issue where long pressing the dial (`action: back`) while an overlay was active inside a room menu incorrectly exited to `ROOT`. Long pressing while an overlay is active now only dismisses the overlay and keeps the user inside the current room menu.


## [v0.7.0] - 2026-05-02

### Added
- **UI Redesign**: Moved the vertical scrollbar to the left side and replaced the `>` bullet with a full-width outline selection box for a cleaner, modern look.
- **UI Masking**: Implemented a vertical hardware-accelerated mask at `x=0-5` to ensure marquee text doesn't spill over into the scrollbar area.
- **Synchronized Refresh**: Added a dedicated `refresh` event handler to the Blueprint and Remote to ensure the menu redraws instantly after adjustment overlays disappear.

### Fixed
- **Battery Logic**: Re-mapped battery percentage calculation to the correct voltage sensor and fixed the low-battery alert trigger threshold. Added hysteresis logic to prevent the percentage from incorrectly increasing during small voltage bounce-backs.
- **Battery Persistence**: Configured battery percentage and its baseline voltage to persist in RTC memory across deep sleep cycles.
- **Overlay Rendering**: Fixed an issue where the scrollbar and selection box were incorrectly drawn over local overlay warnings (like "Not Supported !").
- **UI Alignment**: Adjusted the top bar spacing to prevent the WiFi signal from being hidden behind the scrollbar mask and removed hyphens from the settings title to save space.
- **Scrollbar Stability**: Hardened the scrollbar logic with fallback values for `menu_total` to prevent the thumb from disappearing during transient network drops.
- **UI Artifacts**: Fixed "empty pixels" on the scrollbar corners by adjusting the selection box padding and drawing order.

---

## [v0.6.3] - 2026-04-12

### Fixed
- **Dimming Payload Rejections**: Bypassed a severe bug in the IKEA Home Smart integration where dimming commands caused fatal cache crashes by implicitly mapping `hs` capabilities against exclusively white-spectrum bulbs. Solved by dynamically injecting `color_temp` fallback variables explicitly into all `light.turn_on` action dictionaries natively within the Blueprint.
- **Pending Payload Interruptions ("Screen Stuck")**: Pressing the physical dial to confirm a dimming adjustment actively aborted any queued `250ms` payload payloads because the Home Assistant Blueprint ran in `mode: restart` during the event stream. The ESPHome firmware was refactored to bypass the Blueprint entirely and hit the underlying `input_text.set_value` HA Service natively. Additionally mitigated a C++ serialization fault in ESPHome by using invisible spaces (`" "`) instead of empty strings (`""`) to prevent board panic reboots.
- **Tracking Math Artifacts & Rubber-Banding**: Transitioned the visual dimming percentage tracker away from `Line 5` into the active parenthetical display string on `Line 3 Status` (e.g., `(30%) *`). Added rigorous 10% grid-snapping bounds, preventing confusing Zigbee physical approximations (like `29%`) from drifting into the UI during physical reads, and fixed an active-polling zero-bounds bug that stripped tracking strings aggressively when overshooting `(off)`.
- **Stale Room Name on Line 5**: Lines 4 and 5 were rendered whenever `.has_state()` returned true, which persists even after HA sends an empty string. Added `state != ""` guard matching the existing behaviour of line 3.
- **'Activating...' Stuck for 10 Seconds (Blueprint)**: The blueprint had its own separate 10s timeout. Reduced to **3 seconds**. Additionally, `scene`, `script`, and `button` entities never produce a detectable state change after activation, so the `wait_template` always timed out and wrongly showed **Failed!**. These instant-action entities now skip the wait and clear the overlay after 1 second instead.
- **Control Screen Persists After Deep Sleep Wake**: When the device entered deep sleep during a dimming (control mode) session, HA retained the stale `overlay` (e.g. `Bright 75%`, `MAX 100%`) and `line_5` brightness values. On wake-up, these were pushed back to the display. Fixed by (1) firing `clear_overlay` to HA on the first API reconnect after a deep sleep wake, and (2) extending the `is_stale_feedback` filter to also suppress `MAX`/`MIN` overlay texts, not just `Bright`/`Vol`.
- **False 'Failed!' Output on Slower Networks**: Increased the blueprint `wait_template` timeout safely up from 3 seconds to 5 seconds to completely eliminate frustrating "Failed!" overlay messages when interacting with gracefully fading Zigbee lights or Matter-over-Thread networks, which occasionally take ~3.5s to formally report a state change.
- **Outdated Device States on Wakeup**: Patched a UI desync vector where waking the screen (standby or deep sleep) would display stale cached information from hours prior if devices were modified elsewhere (like the HA App). Implemented an implicit `refresh` event boundary to force an unprompted state synchronization on wakeup.

---

## [v0.6.2] - 2026-02-12

### Added
- **Interactive Visualizers**: Integrated KiCanvas for interactive Schematics and PCB Layouts.
- **3D Design**: Added high-quality STEP model for industrial-grade enclosure design.
- **WiFi Provisioning**: Enabled **Improv Serial** and **Captive Portal** for easy setup on new networks.
- **Brand Identity**: Added ESPHome branding and corrected GitHub language detection.
- **Dashboard Integration**: Added `dashboard_import` for seamless ESPHome integration.

### Changed
- **Power Optimization**: Documented ultra-low-power design and standardized 1M/1M battery divider specs.
- **Repository Hygiene**: Optimized `.gitignore` and `.gitattributes` for a cleaner developer experience.
- **Hardware Accuracy**: Aligned all diagrams and specifications with the final PCB design.

---

## [v0.2] - 2026-01-03

### Added
- **One-Click Setup Package**: Added `home_assistant/harem_package.yaml` to automate helper and automation creation.
- **Home Assistant Blueprint**: Added `blueprints/harem_remote.yaml` for a UI-driven setup experience.
- **Emergency Hotspot Display**: The remote now displays WiFi failure alerts with the fallback hotspot name and password.
- **Security Hardening**: Rotated all API keys, OTA, and AP passwords.
- **Improved CI**: Optimized GitHub Actions to use `pip` for faster and more reliable firmware builds.

### Changed
- Refined rotary encoder timing and click sensitivity.
- Updated documentation with streamlined setup paths (Package vs Blueprint vs Manual).
- Synchronized local display passwords with secure secrets.

---

## [v0.1] - 2026-01-01

### Added
- Initial core firmware with 5-line menu system.
- Marquee scrolling for long device names.
- Standby mode and power management.
- Dynamic area and entity discovery via Home Assistant events.
- Initial GitHub Actions implementation for automated builds.
