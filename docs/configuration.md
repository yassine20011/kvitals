# Configuration

Right-click the widget, then select **Configure KVitals...** to open the settings dialog. Settings are organized into six tabs:

1. **General**: Display mode, panel layout, desktop background, fonts, update interval, dividers, and unit preferences.
2. **Panel Items**: Live panel preview, interactive chip reordering, and click-to-pin metric palette.
3. **Sensors & Hardware**: Enable/disable telemetry categories, visibility modes, and device overrides.
4. **Icons**: Native icon picker with bundled symbolic SVG fallbacks.
5. **Colors**: Custom font and label colors, warning/critical thresholds, and sensor alert limits.
6. **Profiles**: Multiple named profiles, profile cloning/deletion, and global shortcut assignment.

## General Tab

| Setting | Description | Default |
|---|---|---|
| **Display mode** | Controls how metrics appear in the panel (Text, Icons, Icons + Text, or None) | Text |
| **Layout** | Direction of compact panel items (Horizontal or Vertical) | Horizontal |
| **Background** | Appearance of widget background when placed on desktop (Default, Translucent, Shadow Only, Fully Transparent) | Default |
| **Panel padding** | Spacing around widget in pixels when placed in a panel | 0 px |
| **Icon size** | Icon dimensions in pixels (visible when icons are enabled) | 12 px |
| **Font** | Searchable text input with popup list of installed system fonts | monospace |
| **Font size** | Text size in pixels. Setting `0` uses the system default | 0 |
| **Bold font** | Render compact panel values and text in bold font weight | Off |
| **Panel grouping** | Combines metrics belonging to the same hardware group into a single compact tile | Enabled |
| **Separators** | Displays `\|` divider lines between metric groups in horizontal layout | Enabled |
| **Label opacity** | Transparency of metric labels in the compact view (0.0 to 1.0) | 0.65 |
| **Separator opacity** | Transparency of `\|` dividers in the compact view (0.0 to 1.0) | 0.40 |
| **Update interval** | Refresh frequency in seconds (1.0 s to 10.0 s) | 2.0 s |

### Unit Preferences

| Preference | Options | Default |
|---|---|---|
| **RAM unit** | Gibibytes (GiB) or Gigabytes (GB) | GiB |
| **Temperature unit** | Celsius (°C) or Fahrenheit (°F) | Celsius (°C) |
| **Network/Disk I/O unit** | Bytes (KB/s, MB/s) or Bits (Kb/s, Mb/s) | Bytes |
| **Fan Speed unit** | RPM or Percentage (%) | RPM |

### Display Modes

| Mode | Description |
|---|---|
| **Text** | Labels and values: `CPU: 26% \| RAM: 8.8/39.0G` |
| **Icons** | Icons and values: `🖥 26% \| 🧠 8.8/39.0G` |
| **Icons + Text** | Icons, labels, and values: `🖥 CPU: 26% \| 🧠 RAM: 8.8/39.0G` |
| **None** | Minimal mode hiding text and icons |

### Layout Types

| Layout | Description |
|---|---|
| **Horizontal** | Places metrics in a single row separated by `\|` dividers |
| **Vertical** | Stacks the value text directly above the icon |

### Background Styles (Desktop Placement)

When placed directly on the desktop canvas, KVitals allows configuring the background appearance:

| Style | Description |
|---|---|
| **Default** | Mostly opaque background using the active system theme, with rounded corners and a subtle border. |
| **Translucent** | Semi-transparent dark tinted background with rounded corners and subtle border. |
| **Shadow Only** | Frameless background with a soft drop shadow behind metrics. |
| **Fully Transparent** | Completely transparent frameless layout, allowing wallpapers to show through unobstructed. |

!!! note
    When placed inside a panel, the widget blends seamlessly into the panel bar regardless of this setting.

## Panel Items Tab

The **Panel Items** tab provides an interactive visual builder for configuring what appears in your compact panel.

### Live Panel Preview

At the top of the tab, a live preview bar renders your pinned items exactly as they will look on your panel, reflecting your selected font, font size, bold weight, separators, colors, and display mode in real time.

### Pinned Metrics

The **Pinned Metrics** section displays currently active panel items as removable chips:

- **Reorder**: Drag and drop chips or use the left/right arrow buttons to change the order of metrics on the panel.
- **Unpin**: Click the **×** button on any chip to remove that item from the panel.

### Available Items Palette

Below the pinned list, an **Available Metrics** palette organizes all discoverable telemetry into categorized groups:

- **CPU**: Usage, Frequency, Load Averages (1m, 5m, 15m), and per-core usage.
- **Memory**: RAM Used/Total, RAM Percentage, and Swap metrics.
- **System**: Overall Temperature and System Uptime.
- **Temperature**: System temperature plus one item per detected AIO coolant sensor (`Coolant`, or `Coolant 1`, `Coolant 2` when several are present). Custom coolant labels are respected.
- **GPU**: Core Usage, VRAM, Temperature, Frequency, and Power across discovered GPUs.
- **Storage**: Read rates, write rates, total usage percentage, free/used space, and drive temperatures. Multiple NVMe drives are automatically distinguished (e.g. `NVMe 1`, `NVMe 2`), and custom disk labels are respected.
- **Fans**: Individual fan RPM and percentage items.
- **Battery**: Charge percentage, health percentage, and power draw (watts).
- **Network**: Download rate, upload rate, total downloaded data, total uploaded data, Wi-Fi signal percentage, and local IP.

Clicking any button in the palette immediately appends it to your pinned metrics list.

## Sensors & Hardware Tab

### Visibility Settings

Each metric features a four-way visibility selector:

| Option | Effect |
|---|---|
| **All** | Shows the metric in both the compact panel and the expanded popup view. |
| **Compact** | Displays the metric in the compact panel only. |
| **Popup** | Displays the metric in the expanded popup view only, keeping the panel clean. |
| **None** | Disables sensor monitoring for that metric to save system resources. |

### Supported Metrics

| Metric | Panel Label | Popup Features |
|---|---|---|
| **CPU Metrics** | `CPU:` (customizable) | Overall usage, frequency, load averages (1m/5m/15m), and per-core usage list |
| **Per-Core CPU** | `Core N:` | Individual CPU core usage, pinnable per core |
| **RAM & Swap** | `RAM:` / `SWAP:` | Used/total memory, swap percentages, and DDR5 temps |
| **CPU Temperature** | `CPU:` | Dedicated CPU temperature reading |
| **System Temperature** | `System:` | Motherboard/chipset temperature |
| **Coolant Temperature** | `Coolant:` / `<label>:` | AIO/pump liquid temperature per detected cooler, with per-sensor labels |
| **GPU Metrics** | `GPU:` / `<name>:` | Usage %, VRAM, temperature, core frequency, and power draw |
| **Fan Speed** | `FAN:` / `Fan N:` | Fan RPM, percentage, and per-fan labels |
| **Battery Status** | `BAT:` | Battery level %, health %, and power draw (watts) |
| **Network Speed** | `NET:` (customizable) | Download/upload rates, total session download/upload data, Wi-Fi signal %, and IP address |
| **Disk I/O & Space** | `DSK:` (customizable) | Per-drive read/write speeds, overall used space, and drive temperatures |
| **System Uptime** | `UPTIME:` | System uptime |

### Temperature Sensors

The **Temperature** section provides two ways to configure temperature monitoring:

1. **Primary Sensor Selection**:
   The **Sensor** dropdown controls which sensor provides the primary `System` temperature reading:
   - **Automatic (`auto`)**: Automatically selects the best available sensor using a priority hierarchy: Intel PCH > Motherboard Super I/O > ACPI thermal zones > CPU average fallback.
   - **Specific Sensor**: Binds directly to a selected sensor (e.g. `lmsensors/acpitz-acpi-0/temp1`, `lmsensors/pch_cannonlake-virtual-0/temp1`).

2. **Discovered Temperature Sensors (Multi-Sensor Monitoring)**:
   All discovered motherboard, chipset, and ACPI sensors are listed with independent controls:
   - **Enabled**: Toggle monitoring for any specific sensor.
   - **Custom Label**: Customize the display name (e.g. `ACPI`, `PCH`, `VRM`).
   - Enabled sensors appear in the popup under the **Temperature** section and can be positioned individually in **Panel Items**.

### Network Interface

When set to `auto`, the widget aggregates traffic across all active network connections using KDE's `network/all` sensor while detecting the active Wi-Fi interface for signal strength. This handles VPN routing and switching networks automatically.

You can manually select a specific interface (e.g., `wlo1`, `enp3s0`) from the drop-down list if you only want to monitor a single network interface.

!!! note
    The manual interface list is populated dynamically from `HardwareDiscovery.qml` via KSystemStats.

### Battery Device

When **Battery Status** is enabled, the **Battery device** drop-down selector lets you control which physical power source to monitor:

| Selection | Description |
|---|---|
| **auto** | Automatically connects to the first active battery discovered via `power/<device_id>/chargePercentage`. Works seamlessly across standard batteries, serial-numbered identifiers, and vendor names. |
| **<device_id>** | Explicitly binds to a specific battery device (e.g. `BAT0`, `BAT1`, `CMB0`, or device serial numbers). Useful for multi-battery laptops or external UPS hardware. |

### GPU Selection

When **GPU Metrics** is enabled, a **GPU Selection** section lists every GPU detected on your system. GPUs are discovered dynamically via the KDE sensor tree without requiring polling during discovery.

| Control | Description |
|---|---|
| **Checkbox** | Enable or disable monitoring for each individual GPU |
| **Label field** | Override the display name for a GPU. Leave empty to use the name reported by ksystemstats |

**Label resolution order**: custom label → ksystemstats-provided name (e.g. `GPU 1`) → `GPU N` fallback.

!!! tip "Hybrid GPU Laptops (Intel/AMD + NVIDIA)"
    On hybrid laptops using tools like `supergfxctl` or `asusctl`, KVitals only polls GPUs whose checkboxes are selected. Unchecking the discrete GPU stops all polling for it, allowing it to enter its suspended power-saving state when idle.

### Storage Drives

The **Disks** section lists all block devices discovered via KSystemStats and Solid, including NVMe drives (`nvme*`), SATA/SCSI disks (`sd*`), virtual drives (`vd*`, `xvd*`), and eMMC storage (`mmcblk*`):

- **Per-drive enable**: Checkbox to include or exclude a particular disk.
- **Custom label override**: Custom text field to label each drive (e.g. "Game SSD", "Backup HDD"). Custom labels are seamlessly reflected across the panel chips and popup details.
- **Drive Temperature**: For supported drives with thermal sensors exposed via `drivetemp` or NVMe hwmon, disk temperature is automatically mapped to each respective drive.

### Expanded Popup Panel

Clicking the panel widget opens an expanded view with detailed readings and interactive controls:

- **Interactive Pinning**: Click on any metric row to instantly pin or unpin it from your compact panel.
- **Pin Window Button**: Clicking the pin icon in the title bar toggles `Plasmoid.hideOnWindowDeactivate`, keeping the panel open while interacting with other windows.
- **Multi-Disk and Multi-Fan Views**: Displays separate rows and individual readings for every discovered drive and fan.
- **Footer Actions**: Quick shortcuts to refresh hardware sensors and launch KDE System Monitor.

## Icons Tab

Icons can be assigned individually using KDE's native icon picker:

| Metric | Default Symbolic Icon | Fallback Source |
|---|---|---|
| CPU | `am-cpu-symbolic` | Bundled SVG |
| RAM | `nvidia-ram-symbolic` | Bundled SVG |
| Temperature | `temperature-normal` | Freedesktop Theme |
| GPU | `gpu-symbolic` | Bundled SVG |
| Disk | `am-disk-utility-symbolic` | Bundled SVG |
| Fan | `am-fan-symbolic` | Bundled SVG |
| Battery | `battery-good` | Freedesktop Theme |
| Power | `battery-charging-60` | Freedesktop Theme |
| Network | `network-wireless` | Freedesktop Theme |
| Uptime | `clock` | Freedesktop Theme |

Click **Reset to defaults** to restore the default icon assignments. If an icon is missing from the installed system theme, KVitals automatically falls back to its bundled SVG icon set.

## Colors Tab

| Setting | Description | Default |
|---|---|---|
| **Use custom font color** | Overrides text, label, and icon colors | Off |
| **Font Color** | Base text color hex code | Plasma theme text |
| **Label Color** | Color for labels like `CPU:`. Unset falls back to Font Color | Font Color |
| **Icon Color** | Color for panel and popup icons. Unset falls back to Label Color | Label Color |
| **Enable threshold coloring** | Colors values based on warning and critical limits | Off |
| **Warning color** | Color when a warning threshold is met | `#e5a50a` |
| **Critical color** | Color when a critical threshold is met | `#da4453` |

Threshold sliders are available for CPU usage, CPU temperature, System temperature, Coolant temperature, RAM usage, RAM temperature, GPU usage, GPU temperature, GPU VRAM usage, and battery level.

## Profiles Tab

The **Profiles** tab allows creating, duplicating, renaming, and organizing independent widget configurations.

| Feature | Description |
|---|---|
| **Profile list** | Displays all configured profiles. The active profile is marked with a checkmark badge. |
| **Add Profile** | Creates a new named profile with default settings. |
| **Duplicate** | Copies the selected profile's full configuration to a new profile. |
| **Rename** | Updates the display name of the selected profile. |
| **Delete** | Removes a profile. The currently active profile and the last remaining profile cannot be deleted. |
| **Global shortcut** | Configures the keyboard shortcut used to summon the profile switcher popup (defaults to `Meta+Shift+V`). |

Profile management actions (adding, duplicating, renaming, and deleting profiles) apply immediately upon confirmation. Closing the configuration window with Cancel does not undo profile list changes.

To switch the active profile, use the widget popup or the global keyboard shortcut (`Meta+Shift+V`). Profile activation is intentionally disabled inside the settings dialog to keep active configuration pages safe.

### Quick Switcher Popup

When the global shortcut is pressed:

- A floating profile switcher dialog appears anchored to the KVitals panel icon.
- Navigate the list with the **Up** and **Down** arrow keys.
- Press **Enter** to activate the selected profile and close the popup.
- Press **Escape** or click outside to dismiss without changing the active profile.
- You can also click any profile directly with the mouse.
- If left unattended, the popup automatically dismisses after 3 seconds of inactivity.
