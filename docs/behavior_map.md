# HARem Extensive Behavior & Interaction Map

This document exhaustively details the state machines, interaction logic, system flows, and failure handling for the HARem controller, based directly on the ESPHome firmware and the Home Assistant Blueprint.

---

## 1. System States, Sleep & Power Flow

```mermaid
stateDiagram-v2
    direction TB
    [*] --> DeepSleep
    
    DeepSleep --> Boot : Button Press (GPIO4 Pulled LOW)
    
    state Boot {
        [*] --> WiFiConnect
        WiFiConnect --> APIConnect : Connects to Home Assistant
        APIConnect --> StaleStateClear : Send 'wake' to HA (First wake only)
        StaleStateClear --> NormalOperation
    }
    
    Boot --> NormalOperation
    
    state NormalOperation {
        [*] --> IdleTimerRunning
        IdleTimerRunning --> ScreenOff : Wait (Standby Duration, default 60s)
        ScreenOff --> SleepCountdown : Wait (Sleep Timer, default 60s)
        ScreenOff --> IdleTimerRunning : Any Input
        SleepCountdown --> DeepSleepPrep : Wait 5s
        SleepCountdown --> IdleTimerRunning : Any Input
    }
    
    DeepSleepPrep --> DeepSleep : Disconnect & Power Down OLED
```

### Deep Sleep & OLED Power Management
1. **Sleep Entry**: 
   - UI displays "SLEEPING" and a 5-second countdown timer.
   - Screen goes black in software.
   - `GPIO1` is pulled `LOW` and permanently locked using `gpio_hold_en()`. This guarantees the `Q1` NPN transistor cuts power to the OLED `VCC` rail entirely.
   - ESP32-C3 enters deep sleep for up to 1 day, then boots by itself and goes back to sleep if it isn't used.
2. **Wake Up**:
   - Pushing the rotary encoder wakes the ESP32 via GPIO4. When only the screen is off (standby), the first press just turns it on.
   - Boot runs: `GPIO1` lock is released (`gpio_hold_dis()`), power is restored to the OLED, and a 100ms delay ensures OLED boot stability.
   - All internal UI states (`settings_mode`, `control_mode`, `guest_pin_mode`, etc.) are reset to `false` to prevent the UI from getting stuck if it went to sleep mid-interaction.

### The "Stale State Clear"
Because the remote connects to Home Assistant asynchronously after waking up, the controller checks `esp_sleep_get_wakeup_cause()`. If it woke from deep sleep, it sets `boot_clear_done = true` and sends a `wake` event to Home Assistant to wipe out any leftover `line_5` or overlay dimming states from the previous session and recompute the selected item's status before rendering the UI. Waking from standby (screen off) sends the same event. The separate `refresh` event, sent after dimming, keeps the status already shown.

---

## 2. Encoder Input & Normal Interaction Flow

```mermaid
flowchart TD
    Press[Button Pressed] --> HoldCheck{Hold Duration?}
    HoldCheck -->|"< 10ms"| Debounce(Ignore: Debounce)
    HoldCheck -->|"10ms - 800ms"| ShortClick(Short Click)
    HoldCheck -->|"800ms - 3.5s"| LongClick(Long Click)
    HoldCheck -->|"3.5s - 4s"| NoAction(Ignored)
    HoldCheck -->|"4s (while held)"| SettingsHold(Open/Close Settings)
    
    ShortClick --> ModeCheck{Current Mode?}
    ModeCheck -->|Control Mode| ExitControl[Exit Control Mode]
    ModeCheck -->|Settings Mode| SettingsAction[Execute Settings Action]
    ModeCheck -->|Normal Mode| ClickHA[Send 'click' to HA]
    
    LongClick --> LModeCheck{Current Mode?}
    LModeCheck -->|Settings Mode| CancelSettings[Exit Settings/Cancel PIN]
    LModeCheck -->|Normal Mode| BackHA[Send 'back' to HA]
```

### The "Sloppy Click" Filter
When pushing the encoder in **Control Mode**, it's common for a user's finger to accidentally rotate the knob a tiny bit during the press/release. 
- If `processed_rotate_hold` is flagged (meaning a rotation occurred while the button was down), the release event is consumed and *ignored* instead of triggering an exit click. This ensures smooth dimming without accidentally exiting.

### Normal Navigation
- **Rotate Clockwise (Free)**: Sends `esphome.remote_action` -> `next`
- **Rotate Counter-Clockwise (Free)**: Sends `esphome.remote_action` -> `prev`

### Events Sent to Home Assistant
All of them are `esphome.remote_action` with one of these `action` values:

| Action | Sent when |
| :--- | :--- |
| `next` / `prev` | The knob is turned |
| `click` | Short click |
| `back` | Long press |
| `rotate_cw_hold` / `rotate_ccw_hold` | Press & twist, and turning while in Control Mode |
| `toggle_guest` | Guest Mode is switched in the settings menu |
| `refresh` | Control Mode ends with a click |
| `wake` | The remote wakes from standby or deep sleep |

### What a Click Does in a Room
| Selected item | Service | Success within |
| :--- | :--- | :--- |
| Lock, locked or locking | `lock.unlock`, after the unlock prompt | 15s |
| Lock, any other state | `lock.lock` | 15s |
| Cover, open or opening | `cover.close_cover` | 30s |
| Cover, any other state | `cover.open_cover` | 30s |
| Scene, script, button | `homeassistant.turn_on` | Not checked |
| Anything else | `homeassistant.turn_off` if on or playing, otherwise `homeassistant.turn_on` | 5s |

For locks and covers, starting to move (e.g. `opening`) counts as success. Otherwise `Failed!` is shown for 2 seconds.

---

## 3. Control Mode & Bulk Power Control Flow

Control Mode allows continuous parameter adjustment (like brightness or volume) or triggering Bulk Room Power Control without sending repetitive clicks.

```mermaid
stateDiagram-v2
    [*] --> Normal
    Normal --> PressAndTwist : Press + Rotate
    
    state PressAndTwist {
        direction LR
        [*] --> CheckLocation
        CheckLocation --> RoomList : ROOT Menu (Room List) ?
        RoomList --> SendBulkEvent : YES (Sends 'rotate_cw_hold' / 'rotate_ccw_hold')
        CheckLocation --> EntityList : In Room (Entity List) ?
        EntityList --> IsDimmable : HA checks for light or media_player
        IsDimmable --> SendDimEvent : YES (Control Mode & Dim Overlay)
        IsDimmable --> Reject : NO (HA shows 'Not Supported !' for 1.5s, then Control Mode ends)
    }
    
    SendBulkEvent --> PromptActive : HA sets Overlay ('Turn ON Room?')
    PromptActive --> ExecuteBulk : Short Click on Prompt (Sends 'click' -> HA turns ON/OFF room)
    SendDimEvent --> SendDimEvent : Rotate (Adjusts Brightness/Vol)
    SendDimEvent --> Normal : Short Click (Exits Control Mode)
```

**Interaction Rules**:
1. **Bulk Room Power**: Executing Press & Twist on the `ROOT` menu sends `rotate_cw_hold` or `rotate_ccw_hold` to Home Assistant, prompting `Turn ON Room?` or `Turn OFF Room?` for 5 seconds. If none of the room's devices are in the Blueprint's `bulk_included_entities`, it shows `No Bulk Devices` instead.
2. **Prompt Click Confirmation**: Short-clicking while a confirmation prompt (ending with `?`) is displayed fires `action: click`, triggering Home Assistant to turn the included entities on or off. Locks and covers have no on/off service, so they are not affected.
3. **Unlock Confirmation**: Clicking a locked lock shows `Unlock <name>?`. A second click unlocks it, but only 0.7s to 5s after the prompt appeared, so a double click or switch bounce can't. Turning the knob, a long press or waiting 5s cancels. The prompt is ignored if it is old, or if the menu position or the lock has changed since. Locking takes one click.
4. **Hotspot & OTA Guarding**: While the `WIFI FAILED!` hotspot overlay or `UPDATING...` OTA screen is active, all encoder rotations and button events are blocked locally to prevent background state drift. On the hotspot screen they still restart the idle timer, so the remote can go to sleep; during OTA the idle timer stays stopped.

---

## 4. Settings Menu State Machine

The settings menu is 100% locally rendered, decoupling critical device config from the Home Assistant server.

```mermaid
flowchart LR
    Enter[Hold 4s] --> Nav[Scroll Settings 0-10]
    Nav -->|Rotate| Nav
    Nav -->|Short Click| Eval[Evaluate Selection]
    
    Eval -->|Index < 4 or Index == 9| Edit[Toggle Edit Mode]
    Edit -->|Rotate| AdjustVar[Change Variable / Demo Mode]
    AdjustVar -->|Short Click| EditExit[Save & Exit Edit Mode]
    EditExit --> Nav
    
    Eval -->|Index 4, 5, 6, 7| Action[Toggle Guest / LeftHand / ChangePIN / WiFi Rescan]
    Eval -->|Index 8| Info[IP address: no action]
    Eval -->|Index 10| Exit[Exit Settings]
```

### Editable Variables
1. **Brightness**: `10%` to `100%` (step 10) - Updates display contrast instantly.
2. **Standby Timer**: `10s` to `300s` (step 10) - `standby_duration_v2`
3. **Sleep Timer**: `10s` to `300s` (step 10) - `sleep_timeout_v2`
4. **Animations**: Toggle `enable_animations_v2` (1 or 0).
5. **Left Hand Mode**: Inverts display rendering 180° for left-handed use.

---

## 5. Security: PIN Validation & Change Flow

To prevent unauthorized users from leaving "Guest Mode", PIN validation is strictly enforced locally. Turning Guest Mode on needs no PIN; turning it off does. The default PIN is `00`.

- **Leaving the PIN screen** (long press, 4s hold, hotspot screen, or standby) always resets the flow to the start.
- **Lockout**: 5 wrong PINs, counted across guest unlock and verify-old, block PIN entry for 60s of awake time and show `TOO MANY TRIES`. The count is stored in flash, and a lockout interrupted by deep sleep starts over on wake. Afterwards each further wrong PIN locks again until the correct one is entered.

```mermaid
flowchart TD
    Start[User selects Change PIN] --> Stage1[Verify Old PIN]
    
    Stage1 --> Input[Rotate 00-99, Click]
    Input --> Check1{Matches Old PIN?}
    
    Check1 -->|No| Error[Show 'WRONG!']
    Error --> Tries{5 or more wrong?}
    Tries -->|No| Input
    Tries -->|Yes| Locked[Show 'TOO MANY TRIES' for 60s]
    Locked --> Input
    
    Check1 -->|Yes| Stage2[Set New PIN]
    Stage2 --> Input2[Rotate 00-99, Click]
    Input2 --> Stage3[Confirm New PIN]
    
    Stage3 --> Input3[Rotate 00-99, Click]
    Input3 --> Check2{Matches Temp PIN?}
    
    Check2 -->|No| Error2[Show 'NO MATCH']
    Error2 --> Input3
    
    Check2 -->|Yes| Success[Show 'PIN SAVED']
    Success --> SaveToMemory[Write Flash]
    SaveToMemory --> Exit[Exit PIN Flow]
```

---

## 6. Battery & OTA Behavior

### Battery Voltage Monitoring (ADC)
* Uses a high impedance `1MΩ / 1MΩ` voltage divider connected to `GPIO0`.
* The ADC reads raw voltage, multiplies by `2.0`, and converts to a strict `0-100%` scale assuming a LiPo range of `3.0V` to `4.1V`.
* **Low Battery UI Intercept**:
  * If the level is `< 20%`, a full-screen "LOW BATTERY!" warning covers whatever is on screen for 3 seconds. It appears on boot and after each battery reading (every 60 seconds) while awake.

### OTA Update Handling
* Over-The-Air updates trigger a high-priority override.
* `on_begin`: Idle timer is completely stopped, locking the screen `ON`.
* `on_progress`: Renders a custom full-screen progress bar (`ota_progress`).
* `on_end`: Shows "REBOOTING..." and reboots cleanly.
* `on_error`: If the update fails or the connection drops, shows "Update failed" for 3 seconds, unblocks the input and restarts the idle timer.

### Network Fallback
* If Wi-Fi drops, the remote logs a message after 3 minutes (`180s`). ESPHome itself restarts the device after 15 minutes without a connection (its default), but the remote is normally asleep by then.
* If it cannot connect to any configured Wi-Fi network for about 90 seconds, it falls back to AP (Captive Portal) Mode. The UI immediately detects this and draws a full-screen alert showing the Hotspot Name, the configured password (`harem_ap_password`), and IP for emergency provisioning. A long password wraps over several lines, switching pages every 4 seconds if needed.
