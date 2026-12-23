# Environment Installation & Setup Guide

Most people don't need this guide: the [install page](https://orkanm.github.io/HARem/) puts HARem on the remote from your browser.

Follow it to compile your own build, for example to change the firmware or to store more than one Wi-Fi network. If you use ESPHome Device Builder in Home Assistant, you can [take control](#esphome-device-builder) of an installed remote instead.

| File | Use |
| :--- | :--- |
| `remote_controller.yaml` | Your own build. Takes Wi-Fi and passwords from `secrets.yaml`. |
| `harem_public.yaml` | The build on the install page. Contains no secrets. |
| `harem_custom.yaml` | The base for **Take control** in ESPHome Device Builder. Contains no secrets. |
| `harem_hotspot.yaml` | The random hotspot password, for the two builds without secrets. |
| `harem_base.yaml` | The remote itself, shared by all. Make your changes here. |

## Prerequisites

Before you begin, ensure you have the following installed on your system:

- **Python 3.12 or newer**: Required by the ESPHome version pinned in `requirements.txt`.
- **python3-venv**: Required for creating isolated Python environments.
  - **On Ubuntu/Debian**:
    ```bash
    sudo apt update && sudo apt install -y python3-venv
    ```

## Step-by-Step Setup

### 1. Create a Virtual Environment

It is highly recommended to use a virtual environment to avoid dependency conflicts.

```bash
# Navigate to the project root
cd HARem

# Create the virtual environment
python3 -m venv esphome_venv
```

### 2. Activate and Install Requirements

Activate the environment and install the necessary Python packages (including ESPHome).

```bash
# Activate the environment
source esphome_venv/bin/activate

# Install requirements
pip install -r requirements.txt
```

### 3. Configure Secrets

The project uses a `secrets.yaml` file for sensitive information like Wi-Fi credentials and API keys. This file is excluded from Git.

1.  **Copy the template**:
    ```bash
    cp secrets_example.yaml secrets.yaml
    ```
2.  **Generate an API Key**:
    ESPHome requires a base64-encoded 32-byte key for API encryption. You can generate one using:
    ```bash
    openssl rand -base64 32
    ```
3.  **Edit `secrets.yaml`**:
    Open `secrets.yaml` in your editor and fill in the following:
    - `wifi_ssid`: Your Wi-Fi name.
    - `wifi_password`: Your Wi-Fi password.
    - `harem_api_key`: The base64 key generated in the previous step.
    - `harem_ota_password`: A password for Over-The-Air updates.
    - `harem_ap_password`: The password for the remote's own fallback hotspot (at least 8 characters). The remote shows it on screen when it can't connect to Wi-Fi.
    - `2_wifi_ssid` / `2_wifi_password` and `3_wifi_ssid` / `3_wifi_password`: Up to two more Wi-Fi networks. The configuration expects these entries, so keep the placeholder values if you only have one network.

### 4. Validate Configuration

To ensure everything is set up correctly without needing hardware connected, run the validation command:

```bash
esphome config remote_controller.yaml
```

If you see `INFO Configuration is valid!`, you are ready to proceed.

## Building and Flashing

Once your hardware (ESP32-C3) is connected via USB:

```bash
# Compile and flash to the device
esphome run remote_controller.yaml
```

Then set up Home Assistant with the [Setup Guide](generic_menu_setup.md).

## ESPHome Device Builder

A remote installed from the install page appears in ESPHome Device Builder as discovered. **Take control** creates a small configuration there that loads HARem from GitHub, so you can add your own changes to it.

1. If the remote runs v0.8.0, install the **Firmware** update in Home Assistant first. Taking control doesn't work well with that version.
2. Check that `wifi_ssid` and `wifi_password` are in Device Builder's secrets.
3. Choose **Take control** and keep **Enable encryption** ticked. The build needs its key.
4. Install the first build over USB. The version from the install page doesn't accept wireless uploads. Later builds can be installed wirelessly while the remote is awake.

The remote then has the key from Device Builder, and Home Assistant normally picks it up by itself. If it asks for a key, copy the one under `api:` in the new configuration.

From then on, updates come from Device Builder and the **Firmware** update in Home Assistant is gone. To go back, install from the [install page](https://orkanm.github.io/HARem/) again.

## Updating

The firmware and the Home Assistant Blueprint work together, so update both.

**Firmware from the install page**

1. Wake the remote by pressing the knob, and wait about 15 seconds while it checks for an update.
2. In Home Assistant, open the HARem device and install the **Firmware** update.

You can also connect it by USB and use the [install page](https://orkanm.github.io/HARem/) again. Your Wi-Fi is kept either way.

**Your own build**

1. Update the requirements: `pip install -r requirements.txt`.
2. Wake the remote by pressing the knob. It can only be updated while it is awake.
3. Run `esphome run remote_controller.yaml` and choose the wireless (Over The Air) option, or connect it by USB.

The screen shows `UPDATING...` with a progress bar, and the remote stays awake until it finishes. If the update fails partway, it shows `Update failed` and you can try again.

**Blueprint**

If you imported it with the link in the [Setup Guide](generic_menu_setup.md), open **Settings > Automations & Scenes > Blueprints**, open the menu next to HARem and choose **Re-import blueprint**.

If you copied the file by hand:

1. In Home Assistant's `/config/blueprints/automation/` folder, save a copy of your current HARem blueprint somewhere outside the `blueprints` folder.
2. Replace the file's contents with the new [harem_remote.yaml](../blueprints/harem_remote.yaml), keeping the same file name.
3. Go to **Developer Tools > YAML** and reload **Automations**. Your automation keeps its settings.

## Troubleshooting

- **Missing `python3-venv`**: If you get an error about `ensurepip`, run `sudo apt install python3-venv`.
- **Invalid API Key**: Ensure the `harem_api_key` in `secrets.yaml` is a valid base64 string.
- **Remote not found for a wireless update**: It is probably asleep. Press the knob, then try again.
- **Home Assistant asks for an encryption key after you erased the remote**: Restart Home Assistant, wake the remote and add it again. The old discovery can still expect the previous key.
- **`does not exist in repository` in Device Builder**: It is using an older copy of this repository. It checks for a new one once a day.
- **Port Permission**: If you cannot flash, you may need to add your user to the `dialout` group:
  ```bash
  sudo usermod -a -G dialout $USER
  ```
  (Requires logout/login to take effect).
