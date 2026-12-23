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
*   **Auto-Sync**: Add a light to a room in HA -> It appears on the remote instantly.
*   **Hierarchical**: `Areas List` -> `Entities List` -> `Toggle Entity`.

### 2. High-Density Display
*   **5 Lines of Context**:
    *   **Lines 1, 2, 4, 5**: Contextual items (Small Font 10px).
    *   **Line 3**: Selected Item (Header Font 12px, highlighted with a **full-width outline box**).
*   **Vertical Scrollbar**: Positioned on the **left side** for better accessibility and aesthetics.
*   **Marquee Effect**: Long text on the selected line auto-scrolls with a hardware-accelerated UI mask to prevent spillover.

### 3. Navigation Controls
*   **Rotate**: Scroll Up/Down.
*   **Click**: Enter Room / Toggle Device. (Short Click: under 0.8s) Unlocking a lock asks first: click again within 5s to confirm.
*   **Long Press (0.8s - 3.5s, then release)**: Back to previous menu.
*   **Hold (4s)**: Open or close the local Settings menu.

### 4. Smart Power Management
*   **Standby Mode**: Display turns off after 60s of inactivity by default (adjustable, 10-300s) to prevent burn-in. After a power-on or reset the first timeout is 70s.
*   **Deep Sleep**: After another 60s by default (adjustable, 10-300s), a 5s countdown is shown and the remote goes to sleep.
*   **Wake-on-Click**: First click only wakes the device (no accidental actions).

### 5. Action Feedback
*   **Instant Feedback**: "Turning On..." / "Turning Off..." overlay appears immediately on click.
*   **Timeout Logic**: If the device state doesn't change in 5s (15s for locks, 30s for covers), displays "Failed!" for 2s.
*   **Auto-Dismiss**: Overlay vanishes instantly when the new state is confirmed by Home Assistant.

### 6. Local Settings Menu
*   **Access**: Hold the knob for 4s.
*   **Controls**: Rotate to Navigate, Click to Edit/Save.
*   **Features**:
    *   **Brightness**: Adjust OLED contrast (10-100%).
    *   **Standby**: Adjust timeout (10-300s).
    *   **Sleep**: Adjust sleep timeout (10-300s).
    *   **Animations**: Toggle smooth UI progress bar animations (ON/OFF).
    *   **Demo Mode**: Standalone offline demonstration mode (`Demo: [ON]` / `Demo: [OFF]`).
    *   **Network Info**: View SSID and IP Address.
*   **Storage**: Settings persist in flash memory (retained after reboot).

### 7. Emergency Hotspot (Changing WiFi)
If the remote cannot connect to any configured WiFi network (e.g., you changed your router password or moved to a new house):
1.  **Wait**: After powering on, wait about 90 seconds. The remote still goes to sleep when idle, so press the knob now and then to keep it awake while you set it up.
2.  **Connect**: Look for WiFi named **"Harem Fallback Hotspot"** on your phone/laptop.
3.  **Password**: Enter the password shown on the remote's screen (your `harem_ap_password`).
4.  **Configure**: A portal should pop up automatically (or go to `192.168.4.1`).
5.  **Select**: Click your new WiFi network and enter the password. The device will save it and reboot.

> [!NOTE]
> **Input Guarding**: While the "WIFI FAILED!" hotspot screen or OTA update screen is displayed, rotary encoder rotation and button press/release actions are completely suppressed to prevent background state modifications.

### 8. Final Verification (v0.7.0)
- **Startup**: Verified sequence (Splash -> Waiting -> v0.7.0).
- **Navigation**: "Back" button reliably returns to previous room.
- **Refresh Sync**: Explicit `refresh` event ensures the menu reappears instantly after exiting Dimming/Volume overlays.
- **Display**: Selection highlight moved to `x=8` to ensure pixel-perfect corners and zero interference with the scrollbar.
- **Versioning**: Centralized version management via `substitutions` block.

### 9. Final Verification (v0.7.1)
- **Linear Scrolling**: Verified that short menus correctly clamp at boundaries, avoiding duplicate wrapped items.
- **Dimming Status Evaluation**: Verified that dimming capabilities are correctly detected when the entity does not have a `friendly_name` attribute set.

### 10. Final Verification (v0.7.2)
- **Overlay Dismissal & Timeout**: Verified 5-second inactivity timeout and long-press BACK button overlay dismissal across bulk room power and individual device dimming modes.
- **Line 5 Sync**: Verified synchronized 5-line rendering upon returning from overlays.
- **Hotspot Overlay Input Protection (Issue #42)**: Verified that user inputs are ignored while hotspot or OTA overlays are active, and transient settings states reset cleanly upon entering hotspot mode.
- **Bulk Room Power Control**: Verified Press & Twist on room items on the ROOT menu forwards events to Home Assistant, and confirmed button clicks send `action: click` to execute bulk room turn on (`Turn ON Room?`) / turn off (`Turn OFF Room?`).

## 5. Next Steps
- [ ] Mount hardware in final enclosure.
- [ ] 3D Print case (files are available in the Case/ directory).
- [ ] Enjoy!

## Setup Guide

### 1. Home Assistant Helpers (Pick 1 of 2 Methods)

#### ✅ Option A: Drop-in Package (Professional)
The fastest method. Creates all 11 required helpers.
1. Copy [harem_package.yaml](../home_assistant/harem_package.yaml) to your Home Assistant `/config/packages/` folder.
2. In `configuration.yaml`, ensure you have: `homeassistant: { packages: !include_dir_named packages }`.
3. Restart Home Assistant. **Done.**

#### 🛠 Option B: Manual Configuration
Create these 11 Helpers manually in **Settings > Helpers**:

| Helper Entity ID | Type | Purpose |
| :--- | :--- | :--- |
| `input_text.harem_menu_path` | Text | Tracks current location (`ROOT` or Area Name). |
| `input_number.harem_menu_index` | Number | Tracks scroll position (0-1000). |
| `input_number.harem_menu_total` | Number | Tracks total number of items in the list. |
| `input_text.harem_line_1` | Text | Display Line 1 content. |
| `input_text.harem_line_2` | Text | Display Line 2 content. |
| `input_text.harem_line_3` | Text | Display Line 3 content (Selected). |
| `input_text.harem_line_3_status` | Text | Display Line 3 state (e.g. `(on) *`). |
| `input_text.harem_line_4` | Text | Display Line 4 content. |
| `input_text.harem_line_5` | Text | Display Line 5 content. |
| `input_text.harem_overlay` | Text | Feedback Screen Message (Pop-up). |
| `input_boolean.harem_guest_mode`| Toggle | Controls the security status. |

### 2. Home Assistant Automation (Blueprint)
All logic is handled securely via Blueprint.
1.  Copy the content of [harem_remote.yaml](../blueprints/harem_remote.yaml) into your Home Assistant `/config/blueprints/automation/` folder.
2.  Go to **Settings > Automations & Scenes > Blueprints**.
3.  Click **Create Automation** next to "HARem: Universal ESPHome Remote Controller".
4.  Select your helpers from the dropdowns and click **Save**.

**[View Setup Details](generic_menu_setup.md)**

### 3. ESPHome Firmware
The firmware handles hardware debouncing, display rendering, and event transmission.
**[View Firmware Config](../remote_controller.yaml)**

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
