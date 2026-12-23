# ESPHome Generic Remote Controller - Project Walkthrough

A universal, maintenance-free remote controller for Home Assistant, powered by ESPHome. It automatically discovers your Rooms and Devices, rendering them on a crisp OLED display.

## System Architecture

The remote operates as a "Thin Client". It handles physical I/O and displaying text, while Home Assistant handles all logic, state management, and menu rendering.

```mermaid
sequenceDiagram
    participant U as User
    participant R as ESPHome Remote
    participant HA as Home Assistant
    
    U->>R: Rotates Knob (Next)
    R->>HA: Fires event 'esphome.remote_action' (action: next)
    
    rect rgb(30, 30, 45)
        note right of HA: Automation Triggered
        HA->>HA: Calculate new Index
        HA->>HA: Fetch Areas/Devices List
        HA->>HA: Determine text for 5 Lines
    end
    
    HA-->>R: Updates 'input_text.harem_line_1'
    HA-->>R: Updates 'input_text.harem_line_2'
    HA-->>R: Updates 'input_text.harem_line_3' (Selected)
    HA-->>R: Updates 'input_text.harem_line_4'
    HA-->>R: Updates 'input_text.harem_line_5'
    
    R->>U: Display Refreshes
```

## Features

### 1. Zero-Maintenance Menu
*   **Dynamic**: No hardcoding device names on the chip.
*   **Auto-Sync**: Add a light to a room in HA -> It appears the next time the remote redraws the list.
*   **Hierarchical**: `Areas List` -> `Entities List` -> `Toggle Entity`.

### 2. High-Density Display
*   **5 Lines of Context**:
    *   **Lines 1, 2, 4, 5**: Contextual items (Small Font 10px).
    *   **Line 3**: Selected Item and its state, highlighted with a **full-width outline box**.
*   **Vertical Scrollbar**: Positioned on the **left side** for better accessibility and aesthetics.
*   **Marquee Effect**: Long text on the selected line auto-scrolls with a hardware-accelerated UI mask to prevent spillover.

### 3. Navigation Controls
*   **Rotate**: Scroll Up/Down.
*   **Click (under 0.8s)**: Enter Room / Operate Device: toggle it, open or close a cover, or lock a lock. Unlocking asks `Unlock?` first; wait a moment, then click again within 5s to confirm.
*   **Press & Twist on a device**: Change brightness or volume in 10% steps. After the first step, keep turning without pressing, then click to finish. It also ends after 5s without turning. Devices that can't be adjusted show `Not Supported !`.
*   **Press & Twist on a room**: Turn the whole room on (clockwise) or off (counter-clockwise). Click within 5s to confirm. Only devices chosen in the Blueprint's `[Bulk Control] Included Entities` are switched; without any, it shows `No Bulk Devices`.
*   **Long Press (0.8s - 3.5s, then release)**: Close a message or prompt, or go back to the previous menu.
*   **Hold (4s)**: Open or close the local Settings menu.

### 4. Smart Power Management
*   **Standby Mode**: Display turns off after 60s of inactivity by default (adjustable, 10-300s) to prevent burn-in. After a power-on or reset the first timeout is 70s.
*   **Deep Sleep**: After another 60s by default (adjustable, 10-300s), a 5s countdown is shown and the remote goes to sleep.
*   **Wake-on-Click**: First click only wakes the device (no accidental actions).

### 5. Action Feedback
*   **Instant Feedback**: "Turning On..." / "Turning Off..." appears on click, or "Locking...", "Unlocking...", "Opening..." and "Closing..." for locks and covers.
*   **Timeout Logic**: If the device state doesn't change in 5s (15s for locks, 30s for covers), displays "Failed!" for 2s.
*   **Auto-Dismiss**: The overlay closes when Home Assistant reports the new state. For locks and covers, starting to move is enough. Scenes, scripts and buttons close after 1s.

### 6. Local Settings Menu
*   **Access**: Hold the knob for 4s.
*   **Controls**: Rotate to Navigate, Click to Edit/Save, Long Press or `Exit` to leave.
*   **Features**:
    *   **Brightness**: Adjust OLED contrast (10-100%).
    *   **Standby**: Adjust timeout (10-300s).
    *   **Sleep**: Adjust sleep timeout (10-300s).
    *   **Animations**: Toggle smooth UI progress bar animations (ON/OFF).
    *   **Guest**: Turn Guest Mode on, or off with the PIN.
    *   **Left Hand**: Rotate the display 180°.
    *   **Change PIN**: Enter the old PIN, then the new one twice.
    *   **WiFi**: Shows the current network. Click to reconnect.
    *   **IP**: Shows the IP address.
    *   **Demo Mode**: Standalone offline demonstration mode (`Demo: [ON]` / `Demo: [OFF]`).
*   **Storage**: Settings persist in flash memory (retained after reboot).

### 7. Guest Mode & PIN
*   **What guests see**: Only the devices chosen in the Blueprint's `[Guest Mode] Allowed Entities`, and the rooms that contain them.
*   **Turning it on** needs no PIN. **Turning it off** does.
*   **PIN**: Two digits, `00` to `99`. Rotate to choose, click to enter. The default is `00`, so change it before relying on Guest Mode.
*   **Wrong PINs**: After 5 wrong tries the remote shows `TOO MANY TRIES` and blocks PIN entry for 60s. After that, each further wrong PIN blocks it again until the right one is entered. Letting the remote sleep doesn't shorten the wait.
*   **Leaving the PIN screen**: A long press, or letting the screen turn off, cancels and starts over next time.

### 8. Wireless Updates
*   The screen shows `UPDATING...` with a progress bar, and the knob is ignored until it finishes.
*   If the update fails or the connection drops, it shows `Update failed` for 3s and the remote works again.
*   See [Updating](installation.md#updating) for the steps.

### 9. Emergency Hotspot (Changing WiFi)
If the remote cannot connect to any configured WiFi network (e.g., you changed your router password or moved to a new house):
1.  **Wait**: After powering on, wait about 90 seconds. A new remote with no Wi-Fi saved shows `WIFI SETUP` right away instead, and stays awake for 10 minutes. The remote still goes to sleep when idle, so press the knob now and then to keep it awake while you set it up.
2.  **Connect**: Scan the QR code on the remote's screen with your phone's camera, then skip step 3. Or look for WiFi named **"Harem Fallback Hotspot"** on your phone/laptop. (Passwords longer than 13 characters are shown as text only.)
3.  **Password**: Enter the password shown on the remote's screen. It is your `harem_ap_password`, or a random one if you used the install page.
4.  **Configure**: A portal should pop up automatically (or go to `192.168.4.1`).
5.  **Select**: Click your new WiFi network and enter the password. The device saves it and connects.

> [!NOTE]
> **Input Guarding**: While the "WIFI FAILED!" hotspot screen or OTA update screen is displayed, rotary encoder rotation and button press/release actions are completely suppressed to prevent background state modifications.

### 10. Final Verification (v0.7.0)
- **Startup**: Verified sequence (Splash -> Waiting -> v0.7.0).
- **Navigation**: "Back" button reliably returns to previous room.
- **Refresh Sync**: Explicit `refresh` event ensures the menu reappears instantly after exiting Dimming/Volume overlays.
- **Display**: Selection highlight moved to `x=8` to ensure pixel-perfect corners and zero interference with the scrollbar.
- **Versioning**: Centralized version management via `substitutions` block.

### 11. Final Verification (v0.7.1)
- **Linear Scrolling**: Verified that short menus correctly clamp at boundaries, avoiding duplicate wrapped items.
- **Dimming Status Evaluation**: Verified that dimming capabilities are correctly detected when the entity does not have a `friendly_name` attribute set.

### 12. Final Verification (v0.7.2)
- **Overlay Dismissal & Timeout**: Verified 5-second inactivity timeout and long-press BACK button overlay dismissal across bulk room power and individual device dimming modes.
- **Line 5 Sync**: Verified synchronized 5-line rendering upon returning from overlays.
- **Hotspot Overlay Input Protection (Issue #42)**: Verified that user inputs are ignored while hotspot or OTA overlays are active, and transient settings states reset cleanly upon entering hotspot mode.
- **Bulk Room Power Control**: Verified Press & Twist on room items on the ROOT menu forwards events to Home Assistant, and confirmed button clicks send `action: click` to execute bulk room turn on (`Turn ON Room?`) / turn off (`Turn OFF Room?`).

## Next Steps
- [ ] Mount hardware in final enclosure.
- [ ] 3D Print case (files are available in the Case/ directory).
- [ ] Enjoy!

## Setup Guide

1. **Firmware**: [Environment Installation & Setup Guide](installation.md)
2. **Home Assistant helpers and Blueprint**: [Generic Menu Setup Guide](generic_menu_setup.md)

## Troubleshooting

### "Line 5 is missing"
*   **Cause**: You forgot to create `input_text.harem_line_5` in Home Assistant.
*   **Fix**: Create the text helper with that exact Entity ID.

### "Display is blank"
*   **Cause**: Automation hasn't run yet or inputs are empty.
*   **Fix**: Rotate the knob once to force an update.

### "Long press triggers click"
*   **Cause**: You released the button before 0.8s, which counts as a click.
*   **Fix**: Hold the button for 1-3 seconds, then release. The action happens on release.

### "A device doesn't appear"
*   **Cause**: It isn't in a Home Assistant area, is hidden, or shares its name with another device in the room. In Guest Mode, only allowed devices are shown.
*   **Fix**: See [What Appears on the Remote](generic_menu_setup.md#3-what-appears-on-the-remote).

### "New features don't work after an update"
*   **Cause**: Only the firmware or only the Blueprint was updated.
*   **Fix**: Update both. See [Updating](installation.md#updating).
