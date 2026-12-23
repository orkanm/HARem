# Generic Menu Setup Guide

This guide turns your Remote into a universal browser for your Home Assistant "Areas".
It requires **no maintenance**—if you add a device to a Room in Home Assistant, it appears on the remote automatically.

You need two things in Home Assistant: a set of helpers, and an automation made from the HARem Blueprint.

First allow the remote to control Home Assistant: go to **Settings > Devices & Services > ESPHome**, choose **Configure** for HARem, and turn on **Allow the device to perform Home Assistant actions**. The knob does nothing until this is on.

---

## 1. Create Helpers

The remote reads these exact entity IDs, so don't rename them.

### ✅ Option A: Drop-in Package (Recommended)
Creates all 11 required helpers at once. It does not create the automation; that is step 2.
1. Download [harem_package.yaml](../home_assistant/harem_package.yaml) and place it in your Home Assistant `/config/packages/` folder.
2. In your `configuration.yaml`, ensure you have:
   ```yaml
   homeassistant:
     packages: !include_dir_named packages
   ```
3. Restart Home Assistant.

### 🛠 Option B: Manual Creation
Create these in **Settings > Devices & Services > Helpers**:

| Entity ID | Type | Purpose |
| :--- | :--- | :--- |
| `input_text.harem_menu_path` | Text | Current location: `ROOT` or the ID of an area. Set it to `ROOT` once after creating it. |
| `input_number.harem_menu_index` | Number (min 0, max 1000, step 1) | Position in the list. |
| `input_number.harem_menu_total` | Number (min 0, max 1000, step 1) | Number of items in the list, for the scrollbar. |
| `input_text.harem_line_1` | Text | Display line 1. |
| `input_text.harem_line_2` | Text | Display line 2. |
| `input_text.harem_line_3` | Text | Display line 3 (the selected item). |
| `input_text.harem_line_3_status` | Text | State of the selected item, e.g. `(on)`. |
| `input_text.harem_line_4` | Text | Display line 4. |
| `input_text.harem_line_5` | Text | Display line 5. |
| `input_text.harem_overlay` | Text | Feedback messages and prompts. |
| `input_boolean.harem_guest_mode` | Toggle | Whether Guest Mode is on. |

---

## 2. Apply the Blueprint Automation

All menu logic, dimming control, and screen updates are handled by the Blueprint. Do not try to write this automation manually.

1. **[Import the blueprint](https://my.home-assistant.io/redirect/blueprint_import/?blueprint_url=https%3A%2F%2Fgithub.com%2Forkanm%2FHARem%2Fblob%2Fmain%2Fblueprints%2Fharem_remote.yaml)**. If the link doesn't work for you, copy the content of [harem_remote.yaml](../blueprints/harem_remote.yaml) into a file in your Home Assistant `/config/blueprints/automation/` folder.
2. Go to **Settings > Automations & Scenes > Blueprints** and find "HARem: Universal ESPHome Remote Controller".
3. Click **Create Automation**.
4. Select the helpers you created in step 1. Select the **Menu Total** and **Guest Mode** helpers too, or the scrollbar size and Guest Mode won't work.
5. Fill in the two optional lists if you want these features:
   - **[Guest Mode] Allowed Entities**: every device guests may see. Only rooms containing one of them are shown.
   - **[Bulk Control] Included Entities**: every device that press & twist on a room may switch on or off. Leave a device out and it is never touched. Locks and covers are not switched this way.
6. Click **Save**.

To update an existing setup, see [Updating](installation.md#updating).

---

## 3. What Appears on the Remote

- **Rooms** are your Home Assistant areas.
- **Devices** are the entities of that area in these groups: first lights, media players, covers, fans and locks; then switches; then buttons, input booleans, scenes and scripts.
- Hidden entities are skipped, and only the first entity with a given name is shown. If one device has several entities, only those from its first matching group are shown. For example, a lamp's light hides that lamp's extra switches and buttons.

## 4. How to Use

| Action | In the room list | In a room |
| :--- | :--- | :--- |
| **Rotate** | Scroll through rooms | Scroll through devices |
| **Click** | Enter the room | Operate the selected device (see below) |
| **Press & twist** | Ask `Turn ON Room?` / `Turn OFF Room?`. Click to confirm. | Change brightness or volume. Other devices show `Not Supported !`. |
| **Long press** (0.8s to 3.5s, then release) | Close a message or prompt | Close a message, or go back to the room list |
| **Hold 4s** | Open or close the settings menu | Same |

What a click does in a room:

- **Lights, switches, fans, media players, input booleans**: turn on or off.
- **Scenes, scripts, buttons**: activate.
- **Covers**: open or close.
- **Locks**: an unlocked lock locks right away. A locked lock asks `Unlock?` first; wait a moment, then click again within 5 seconds to unlock it.

See the [walkthrough](walkthrough.md) for settings and troubleshooting.
