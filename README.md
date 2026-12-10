# ADVAN 1405 (Ryzen 5 3500U) — OpenCore EFI

[English](#english) | [Bahasa Indonesia](#bahasa-indonesia)

---

<a id="english"></a>
## English

OpenCore `1.0.8` EFI configuration tailored for **ADVAN 1405** (`SU APN21S-140P6-CS`), verified booting **macOS Sequoia 15.8.3 (`24H241`)** with Vega 8 GPU acceleration.

> [!WARNING]
> **Before pushing or daily booting:** Regenerate your own `SystemSerialNumber`, `MLB`, `SystemUUID`, and `ROM` under `PlatformInfo -> Generic` using `GenSMBIOS` or `macserial` (`MacBookPro16,3`).
> Keep a known-working USB EFI backup before making changes.

### Hardware Specifications

| Component | Model / ID | Status / Notes |
| :--- | :--- | :--- |
| **Laptop / Board** | ADVAN 1405 (`SU APN21S-140P6-CS`, AMI BIOS `10.01`) | SMBIOS: `MacBookPro16,3`, `ProcessorType = 1537` |
| **CPU** | AMD Ryzen 5 3500U (4C/8T, Zen+ / Picasso) | `AMD_Vanilla` (`Algrey / Zormeister` Fix PAT `15.0+`) + `ForgedInvariant` + `RestrictEvents.kext` (`revcpu=1`, `revcpuname="AMD Ryzen 5 3500U"`) |
| **iGPU** | AMD Radeon Vega Mobile (`1002:15D8`, Rev `0x71`) | **Working** with `NootedRed.kext` `0.9.0` (`RELEASE`) + BIOS VRAM **2 GB** + `npci=0x2000` |
| **Display** | 1920×1200 @ 60Hz eDP (`INX0038` / `F140J50-401`) | **Working** (`0%–100%` smooth dimming) with `SSDT-PNLF.aml` (`_UID = 17`) + `-NRedDPDelay` + `AMDBacklight=1` + `BrightnessKeys.kext` |
| **Audio** | AMD HD Audio (`1022:15E3`) / Senary SN6140 (`14F1:1F87`, `SUBSYS_14F10393`) | `VoodooHDA_BL.kext` (`3.7.1`, `AllowMSI = True`, `InhibitCache = True`, `oGain = 100`, `NodesToPatch` NID `22`/`25`/`26`) — `Speaker (Analog)` + default `Microphone (Analog)` working; `AppleALC.kext` disabled |
| **NVMe SSD** | HighRel 256 GB (`1E4B:1202` Maxio MAP1202) | `NVMeFix.kext` |
| **Keyboard** | Standard PS/2 (`ACPI\MSFT0001`) | `VoodooPS2Controller.kext` (keyboard plugin only) |
| **Touchpad** | I2C HID (`ACPI\PNP0C50` on `AMDI0010` / `AMDI0030`) | `VoodooI2C.kext` + `VoodooI2CHID.kext` + `SSDT-XOSI.aml` |
| **Wi-Fi** | Realtek RTL8822CE (`10EC:C822`) | `AirportRTW.kext` (`2.3.3`) + `AMFIPass.kext` + `built-in = <01>` (`DeviceProperties`); use `fix_wifi_lqm.sh` for `apsd`/iMessage |
| **Bluetooth** | Realtek Bluetooth (`0BDA:C822`, BT 5.1 USB) | **Working** with `RealtekBluetoothFirmware.kext` (`1.0.0`) + `BlueToolFixup.kext` (`2.7.2`) + `-btlfxboardid` + BT NVRAM keys + `UTBMap.kext` |
| **Webcam** | Realtek / SunplusIT USB 2.0 (`0BDA:5830`) | **Working** natively via UVC; optional low-light tuning via `macos-tools/fix_camera_uvc.sh` |
| **USB** | AMD xHCI `1022:15E0` (`XHC0`) & `1022:15E1` (`XHC1`) | `USBToolBox.kext` + custom `UTBMap.kext` (BT & internal hubs mapped as `255` Internal) |

### Contents (`Move This File to USB Drive/`)

- `EFI/BOOT/` & `EFI/OC/` — OpenCore `1.0.8` EFI (`LauncherOption = Full`, `ScanPolicy = 0`, `Timeout = 2`)
- `macos-tools/fix_gpu_freeze.sh` — macOS Sequoia anti-freeze script (disables CoreMedia `allowMetalTransferSession`, enables `Reduce transparency` & `Reduce motion`, disables screen saver, and resets crashed Wallpaper cache in Desktop or Recovery Mode)
- `macos-tools/fix_wifi_lqm.sh` — Fixes `AirportRTW` `LinkQuality = -2` on Sequoia via LaunchDaemon so Apple Push Service (`apsd`), iMessage, FaceTime, and Find My work over Wi-Fi (`en0`)
- `macos-tools/fix_camera_uvc.sh` — Optional UVC camera tuning tool for the built-in `0BDA:5830` webcam (improves low-light exposure, 50 Hz anti-flicker, brightness/contrast, with `--brighter`, `--reset`, and `--install-autostart`)
- `macos-tools/fix_sleep.sh` — Configures `pmset` for Display Sleep only by default (`--display-only`, disables idle S3 system sleep + `hibernatemode`/`standby`/`powernap`/`proximitywake`, with `--disable-all-sleep`, `--ac-autosleep`, `--status`, and `--restore`)

#### ACPI (`EFI/OC/ACPI/`)
Generated from the machine's native `DSDT`:
- `SSDT-EC.aml` — Laptop EC companion preserving `\_SB.PCI0.SBRG.EC0`
- `SSDT-USBX.aml` — USB power properties
- `SSDT-XOSI.aml` — `_OSI` override through Windows 10 (enables `\_SB.GPIO` & `\_SB.I2CD` for the I2C touchpad)
- `SSDT-HPET.aml` — Resolves `HPET` / `PIC` / `TMR` / `RTC0` IRQ conflicts (paired with ACPI patches in `config.plist`)
- `SSDT-PNLF.aml` — Backlight control (`_UID = 17` / `0x11` for internal eDP compatibility)
- `SSDT-ALS0.aml` — Fake Ambient Light Sensor *(disabled to avoid fake ALS auto-brightness interference on eDP backlight)*
- `SSDT-SBUS-MCHC.aml` — SMBus compatibility on `\_SB.PCI0.D01E`
- `SSDT-GPRW.aml` — Disables wake GPE `0x19` (`GP17`/`XHC0`/`XHC1`) and `0x08` (`GPP0`–`GPP6`/`GP18`) on Darwin while keeping `LID0` (`0x0E`)

#### Drivers & Tools (`EFI/OC/Drivers/`, `EFI/OC/Tools/`)
- `OpenRuntime.efi`, `HfsPlus.efi`, `OpenCanopy.efi` (`Acidanthera\GoldenGate` active; `Chardonnay` and `Syrah` also included), `ResetNvramEntry.efi`, `ToggleSipEntry.efi`, `FirmwareSettingsEntry.efi`
- `OpenShell.efi` (`UEFI Shell`), `CleanNvram.efi` (press `Space` in OpenCore picker to show auxiliary tools)

#### Kexts (`EFI/OC/Kexts/`)
1. `Lilu.kext` (`1.7.2`)
2. `NootedRed.kext` (`0.9.0` `RELEASE` nightly, commit `9ff85a6` — loaded immediately after `Lilu.kext`; do **not** add `WhateverGreen.kext`)
3. `AMFIPass.kext` (`1.4.1`)
4. `AirportRTW.kext` (`2.3.3` Sequoia build)
5. `VirtualSMC.kext` (`1.3.8`)
6. `SMCBatteryManager.kext`
7. `SMCRadeonSensors.kext` (`2.4.0`)
8. `ECEnabler.kext` (`1.0.6`)
9. `ForgedInvariant.kext` (`1.5.0`)
10. `VoodooHDA_BL.kext` (`3.7.1`) *(replaces `AppleALC.kext` `1.9.8`, which is disabled because `14F1:1F87` is not in upstream `1.9.8`)*
11. `NVMeFix.kext` (`1.1.3`)
12. `RestrictEvents.kext` (`1.1.6`, CPU string `AMD Ryzen 5 3500U` via `revcpu` / `revcpuname`)
13. `BrightnessKeys.kext` (`1.0.3`)
14. `USBToolBox.kext` (`1.2.0`) + `UTBMap.kext` (`UTBDefault.kext` disabled)
15. `RealtekBluetoothFirmware.kext` (`1.0.0`, embeds RTL8822CU firmware for `0BDA:C822`) + `BlueToolFixup.kext` (`2.7.2`, paired with `-btlfxboardid`)
16. `VoodooPS2Controller.kext` (`2.3.7` — only `VoodooPS2Keyboard.kext` enabled)
17. `VoodooI2C.kext` (`2.9.1` — `VoodooGPIO`, `VoodooI2CServices`, `VoodooInput`) + `VoodooI2CHID.kext`
- *Disabled in `config.plist`:* `AppleALC.kext`, `SMCLightSensor.kext` (fake ALS interference), `UTBDefault.kext`

### BIOS Prerequisites
- **Secure Boot:** Disabled
- **Fast Boot:** Disabled
- **UMA Frame Buffer Size (VRAM):** Set to **2 GB** (minimum 512 MB–1 GB; 2 GB verified working on 16 GB RAM)
- **Above 4G Decoding:** Not exposed in stock AMI BIOS `10.01`, so `npci=0x2000` is active in `boot-args`. *(If you unlock and enable Above 4G Decoding via Smokeless-UMAF, remove `npci=0x2000`.)*

### Setup, Anti-Freeze & Dual-Boot Instructions

1. **Fresh macOS Recovery / Installer:**
   - During the initial macOS Recovery/Installer boot, add `-NRedOff` temporarily to `NVRAM -> Add -> 7C436110-AB2A-4BBB-A880-FE41995C9F82 -> boot-args` to avoid recovery black screens.
   - Once macOS is installed on the internal NVMe SSD, remove `-NRedOff` to restore the default accelerated `boot-args` (`-v npci=0x2000 -NRedDPDelay AMDBacklight=1 -btlfxboardid`).

2. **Prevent Sequoia Wallpaper / Compute Freezes (`fix_gpu_freeze.sh`):**
   - On macOS Sonoma/Sequoia, `NootedRed` can hang in `computeUQ0`/`computeUQ5` (`[VTMTSComputeFunction]`) when opening dynamic wallpapers or Memoji/Avatar pickers (`ChefKissInc/NootedRed#235`), causing `GPU Reset` / `WindowServer` freezes.
   - Copy `Move This File to USB Drive/macos-tools/fix_gpu_freeze.sh` to your USB drive (`macos-tools/fix_gpu_freeze.sh`) and run it once in macOS Terminal:
     ```bash
     bash /Volumes/*/macos-tools/fix_gpu_freeze.sh
     ```
   - This sets `allowMetalTransferSession -bool NO` on `/Library/Preferences/com.apple.coremedia`, enables **Reduce transparency** & **Reduce motion**, disables Screen Saver, and resets the Wallpaper store if run from Recovery Mode (or Desktop).
   - **If you already chose a crashing wallpaper and freeze at login:** either run `bash /Volumes/*/macos-tools/fix_gpu_freeze.sh` in **Recovery Mode -> Utilities -> Terminal**, or temporarily add `-NRedOff` to `boot-args` to boot Desktop unaccelerated, run `fix_gpu_freeze.sh`, switch wallpaper to a solid **Color** in System Settings, remove `-NRedOff`, and reboot.
   - For Chromium/Electron-based browsers and IDEs (Chrome, Edge, VS Code, Antigravity IDE, Discord, Spotify), disable **Hardware Acceleration** / **GPU Rasterization** to prevent `AMDRadeonX5000` `NMIPI TLB flush timeout` GPU hangs on Vega 8 Sequoia:
     - **VS Code / Antigravity IDE:** set `"disable-hardware-acceleration": true` in `~/.vscode/argv.json` or `~/.antigravity-ide/argv.json`, and `"terminal.integrated.gpuAcceleration": "off"` in User `settings.json`, then fully quit (`Cmd+Q`) and relaunch.
     - **Chromium browsers:** disable *Use graphics acceleration when available*, launch with `--disable-gpu`, or use **Safari**.

3. **Display, Bluetooth & Troubleshooting Notes:**
   - Do **not** use `NootedRed v0.8.10` on Sequoia `15.8.x` — it triggers `AMDRadeonAccelerator` `0xe00002bc` black screens after PIN login; `v0.9.0` (`RELEASE`) resolves this.
   - **Bluetooth (`0BDA:C822`) + Brightness compatibility:** On macOS Sequoia (`Darwin 24`), `BlueToolFixup.kext` `2.7.2` requires `-btlfxboardid` in `boot-args` (plus NVRAM `bluetoothExternalDongleFailed = <00>` and `bluetoothInternalControllerInfo = 14 zero bytes`) and `UTBMap.kext` (`PRT2 = 255` Internal) so `bluetoothd` uses USB transport instead of PCIe on `MacBookPro16,3`. Together with `SSDT-PNLF.aml` (`_UID = 17`) and `RestrictEvents.kext` (`1.1.6`), Bluetooth, `1%–100%` eDP dimming, and the `AMD Ryzen 5 3500U` CPU name all work cleanly. *(Note: do not add `-btlfxallowanyaddr`, and keep `SSDT-PNLF.aml` at `_UID = 17`.)*
   - **Sleep / Display Sleep (`fix_sleep.sh`):** On this AMD Picasso / `NootedRed` platform, macOS S3 sleep bounces back (`Wake reason: ?`), leaving the fan spinning and occasionally locking PS/2 keyboard input or latching the `INX0038` eDP `1%–90%` backlight range. Use **Display Sleep + Lock Screen** (`bash "Move This File to USB Drive/macos-tools/fix_sleep.sh"` sets `sleep 0` with `displaysleep` active; add `--disable-all-sleep` to also block lid-close/menu sleep and shut down before putting the laptop in a bag). If a failed S3 cycle latches `1%–90%` brightness, a brief boot into Windows resets the panel.
   - Always run **Reset NVRAM** (press `Space` in OpenCore picker) after changing kexts or `config.plist`.
   - OpenCore is configured for fast boot (`Target = 0`, `AppleDebug = False`, `Timeout = 2`). Once stable, you can remove `-v` from `boot-args`.

4. **Dual Boot with Windows on a Single EFI Partition (Without USB Drive):**
   - Total `EFI/` size is **~38.3 MB** (check free space on your Windows 100 MB EFI partition first; you may delete unused `Chardonnay` and `Syrah` themes in `EFI/OC/Resources/Image/Acidanthera/` if tight). Keep your USB drive as a rescue backup!
   - In Windows **Command Prompt / PowerShell (Run as Administrator)**:
     ```powershell
     mountvol S: /S
     dir S:\EFI
     xcopy "F:\EFI\OC" "S:\EFI\OC" /E /I /H /Y
     ```
     *(Never delete `S:\EFI\Microsoft`! Confirm `S:\EFI\OC\OpenCore.efi` exists.)*
   - On AMI BIOSes with an existing `Windows Boot Manager`, BIOS often ignores `BOOTX64.EFI` on the internal NVMe until an entry exists in UEFI NVRAM. Register `\EFI\OC\OpenCore.efi` using one of these methods:
     - **Option A (UEFI Shell from USB OpenCore):** Press `Space` in OpenCore picker -> `UEFI Shell`, find the internal ESP (`FS1:` containing both `EFI\Microsoft` and `EFI\OC`), and run:
       ```text
       bcfg boot add 0 FS1:\EFI\OC\OpenCore.efi "OpenCore"
       bcfg boot dump
       ```
     - **Option B (Windows EasyUEFI):** Create a new UEFI entry (`Linux or other OS`, path `\EFI\OC\OpenCore.efi`) and move it to #1.
     - **Option C (Windows PowerShell Admin via `{bootmgr}`):** Point `{bootmgr}` directly to OpenCore (**note quotes around `"{bootmgr}"` in PowerShell**):
       ```powershell
       bcdedit /set "{bootmgr}" path \EFI\OC\OpenCore.efi
       ```
       *(Verify `S:\EFI\OC\OpenCore.efi` exists first! To revert: `bcdedit /set "{bootmgr}" path \EFI\Microsoft\Boot\bootmgfw.efi`.)*
   - `LauncherOption = Full` is enabled in `config.plist` so OpenCore maintains its UEFI entry across Windows updates. *(Note: booting Windows through OpenCore applies OpenCore's ACPI patches/SMBIOS; for completely native Windows, you can boot `Windows Boot Manager` directly from the BIOS Boot Menu.)*

5. **USB Mapping, Audio & Webcam (`fix_camera_uvc.sh`):**
   - Replace `UTBDefault.kext` with a custom `UTBMap.kext` generated via `USBToolBox` for `XHC0` / `XHC1`.
   - **Audio (`VoodooHDA_BL.kext` `3.7.1`):** `NodesToPatch` merges headphones (`NID 22 = 0x0421401f`) into `Speaker (Analog)` (`as 1`) and external 3.5mm mic (`NID 25 = 0x04a1902f`) into internal `Microphone (Analog)` (`NID 26 = 0x90a72120`, `as 2`). Internal mic works as default input cleanly without the `Conexant (Unknown):` prefix and auto-switches when an external 3.5mm headset mic is connected.
   - **Webcam (`0BDA:5830`):** Works natively via UVC. If the image looks dark or low-contrast indoors (stock defaults: `ae_priority = 0`, `brightness = 0`, `contrast = 26`, `power_line_freq = 60Hz`), run the low-noise UVC tuner:
     ```bash
     bash "Move This File to USB Drive/macos-tools/fix_camera_uvc.sh"
     ```
     Options: `--brighter` (stronger lift), `--reset` (restore firmware defaults), `--install-autostart` / `--uninstall-autostart` (per-user LaunchAgent, no `sudo` needed).

6. **iMessage / FaceTime & Apple Push over `AirportRTW` (`fix_wifi_lqm.sh`):**
   - **Private SMBIOS & `ROM` (local EFI only):** Regenerate your own `SystemSerialNumber`, `MLB`, and `SystemUUID` (`MacBookPro16,3`) using `macserial` / `GenSMBIOS` on your **local EFI** (never push private SMBIOS/ROM to a public GitHub repo). Set `PlatformInfo -> Generic -> ROM` to your real `en0` hardware MAC (`networksetup -listallhardwareports`).
   - **Built-in `en0`:** `DeviceProperties -> Add` already injects `built-in = <01>` on `PciRoot(0x0)/Pci(0x1,0x5)/Pci(0x0,0x0)` (`pci10ec,c822`).
   - **Disable Private Wi-Fi Address:** In **System Settings → Wi-Fi → Details** (active network), set **Private Wi-Fi Address** to **Off** so `ifconfig en0 | grep ether` matches your `ROM`.
   - **Fix `AirportRTW` `LinkQuality = -2` (spinning activation):** `AirportRTW.kext` `2.3.3` leaves `State:/Network/Interface/en0/LinkQuality` at `-2` (`off`), causing `apsd` (Apple Push Service) to stay disconnected (`Connected on 0 interfaces`) and leaving iMessage stuck spinning. Run once in macOS Terminal:
     ```bash
     bash "Move This File to USB Drive/macos-tools/fix_wifi_lqm.sh"
     ```
     This installs a lightweight LaunchDaemon (`/Library/LaunchDaemons/com.advan.fix-wifi-lqm.plist`) that sets `LinkQuality = 100` whenever `en0` has an active IPv4 address and restarts `apsd` + `identityservicesd` (`--once` to test once, `--uninstall` to remove).
   - If migrating from an older SMBIOS, clear stale network config before rebooting + **Reset NVRAM**:
     ```bash
     sudo rm -f /Library/Preferences/SystemConfiguration/NetworkInterfaces.plist /Library/Preferences/SystemConfiguration/preferences.plist
     ```
   - Wi-Fi fallback options (no `LinkQuality` workaround needed): [`flany-dev/RealtekRTL8822C`](https://github.com/flany-dev/RealtekRTL8822C) or a native `Realtek RTL8153` USB-to-Ethernet adapter.

7. **Dual-Boot Clock Sync (Windows + macOS):**
   - Open **Command Prompt (Run as Administrator)** in Windows and run:
     ```cmd
     reg add "HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD /d 1 /f
     net start w32time
     w32tm /resync /force
     ```
   - Reboot once; Windows and macOS will stay synchronized.

### Known Issues
- **S3 System Sleep (`Wake reason: ?`):** While S3 sleep works in Windows, macOS immediately exits S3 (`DarkWake` loop), keeping the fan spinning and occasionally locking PS/2 keyboard input or latching the `INX0038` eDP `1%–90%` backlight range. **Workaround:** Use Display Sleep (`fix_sleep.sh`, default `sleep 0` + `displaysleep`), and shut down before placing the laptop in a bag. If `1%–90%` brightness ever latches after an accidental S3 sleep, a brief boot into Windows resets the panel.
- **Chromium / Electron GPU Crashes (`GPU Reset` / `TLB flush timeout`):** Under `NootedRed` `0.9.0` on Sequoia, apps using Metal/Graphite Dawn (Discord, VS Code, Antigravity IDE, Chrome/Edge/Brave) can trigger `AMDRadeonX5000` `GPU Reset` or `IPI` / `TLB flush timeout` kernel panics. **Workaround:** Disable GPU acceleration per app (`"disable-hardware-acceleration": true` in VS Code/Antigravity `argv.json`, `"chromiumSwitches"` with `disable-gpu`/`disable-gpu-compositing`/`disable-gpu-rasterization`/`disable_metal` in Discord `settings.json`, or `--disable-gpu` / `--use-angle=gl` for Chromium browsers); prefer **Safari** for daily browsing.
- **CoreMedia / Dynamic Wallpaper Freeze:** Dynamic wallpapers and avatar/Memoji pickers can hang `VTMTSComputeFunction`. **Workaround:** Run `macos-tools/fix_gpu_freeze.sh` (`allowMetalTransferSession = NO`) and use a solid color wallpaper.
- **VDA / Hardware Video Decode:** `VDADecoderCreate` fails (`status = -12474`) and `VTDecompressionSessionCreate` falls back to CPU software decode (`UsingHardwareAcceleratedVideoDecoder = NO`) under `NootedRed` + `MacBookPro16,3` + `allowMetalTransferSession = 0`.
- **Wi-Fi `LinkQuality = -2` on Sequoia:** `AirportRTW` (`2.3.3`) requires `macos-tools/fix_wifi_lqm.sh` so `apsd`, iMessage, and FaceTime work over `en0`.

---

<a id="bahasa-indonesia"></a>
## Bahasa Indonesia

Konfigurasi EFI OpenCore `1.0.8` yang disesuaikan khusus untuk laptop **ADVAN 1405** (`SU APN21S-140P6-CS`), terverifikasi boot **macOS Sequoia 15.8.3 (`24H241`)** dengan akselerasi GPU Vega 8.

> [!WARNING]
> **Sebelum push ke repo publik atau pemakaian harian:** Buat ulang `SystemSerialNumber`, `MLB`, `SystemUUID`, dan `ROM` milik Anda sendiri pada `PlatformInfo -> Generic` menggunakan `GenSMBIOS` atau `macserial` (`MacBookPro16,3`).
> Selalu simpan cadangan EFI USB yang sudah berjalan sebelum mengubah konfigurasi.

### Spesifikasi Hardware

| Komponen | Model / ID | Status / Catatan |
| :--- | :--- | :--- |
| **Laptop / Board** | ADVAN 1405 (`SU APN21S-140P6-CS`, AMI BIOS `10.01`) | SMBIOS: `MacBookPro16,3`, `ProcessorType = 1537` |
| **CPU** | AMD Ryzen 5 3500U (4C/8T, Zen+ / Picasso) | Patch `AMD_Vanilla` (`Algrey / Zormeister` Fix PAT `15.0+`) + `ForgedInvariant` + `RestrictEvents.kext` (`revcpu=1`, `revcpuname="AMD Ryzen 5 3500U"`) |
| **iGPU** | AMD Radeon Vega Mobile (`1002:15D8`, Rev `0x71`) | **Aktif** dengan `NootedRed.kext` `0.9.0` (`RELEASE`) + VRAM BIOS **2 GB** + `npci=0x2000` |
| **Layar** | 1920×1200 @ 60Hz eDP (`INX0038` / `F140J50-401`) | **Aktif** (redup mulus `0%–100%`) dengan `SSDT-PNLF.aml` (`_UID = 17`) + `-NRedDPDelay` + `AMDBacklight=1` + `BrightnessKeys.kext` |
| **Audio** | AMD HD Audio (`1022:15E3`) / Senary SN6140 (`14F1:1F87`, `SUBSYS_14F10393`) | `VoodooHDA_BL.kext` (`3.7.1`, `AllowMSI = True`, `InhibitCache = True`, `oGain = 100`, `NodesToPatch` NID `22`/`25`/`26`) — `Speaker (Analog)` + default `Microphone (Analog)` aktif; `AppleALC.kext` nonaktif |
| **NVMe SSD** | HighRel 256 GB (`1E4B:1202` Maxio MAP1202) | `NVMeFix.kext` |
| **Keyboard** | Standard PS/2 (`ACPI\MSFT0001`) | `VoodooPS2Controller.kext` (hanya plugin keyboard aktif) |
| **Touchpad** | I2C HID (`ACPI\PNP0C50` pada `AMDI0010` / `AMDI0030`) | `VoodooI2C.kext` + `VoodooI2CHID.kext` + `SSDT-XOSI.aml` |
| **Wi-Fi** | Realtek RTL8822CE (`10EC:C822`) | `AirportRTW.kext` (`2.3.3`) + `AMFIPass.kext` + `built-in = <01>` (`DeviceProperties`); pakai `fix_wifi_lqm.sh` untuk `apsd`/iMessage |
| **Bluetooth** | Realtek Bluetooth (`0BDA:C822`, BT 5.1 USB) | **Aktif** dengan `RealtekBluetoothFirmware.kext` (`1.0.0`) + `BlueToolFixup.kext` (`2.7.2`) + `-btlfxboardid` + key NVRAM BT + `UTBMap.kext` |
| **Webcam** | Realtek / SunplusIT USB 2.0 (`0BDA:5830`) | **Aktif** native (UVC); opsional tuning cahaya redup lewat `macos-tools/fix_camera_uvc.sh` |
| **USB** | AMD xHCI `1022:15E0` (`XHC0`) & `1022:15E1` (`XHC1`) | `USBToolBox.kext` + `UTBMap.kext` kustom (BT & hub internal diset `255` Internal) |

### Isi Paket (`Move This File to USB Drive/`)

- `EFI/BOOT/` & `EFI/OC/` — EFI OpenCore `1.0.8` (`LauncherOption = Full`, `ScanPolicy = 0`, `Timeout = 2`)
- `macos-tools/fix_gpu_freeze.sh` — Script anti-freeze Sequoia (menonaktifkan CoreMedia `allowMetalTransferSession`, mengaktifkan `Reduce transparency` & `Reduce motion`, mematikan screen saver, serta mereset cache Wallpaper yang bikin crash baik di mode Desktop maupun Recovery)
- `macos-tools/fix_wifi_lqm.sh` — Memperbaiki `LinkQuality = -2` pada `AirportRTW` di Sequoia lewat LaunchDaemon agar Apple Push Service (`apsd`), iMessage, FaceTime, dan Find My aktif via Wi-Fi (`en0`)
- `macos-tools/fix_camera_uvc.sh` — Tool opsional tuning UVC kamera bawaan `0BDA:5830` (mengatur auto-exposure cahaya redup, anti-flicker 50 Hz, brightness/contrast; mendukung `--brighter`, `--reset`, dan `--install-autostart`)
- `macos-tools/fix_sleep.sh` — Mengatur `pmset` agar default memakai **Display Sleep saja** (`--display-only`: menonaktifkan auto S3 system sleep + `hibernatemode`/`standby`/`powernap`/`proximitywake`; mendukung `--disable-all-sleep`, `--ac-autosleep`, `--status`, dan `--restore`)

#### ACPI (`EFI/OC/ACPI/`)
Dihasilkan langsung dari `DSDT` asli mesin ini:
- `SSDT-EC.aml` — Companion EC laptop (tetap menjaga `\_SB.PCI0.SBRG.EC0` bawaan)
- `SSDT-USBX.aml` — Properti daya port USB
- `SSDT-XOSI.aml` — Override `_OSI` hingga Windows 10 (mengaktifkan `\_SB.GPIO` & `\_SB.I2CD` untuk touchpad I2C)
- `SSDT-HPET.aml` — Mengatasi konflik IRQ `HPET` / `PIC` / `TMR` / `RTC0` (berpasangan dengan patch ACPI di `config.plist`)
- `SSDT-PNLF.aml` — Kontrol kecerahan layar (`_UID = 17` / `0x11` untuk kompatibilitas panel eDP internal)
- `SSDT-ALS0.aml` — Sensor cahaya virtual *(dinonaktifkan agar tidak memicu gangguan auto-brightness pada panel eDP)*
- `SSDT-SBUS-MCHC.aml` — Kompatibilitas SMBus pada `\_SB.PCI0.D01E`
- `SSDT-GPRW.aml` — Menonaktifkan wake GPE `0x19` (`GP17`/`XHC0`/`XHC1`) dan `0x08` (`GPP0`–`GPP6`/`GP18`) di Darwin sambil mempertahankan `LID0` (`0x0E`)

#### Drivers & Tools (`EFI/OC/Drivers/`, `EFI/OC/Tools/`)
- `OpenRuntime.efi`, `HfsPlus.efi`, `OpenCanopy.efi` (tema aktif `Acidanthera\GoldenGate`; `Chardonnay` dan `Syrah` tersedia sebagai cadangan), `ResetNvramEntry.efi`, `ToggleSipEntry.efi`, `FirmwareSettingsEntry.efi`
- `OpenShell.efi` (`UEFI Shell`), `CleanNvram.efi` (tekan **Spasi** di menu OpenCore untuk menampilkan opsi alat bantu)

#### Kexts (`EFI/OC/Kexts/`)
1. `Lilu.kext` (`1.7.2`)
2. `NootedRed.kext` (`0.9.0` nightly `RELEASE`, commit `9ff85a6` — dimuat tepat setelah `Lilu.kext`; **jangan** pasang `WhateverGreen.kext`)
3. `AMFIPass.kext` (`1.4.1`)
4. `AirportRTW.kext` (`2.3.3` versi Sequoia)
5. `VirtualSMC.kext` (`1.3.8`)
6. `SMCBatteryManager.kext`
7. `SMCRadeonSensors.kext` (`2.4.0`)
8. `ECEnabler.kext` (`1.0.6`)
9. `ForgedInvariant.kext` (`1.5.0`)
10. `VoodooHDA_BL.kext` (`3.7.1`) *(menggantikan `AppleALC.kext` `1.9.8` yang dinonaktifkan karena codec `14F1:1F87` belum masuk rilis upstream `1.9.8`)*
11. `NVMeFix.kext` (`1.1.3`)
12. `RestrictEvents.kext` (`1.1.6`, label CPU `AMD Ryzen 5 3500U` via `revcpu` / `revcpuname`)
13. `BrightnessKeys.kext` (`1.0.3`)
14. `USBToolBox.kext` (`1.2.0`) + `UTBMap.kext` (`UTBDefault.kext` dinonaktifkan)
15. `RealtekBluetoothFirmware.kext` (`1.0.0`, memuat firmware RTL8822CU untuk `0BDA:C822`) + `BlueToolFixup.kext` (`2.7.2`, berpasangan dengan `-btlfxboardid`)
16. `VoodooPS2Controller.kext` (`2.3.7` — hanya `VoodooPS2Keyboard.kext` aktif)
17. `VoodooI2C.kext` (`2.9.1` — `VoodooGPIO`, `VoodooI2CServices`, `VoodooInput`) + `VoodooI2CHID.kext`
- *Dinonaktifkan di `config.plist`:* `AppleALC.kext`, `SMCLightSensor.kext` (gangguan fake ALS), `UTBDefault.kext`

### Prasyarat BIOS
- **Secure Boot:** Disabled
- **Fast Boot:** Disabled
- **UMA Frame Buffer Size (VRAM):** Set ke **2 GB** (minimal 512 MB–1 GB; **2 GB** terverifikasi stabil pada RAM 16 GB)
- **Above 4G Decoding:** Menu tersembunyi di BIOS bawaan AMI `10.01`, sehingga `npci=0x2000` dipertahankan di `boot-args`. *(Jika Anda mengaktifkan Above 4G Decoding lewat Smokeless-UMAF, hapus `npci=0x2000`.)*

### Panduan Instalasi, Anti-Freeze & Dual-Boot

1. **Boot Recovery / Installer Awal:**
   - Saat proses instalasi awal lewat macOS Recovery/Installer, tambahkan `-NRedOff` sementara di `NVRAM -> Add -> 7C436110-AB2A-4BBB-A880-FE41995C9F82 -> boot-args` agar tidak black screen di layar installer.
   - Setelah macOS terpasang di NVMe SSD, hapus `-NRedOff` agar kembali ke `boot-args` akselerasi penuh (`-v npci=0x2000 -NRedDPDelay AMDBacklight=1 -btlfxboardid`).

2. **Mencegah Freeze Wallpaper / Compute di Sequoia (`fix_gpu_freeze.sh`):**
   - Di macOS Sonoma/Sequoia, `NootedRed` bisa hang pada `computeUQ0`/`computeUQ5` (`[VTMTSComputeFunction]`) saat membuka wallpaper dinamis atau pemilih avatar/Memoji (`ChefKissInc/NootedRed#235`), memicu `GPU Reset` dan *freeze* pada `WindowServer`.
   - Salin `Move This File to USB Drive/macos-tools/fix_gpu_freeze.sh` ke USB (`macos-tools/fix_gpu_freeze.sh`), lalu jalankan di Terminal macOS:
     ```bash
     bash /Volumes/*/macos-tools/fix_gpu_freeze.sh
     ```
   - Script ini mematikan `allowMetalTransferSession -bool NO` pada `/Library/Preferences/com.apple.coremedia`, menyalakan **Reduce transparency** & **Reduce motion**, mematikan Screen Saver, serta membackup/mereset cache wallpaper yang bermasalah.
   - **Jika sudah terlanjur memilih wallpaper dan terus crash saat login:** jalankan `bash /Volumes/*/macos-tools/fix_gpu_freeze.sh` dari **Recovery Mode → Utilities → Terminal**, **atau** tambahkan `-NRedOff` sementara di `boot-args` supaya bisa masuk desktop tanpa akselerasi GPU, jalankan scriptnya, ganti wallpaper ke warna solid (`Colors`) di System Settings, lalu lepas `-NRedOff` dan restart.
   - Untuk browser dan IDE berbasis Chromium/Electron (Chrome, Edge, VS Code, Antigravity IDE, Discord, Spotify), matikan **Hardware Acceleration** / **GPU Rasterization** agar tidak memicu kernel panic `AMDRadeonX5000` (`NMIPI TLB flush timeout`) pada Vega 8 Sequoia:
     - **VS Code / Antigravity IDE:** tambahkan `"disable-hardware-acceleration": true` di `~/.vscode/argv.json` atau `~/.antigravity-ide/argv.json`, serta `"terminal.integrated.gpuAcceleration": "off"` di `settings.json`, lalu quit penuh (`Cmd+Q`) dan buka ulang.
     - **Browser Chromium:** matikan *Use graphics acceleration when available*, jalankan dengan `--disable-gpu`, atau gunakan **Safari**.

3. **Troubleshooting Display, Bluetooth & Kecepatan Boot:**
   - **Jangan** memakai `NootedRed v0.8.10` di Sequoia `15.8.x` — versi lama memicu error `AMDRadeonAccelerator` `0xe00002bc` (layar hitam setelah login PIN); versi `v0.9.0` (`RELEASE`) mengatasi masalah ini.
   - **Kompatibilitas Bluetooth (`0BDA:C822`) + Brightness:** Di macOS Sequoia (`Darwin 24`), `BlueToolFixup.kext` `2.7.2` membutuhkan `-btlfxboardid` di `boot-args` (serta key NVRAM `bluetoothExternalDongleFailed = <00>` dan `bluetoothInternalControllerInfo = 14 byte nol`) dan `UTBMap.kext` (`PRT2 = 255` Internal) agar `bluetoothd` memakai transport USB alih-alih PCIe pada SMBIOS `MacBookPro16,3`. Bersama `SSDT-PNLF.aml` (`_UID = 17`) dan `RestrictEvents.kext` (`1.1.6`), Bluetooth, slider kecerahan `1%–100%`, dan nama CPU `AMD Ryzen 5 3500U` semuanya bekerja bersamaan. *(Catatan: jangan tambahkan `-btlfxallowanyaddr`, dan pertahankan `SSDT-PNLF.aml` pada `_UID = 17`.)*
   - **Sleep / Display Sleep (`fix_sleep.sh`):** Pada AMD Picasso / `NootedRed`, S3 sleep macOS langsung bangun kembali (`Wake reason: ?`), membuat kipas tetap berputar dan kadang mengunci keyboard PS/2 maupun range brightness `1%–90%` panel eDP `INX0038`. Gunakan **Display Sleep + Lock Screen** (`bash "Move This File to USB Drive/macos-tools/fix_sleep.sh"` menyetel `sleep 0` dengan `displaysleep` aktif; pakai `--disable-all-sleep` jika ingin ikut memblokir sleep saat tutup layar, lalu Shut Down sebelum dimasukkan ke tas). Jika S3 terlanjur mengunci brightness `1%–90%`, reboot sebentar ke Windows akan me-reset panel.
   - Selalu pilih **Reset NVRAM** (tekan **Spasi** di OpenCore picker) setiap selesai mengubah kext atau `config.plist`.
   - OpenCore sudah diset untuk boot cepat (`Target = 0`, `AppleDebug = False`, `Timeout = 2`). Jika sudah stabil, `-v` pada `boot-args` boleh dihapus agar langsung tampil logo Apple.

4. **Dual Boot Windows + macOS dalam 1 Partisi EFI (Tanpa USB):**
   - Ukuran total folder `EFI/` sekitar **38,3 MB** (cek dulu sisa ruang di partisi EFI Windows 100 MB; jika mepet, tema cadangan `Chardonnay` dan `Syrah` di `EFI/OC/Resources/Image/Acidanthera/` boleh dihapus). Tetap simpan USB OpenCore sebagai cadangan darurat.
   - Buka **Command Prompt / PowerShell (Run as Administrator)** di Windows:
     ```powershell
     mountvol S: /S
     dir S:\EFI
     xcopy "F:\EFI\OC" "S:\EFI\OC" /E /I /H /Y
     ```
     *(**Jangan** pernah menghapus `S:\EFI\Microsoft`! Pastikan `S:\EFI\OC\OpenCore.efi` benar-benar ada, bukan dobel di `S:\EFI\EFI\OC`.)*
   - Pada BIOS AMI yang sudah memiliki `Windows Boot Manager`, BIOS biasanya mengabaikan `BOOTX64.EFI` di NVMe internal sampai entry UEFI didaftarkan ke NVRAM. Pilih salah satu cara berikut:
     - **Opsi A (`UEFI Shell` dari USB OpenCore — paling bersih):** Tekan **Spasi** di menu OpenCore → pilih `UEFI Shell`, cari drive ESP internal (misalnya `FS1:` yang berisi folder `EFI\Microsoft` dan `EFI\OC`), lalu jalankan:
       ```text
       bcfg boot add 0 FS1:\EFI\OC\OpenCore.efi "OpenCore"
       bcfg boot dump
       ```
     - **Opsi B (Aplikasi Windows EasyUEFI):** Buat entry UEFI baru (`Linux or other OS`, path `\EFI\OC\OpenCore.efi`) dan geser ke urutan #1.
     - **Opsi C (PowerShell Admin via `{bootmgr}`):** Arahkan `{bootmgr}` langsung ke OpenCore (**wajib pakai tanda kutip pada `"{bootmgr}"` di PowerShell**):
       ```powershell
       bcdedit /set "{bootmgr}" path \EFI\OC\OpenCore.efi
       ```
       *(Pastikan `S:\EFI\OC\OpenCore.efi` ada sebelum menjalankan perintah ini. Untuk mengembalikan ke Windows langsung: `bcdedit /set "{bootmgr}" path \EFI\Microsoft\Boot\bootmgfw.efi`.)*
   - `LauncherOption = Full` sudah aktif di `config.plist` agar entry UEFI `OpenCore` tetap terjaga setelah Windows Update. *(Catatan: booting Windows lewat OpenCore juga membawa patch ACPI/SMBIOS; jika ingin Windows benar-benar murni tanpa injeksi OpenCore, pilih `Windows Boot Manager` lewat Boot Menu BIOS.)*

5. **USB Mapping, Audio & Webcam (`fix_camera_uvc.sh`):**
   - Ganti `UTBDefault.kext` dengan `UTBMap.kext` hasil mapping port fisik (`XHC0` / `XHC1`) menggunakan `USBToolBox`.
   - **Audio (`VoodooHDA_BL.kext` `3.7.1`):** `NodesToPatch` menggabungkan headphone (`NID 22 = 0x0421401f`) ke `Speaker (Analog)` (`as 1`) serta mic eksternal 3.5mm (`NID 25 = 0x04a1902f`) ke mic internal `Microphone (Analog)` (`NID 26 = 0x90a72120`, `as 2`). Mic internal langsung menjadi default input tanpa prefix `Conexant (Unknown):` dan otomatis berpindah saat mic jack 3.5mm dicolok.
   - **Webcam (`0BDA:5830`):** Berfungsi native (UVC). Jika tampilan kamera di ruangan redup terlihat gelap/pudar (bawaan firmware: `ae_priority = 0`, `brightness = 0`, `contrast = 26`, `power_line_freq = 60Hz`), jalankan script tuning low-noise:
     ```bash
     bash "Move This File to USB Drive/macos-tools/fix_camera_uvc.sh"
     ```
     Opsi lain: `--brighter` (lebih terang), `--reset` (kembali ke default firmware), `--install-autostart` / `--uninstall-autostart` (otomatis tiap login tanpa `sudo`).

6. **iMessage / FaceTime & Apple Push via `AirportRTW` (`fix_wifi_lqm.sh`):**
   - **SMBIOS & `ROM` pribadi (hanya di EFI lokal):** Generate `SystemSerialNumber`, `MLB`, dan `SystemUUID` baru (`MacBookPro16,3`) memakai `macserial` / `GenSMBIOS` khusus di partisi **EFI lokal** (jangan push identitas pribadi ke repo GitHub publik). Isi `PlatformInfo -> Generic -> ROM` sesuai hardware MAC `en0` Anda (`networksetup -listallhardwareports`).
   - **Status `built-in` pada `en0`:** `DeviceProperties -> Add` sudah menyuntikkan `built-in = <01>` pada `PciRoot(0x0)/Pci(0x1,0x5)/Pci(0x0,0x0)` (`pci10ec,c822`).
   - **Matikan Private Wi-Fi Address:** Buka **System Settings → Wi-Fi → Details** (pada Wi-Fi aktif) → ubah **Private Wi-Fi Address** ke **Off** agar `ifconfig en0 | grep ether` cocok dengan `ROM`.
   - **Fix `AirportRTW` `LinkQuality = -2` (aktivasi muter terus / *spinning*):** `AirportRTW.kext` `2.3.3` menahan `State:/Network/Interface/en0/LinkQuality` di `-2` (`off`), sehingga Apple Push Service (`apsd`) tidak mau terhubung (`Connected on 0 interfaces`) dan iMessage macet saat aktivasi. Jalankan sekali di Terminal macOS:
     ```bash
     bash "Move This File to USB Drive/macos-tools/fix_wifi_lqm.sh"
     ```
     Script ini memasang LaunchDaemon ringan (`/Library/LaunchDaemons/com.advan.fix-wifi-lqm.plist`) yang menyetel `LinkQuality = 100` saat `en0` memiliki IPv4 aktif serta merestart `apsd` + `identityservicesd` (`--once` untuk coba sekali, `--uninstall` untuk menghapus).
   - Jika sebelumnya pernah berganti SMBIOS, hapus konfigurasi jaringan lama sebelum reboot + **Reset NVRAM**:
     ```bash
     sudo rm -f /Library/Preferences/SystemConfiguration/NetworkInterfaces.plist /Library/Preferences/SystemConfiguration/preferences.plist
     ```
   - Alternatif Wi-Fi / Internet (tanpa workaround `LinkQuality`): [`flany-dev/RealtekRTL8822C`](https://github.com/flany-dev/RealtekRTL8822C) atau adapter USB-to-Ethernet `Realtek RTL8153`.

7. **Sinkronisasi Jam Dual-Boot (Windows + macOS):**
   - Buka **Command Prompt (Run as Administrator)** di Windows lalu jalankan:
     ```cmd
     reg add "HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD /d 1 /f
     net start w32time
     w32tm /resync /force
     ```
   - Restart laptop satu kali; jam Windows dan macOS akan selalu sinkron.

### Masalah yang Diketahui (Known Issues)
- **S3 System Sleep (`Wake reason: ?`):** Sleep S3 normal di Windows, tetapi di macOS langsung bangun kembali (`DarkWake` loop) sehingga kipas tetap berputar dan kadang mengunci keyboard PS/2 maupun rentang brightness `1%–90%` panel eDP `INX0038`. **Workaround:** Gunakan mode Display Sleep (`fix_sleep.sh`, default `sleep 0` + `displaysleep`), dan lakukan Shut Down sebelum memasukkan laptop ke tas. Jika brightness `1%–90%` sempat nyangkut akibat S3, reboot sebentar ke Windows akan me-reset panel.
- **Crash / Kernel Panic Aplikasi Chromium & Electron (`GPU Reset` / `TLB flush timeout`):** Di `NootedRed` `0.9.0` pada Sequoia, aplikasi yang memakai Metal/Graphite Dawn (Discord, VS Code, Antigravity IDE, Chrome/Edge/Brave) dapat memicu `AMDRadeonX5000` `GPU Reset` atau kernel panic `IPI` / `TLB flush timeout`. **Workaround:** Matikan akselerasi GPU per aplikasi (`"disable-hardware-acceleration": true` di `argv.json` VS Code/Antigravity, `"chromiumSwitches"` dengan `disable-gpu`/`disable-gpu-compositing`/`disable-gpu-rasterization`/`disable_metal` di `settings.json` Discord, atau `--disable-gpu` / `--use-angle=gl` untuk browser Chromium); gunakan **Safari** untuk browsing harian.
- **Freeze CoreMedia / Wallpaper Dinamis:** Wallpaper dinamis dan pemilih avatar/Memoji bisa membuat `VTMTSComputeFunction` hang. **Workaround:** Jalankan `macos-tools/fix_gpu_freeze.sh` (`allowMetalTransferSession = NO`) dan gunakan wallpaper warna solid.
- **VDA / Hardware Video Decode Tidak Aktif:** `VDADecoderCreate` gagal (`status = -12474`) dan `VTDecompressionSessionCreate` memakai software decode CPU (`UsingHardwareAcceleratedVideoDecoder = NO`) pada kombinasi `NootedRed` + `MacBookPro16,3` + `allowMetalTransferSession = 0`.
- **Wi-Fi `LinkQuality = -2` di Sequoia:** `AirportRTW` (`2.3.3`) membutuhkan `macos-tools/fix_wifi_lqm.sh` agar `apsd`, iMessage, dan FaceTime dapat terhubung lewat `en0`.

---

## Credits
- [Acidanthera](https://github.com/acidanthera) (`OpenCorePkg`, `Lilu`, `VirtualSMC`, `AppleALC`, `NVMeFix`, `RestrictEvents`, `BrcmPatchRAM / BlueToolFixup`, `BrightnessKeys`, `VoodooPS2`, `OcBinaryData`)
- [ChefKissInc](https://github.com/ChefKissInc) (`NootedRed`, `ForgedInvariant`, `SMCRadeonSensors`)
- [CloverHackyColor](https://github.com/CloverHackyColor/VoodooHDA) (`VoodooHDA_BL`)
- [AMD-OSX](https://github.com/AMD-OSX/AMD_Vanilla) (`AMD_Vanilla` kernel patches)
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C)
- [USBToolBox](https://github.com/USBToolBox)
- [corpnewt](https://github.com/corpnewt/SSDTTime) (`SSDTTime`)
- [souissiak1-maker](https://github.com/souissiak1-maker/AirportRTW) (`AirportRTW`) & [kaoskinkae](https://github.com/kaoskinkae/AMFIPass) (`AMFIPass`)
