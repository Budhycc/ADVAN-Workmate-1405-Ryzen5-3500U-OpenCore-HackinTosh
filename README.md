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
| **CPU** | AMD Ryzen 5 3500U (4C/8T, Zen+ / Picasso) | `AMD_Vanilla` (`Algrey / Zormeister` Fix PAT `15.0+`) + `ForgedInvariant` + `RestrictEvents` (`AMD Ryzen 5 3500U`) |
| **iGPU** | AMD Radeon Vega Mobile (`1002:15D8`, Rev `0x71`) | **Working** with `NootedRed.kext` `0.9.0` (`RELEASE`) + BIOS VRAM **2 GB** + `npci=0x2000` |
| **Display** | 1920×1200 @ 60Hz eDP (`INX0038` / `F140J50-401`) | **Working** with `SSDT-PNLF.aml` (`_UID = 17`) + `-NRedDPDelay` + `BrightnessKeys.kext` |
| **Audio** | AMD HD Audio (`1022:15E3`) / Senary SN6140 (`14F1:1F87`, `SUBSYS_14F10393`) | `VoodooHDA_BL.kext` (`3.7.1`, `AllowMSI = True`, `InhibitCache = True`, `oGain = 100`, `NodesToPatch` NID `22` `0x0421401f`) — `AppleALC.kext` disabled |
| **NVMe SSD** | HighRel 256 GB (`1E4B:1202` Maxio MAP1202) | `NVMeFix.kext` |
| **Keyboard** | Standard PS/2 (`ACPI\MSFT0001`) | `VoodooPS2Controller.kext` (keyboard plugin only) |
| **Touchpad** | I2C HID (`ACPI\PNP0C50` on `AMDI0010` / `AMDI0030`) | `VoodooI2C.kext` + `VoodooI2CHID.kext` + `SSDT-XOSI.aml` |
| **Wi-Fi** | Realtek RTL8822CE (`10EC:C822`) | Experimental: `AirportRTW.kext` + `AMFIPass.kext` |
| **Bluetooth** | Realtek Bluetooth (`0BDA:C822`) | Experimental (**disabled** by default): `RealtekBluetoothFirmware.kext` + `BlueToolFixup.kext` |
| **USB** | AMD xHCI `1022:15E0` (`XHC0`) & `1022:15E1` (`XHC1`) | `USBToolBox.kext` + `UTBDefault.kext` (replace with `UTBMap.kext`) |

### Contents (`Move This File to USB Drive/`)

- `EFI/BOOT/` & `EFI/OC/` — OpenCore `1.0.8` EFI (`LauncherOption = Full`, `ScanPolicy = 0`, `Timeout = 2`)
- `macos-tools/fix_gpu_freeze.sh` — macOS Sequoia anti-freeze script (disables CoreMedia `allowMetalTransferSession`, enables `Reduce transparency` & `Reduce motion`, disables screen saver, and resets crashed Wallpaper cache in Desktop or Recovery Mode)

#### ACPI (`EFI/OC/ACPI/`)
Generated from the machine's native `DSDT`:
- `SSDT-EC.aml` — Laptop EC companion preserving `\_SB.PCI0.SBRG.EC0`
- `SSDT-USBX.aml` — USB power properties
- `SSDT-XOSI.aml` — `_OSI` override through Windows 10 (enables `\_SB.GPIO` & `\_SB.I2CD` for the I2C touchpad)
- `SSDT-HPET.aml` — Resolves `HPET` / `PIC` / `TMR` / `RTC0` IRQ conflicts (paired with ACPI patches in `config.plist`)
- `SSDT-PNLF.aml` — Backlight control (`_UID = 17` / `0x11` for internal eDP compatibility)
- `SSDT-ALS0.aml` — Fake Ambient Light Sensor (paired with `SMCLightSensor.kext` for backlight persistence)
- `SSDT-SBUS-MCHC.aml` — SMBus compatibility on `\_SB.PCI0.D01E`

#### Drivers & Tools (`EFI/OC/Drivers/`, `EFI/OC/Tools/`)
- `OpenRuntime.efi`, `HfsPlus.efi`, `OpenCanopy.efi` (`Acidanthera\GoldenGate` active; `Chardonnay` and `Syrah` also included), `ResetNvramEntry.efi`, `ToggleSipEntry.efi`, `FirmwareSettingsEntry.efi`
- `OpenShell.efi` (`UEFI Shell`), `CleanNvram.efi` (press `Space` in OpenCore picker to show auxiliary tools)

#### Kexts (`EFI/OC/Kexts/`)
1. `Lilu.kext` (`1.7.2`)
2. `AMFIPass.kext` (`1.4.1`)
3. `AirportRTW.kext` (`2.3.3` Sequoia build)
4. `VirtualSMC.kext` (`1.3.8`)
5. `SMCBatteryManager.kext`
6. `SMCLightSensor.kext` *(for `SSDT-ALS0.aml` backlight persistence)*
7. `SMCRadeonSensors.kext` (`2.4.0`)
8. `ECEnabler.kext` (`1.0.6`)
9. `ForgedInvariant.kext` (`1.5.0`)
10. `NootedRed.kext` (`0.9.0` `RELEASE` nightly, commit `9ff85a6` — do **not** add `WhateverGreen.kext`)
11. `VoodooHDA_BL.kext` (`3.7.1`) *(replaces `AppleALC.kext` `1.9.8`, which is disabled because `14F1:1F87` is not in upstream `1.9.8`)*
12. `NVMeFix.kext` (`1.1.3`)
13. `RestrictEvents.kext` (`1.1.6`) *(patches CPU brand name to `AMD Ryzen 5 3500U` via NVRAM `revcpu` / `revcpuname`)*
14. `BrightnessKeys.kext` (`1.0.3`)
15. `USBToolBox.kext` (`1.2.0`) + `UTBDefault.kext`
16. `RealtekBluetoothFirmware.kext` (`1.0.0`, patched for `0BDA:C822`) + `BlueToolFixup.kext` (`2.7.2`) *(experimental, disabled by default)*
17. `VoodooPS2Controller.kext` (`2.3.7` — only `VoodooPS2Keyboard.kext` enabled)
18. `VoodooI2C.kext` (`2.9.1` — `VoodooGPIO`, `VoodooI2CServices`, `VoodooInput`) + `VoodooI2CHID.kext`

### BIOS Prerequisites
- **Secure Boot:** Disabled
- **Fast Boot:** Disabled
- **UMA Frame Buffer Size (VRAM):** Set to **2 GB** (minimum 512 MB–1 GB; 2 GB verified working on 16 GB RAM)
- **Above 4G Decoding:** Not exposed in stock AMI BIOS `10.01`, so `npci=0x2000` is active in `boot-args`. *(If you unlock and enable Above 4G Decoding via Smokeless-UMAF, remove `npci=0x2000`.)*

### Setup, Anti-Freeze & Dual-Boot Instructions

1. **Fresh macOS Recovery / Installer:**
   - During the initial macOS Recovery/Installer boot, add `-NRedOff` temporarily to `NVRAM -> Add -> 7C436110-AB2A-4BBB-A880-FE41995C9F82 -> boot-args` to avoid recovery black screens.
   - Once macOS is installed on the internal NVMe SSD, remove `-NRedOff` to restore the default accelerated `boot-args` (`-v npci=0x2000 -NRedDPDelay`).

2. **Prevent Sequoia Wallpaper / Compute Freezes (`fix_gpu_freeze.sh`):**
   - On macOS Sonoma/Sequoia, `NootedRed` can hang in `computeUQ0`/`computeUQ5` (`[VTMTSComputeFunction]`) when opening dynamic wallpapers or Memoji/Avatar pickers (`ChefKissInc/NootedRed#235`), causing `GPU Reset` / `WindowServer` freezes.
   - Copy `Move This File to USB Drive/macos-tools/fix_gpu_freeze.sh` to your USB drive (`macos-tools/fix_gpu_freeze.sh`) and run it once in macOS Terminal:
     ```bash
     bash /Volumes/*/macos-tools/fix_gpu_freeze.sh
     ```
   - This sets `allowMetalTransferSession -bool NO` on `/Library/Preferences/com.apple.coremedia`, enables **Reduce transparency** & **Reduce motion**, disables Screen Saver, and resets the Wallpaper store if run from Recovery Mode (or Desktop).
   - **If you already chose a crashing wallpaper and freeze at login:** either run `bash /Volumes/*/macos-tools/fix_gpu_freeze.sh` in **Recovery Mode -> Utilities -> Terminal**, or temporarily add `-NRedOff` to `boot-args` to boot Desktop unaccelerated, run `fix_gpu_freeze.sh`, switch wallpaper to a solid **Color** in System Settings, remove `-NRedOff`, and reboot.
   - For Chromium-based browsers/apps (Chrome, Edge, Discord, Spotify), disable **GPU Rasterization** (`chrome://flags`) / Hardware Acceleration, launch with `--disable-gpu`, or use **Safari** if they trigger GPU hangs.

3. **Display & Troubleshooting Notes:**
   - Do **not** use `NootedRed v0.8.10` on Sequoia `15.8.x` — it triggers `AMDRadeonAccelerator` `0xe00002bc` black screens after PIN login; `v0.9.0` (`RELEASE`) resolves this.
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

5. **USB Mapping & Audio:**
   - Replace `UTBDefault.kext` with a custom `UTBMap.kext` generated via `USBToolBox` for `XHC0` / `XHC1`.
   - Audio uses `VoodooHDA_BL.kext` (`3.7.1`) for `14F1:1F87`; external 3.5mm jack output works, while internal speaker EAPD / jack replug tuning is still experimental (`VoodooHDAVerboseLevel = 3`).
   - Wi-Fi fallback options: [`flany-dev/RealtekRTL8822C`](https://github.com/flany-dev/RealtekRTL8822C) or a native `Realtek RTL8153` USB-to-Ethernet adapter.

6. **Dual-Boot Clock Sync (Windows + macOS):**
   - Open **Command Prompt (Run as Administrator)** in Windows and run:
     ```cmd
     reg add "HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD /d 1 /f
     net start w32time
     w32tm /resync /force
     ```
   - Reboot once; Windows and macOS will stay synchronized.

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
| **CPU** | AMD Ryzen 5 3500U (4C/8T, Zen+ / Picasso) | Patch `AMD_Vanilla` (`Algrey / Zormeister` Fix PAT `15.0+`) + `ForgedInvariant` + `RestrictEvents` (`AMD Ryzen 5 3500U`) |
| **iGPU** | AMD Radeon Vega Mobile (`1002:15D8`, Rev `0x71`) | **Aktif** dengan `NootedRed.kext` `0.9.0` (`RELEASE`) + VRAM BIOS **2 GB** + `npci=0x2000` |
| **Layar** | 1920×1200 @ 60Hz eDP (`INX0038` / `F140J50-401`) | **Aktif** dengan `SSDT-PNLF.aml` (`_UID = 17`) + `-NRedDPDelay` + `BrightnessKeys.kext` |
| **Audio** | AMD HD Audio (`1022:15E3`) / Senary SN6140 (`14F1:1F87`, `SUBSYS_14F10393`) | `VoodooHDA_BL.kext` (`3.7.1`, `AllowMSI = True`, `InhibitCache = True`, `oGain = 100`, `NodesToPatch` NID `22` `0x0421401f`) — `AppleALC.kext` nonaktif |
| **NVMe SSD** | HighRel 256 GB (`1E4B:1202` Maxio MAP1202) | `NVMeFix.kext` |
| **Keyboard** | Standard PS/2 (`ACPI\MSFT0001`) | `VoodooPS2Controller.kext` (hanya plugin keyboard aktif) |
| **Touchpad** | I2C HID (`ACPI\PNP0C50` pada `AMDI0010` / `AMDI0030`) | `VoodooI2C.kext` + `VoodooI2CHID.kext` + `SSDT-XOSI.aml` |
| **Wi-Fi** | Realtek RTL8822CE (`10EC:C822`) | Eksperimental: `AirportRTW.kext` + `AMFIPass.kext` |
| **Bluetooth** | Realtek Bluetooth (`0BDA:C822`) | Eksperimental (**nonaktif** secara default): `RealtekBluetoothFirmware.kext` + `BlueToolFixup.kext` |
| **USB** | AMD xHCI `1022:15E0` (`XHC0`) & `1022:15E1` (`XHC1`) | `USBToolBox.kext` + `UTBDefault.kext` (ganti dengan `UTBMap.kext`) |

### Isi Paket (`Move This File to USB Drive/`)

- `EFI/BOOT/` & `EFI/OC/` — EFI OpenCore `1.0.8` (`LauncherOption = Full`, `ScanPolicy = 0`, `Timeout = 2`)
- `macos-tools/fix_gpu_freeze.sh` — Script anti-freeze Sequoia (menonaktifkan CoreMedia `allowMetalTransferSession`, mengaktifkan `Reduce transparency` & `Reduce motion`, mematikan screen saver, serta mereset cache Wallpaper yang bikin crash baik di mode Desktop maupun Recovery)

#### ACPI (`EFI/OC/ACPI/`)
Dihasilkan langsung dari `DSDT` asli mesin ini:
- `SSDT-EC.aml` — Companion EC laptop (tetap menjaga `\_SB.PCI0.SBRG.EC0` bawaan)
- `SSDT-USBX.aml` — Properti daya port USB
- `SSDT-XOSI.aml` — Override `_OSI` hingga Windows 10 (mengaktifkan `\_SB.GPIO` & `\_SB.I2CD` untuk touchpad I2C)
- `SSDT-HPET.aml` — Mengatasi konflik IRQ `HPET` / `PIC` / `TMR` / `RTC0` (berpasangan dengan patch ACPI di `config.plist`)
- `SSDT-PNLF.aml` — Kontrol kecerahan layar (`_UID = 17` / `0x11` untuk kompatibilitas panel eDP internal)
- `SSDT-ALS0.aml` — Sensor cahaya virtual (berpasangan dengan `SMCLightSensor.kext` untuk persistensi kecerahan layar)
- `SSDT-SBUS-MCHC.aml` — Kompatibilitas SMBus pada `\_SB.PCI0.D01E`

#### Drivers & Tools (`EFI/OC/Drivers/`, `EFI/OC/Tools/`)
- `OpenRuntime.efi`, `HfsPlus.efi`, `OpenCanopy.efi` (tema aktif `Acidanthera\GoldenGate`; `Chardonnay` dan `Syrah` tersedia sebagai cadangan), `ResetNvramEntry.efi`, `ToggleSipEntry.efi`, `FirmwareSettingsEntry.efi`
- `OpenShell.efi` (`UEFI Shell`), `CleanNvram.efi` (tekan **Spasi** di menu OpenCore untuk menampilkan opsi alat bantu)

#### Kexts (`EFI/OC/Kexts/`)
1. `Lilu.kext` (`1.7.2`)
2. `AMFIPass.kext` (`1.4.1`)
3. `AirportRTW.kext` (`2.3.3` versi Sequoia)
4. `VirtualSMC.kext` (`1.3.8`)
5. `SMCBatteryManager.kext`
6. `SMCLightSensor.kext` *(untuk `SSDT-ALS0.aml` persistensi brightness)*
7. `SMCRadeonSensors.kext` (`2.4.0`)
8. `ECEnabler.kext` (`1.0.6`)
9. `ForgedInvariant.kext` (`1.5.0`)
10. `NootedRed.kext` (`0.9.0` nightly `RELEASE`, commit `9ff85a6` — **jangan** pasang `WhateverGreen.kext`)
11. `VoodooHDA_BL.kext` (`3.7.1`) *(menggantikan `AppleALC.kext` `1.9.8` yang dinonaktifkan karena codec `14F1:1F87` belum masuk rilis upstream `1.9.8`)*
12. `NVMeFix.kext` (`1.1.3`)
13. `RestrictEvents.kext` (`1.1.6`) *(menampilkan nama CPU `AMD Ryzen 5 3500U` di About This Mac lewat `revcpu` / `revcpuname`)*
14. `BrightnessKeys.kext` (`1.0.3`)
15. `USBToolBox.kext` (`1.2.0`) + `UTBDefault.kext`
16. `RealtekBluetoothFirmware.kext` (`1.0.0`, dipatch untuk `0BDA:C822`) + `BlueToolFixup.kext` (`2.7.2`) *(eksperimental, nonaktif secara default)*
17. `VoodooPS2Controller.kext` (`2.3.7` — hanya `VoodooPS2Keyboard.kext` aktif)
18. `VoodooI2C.kext` (`2.9.1` — `VoodooGPIO`, `VoodooI2CServices`, `VoodooInput`) + `VoodooI2CHID.kext`

### Prasyarat BIOS
- **Secure Boot:** Disabled
- **Fast Boot:** Disabled
- **UMA Frame Buffer Size (VRAM):** Set ke **2 GB** (minimal 512 MB–1 GB; **2 GB** terverifikasi stabil pada RAM 16 GB)
- **Above 4G Decoding:** Menu tersembunyi di BIOS bawaan AMI `10.01`, sehingga `npci=0x2000` dipertahankan di `boot-args`. *(Jika Anda mengaktifkan Above 4G Decoding lewat Smokeless-UMAF, hapus `npci=0x2000`.)*

### Panduan Instalasi, Anti-Freeze & Dual-Boot

1. **Boot Recovery / Installer Awal:**
   - Saat proses instalasi awal lewat macOS Recovery/Installer, tambahkan `-NRedOff` sementara di `NVRAM -> Add -> 7C436110-AB2A-4BBB-A880-FE41995C9F82 -> boot-args` agar tidak black screen di layar installer.
   - Setelah macOS terpasang di NVMe SSD, hapus `-NRedOff` agar kembali ke `boot-args` akselerasi penuh (`-v npci=0x2000 -NRedDPDelay`).

2. **Mencegah Freeze Wallpaper / Compute di Sequoia (`fix_gpu_freeze.sh`):**
   - Di macOS Sonoma/Sequoia, `NootedRed` bisa hang pada `computeUQ0`/`computeUQ5` (`[VTMTSComputeFunction]`) saat membuka wallpaper dinamis atau pemilih avatar/Memoji (`ChefKissInc/NootedRed#235`), memicu `GPU Reset` dan *freeze* pada `WindowServer`.
   - Salin `Move This File to USB Drive/macos-tools/fix_gpu_freeze.sh` ke USB (`macos-tools/fix_gpu_freeze.sh`), lalu jalankan di Terminal macOS:
     ```bash
     bash /Volumes/*/macos-tools/fix_gpu_freeze.sh
     ```
   - Script ini mematikan `allowMetalTransferSession -bool NO` pada `/Library/Preferences/com.apple.coremedia`, menyalakan **Reduce transparency** & **Reduce motion**, mematikan Screen Saver, serta membackup/mereset cache wallpaper yang bermasalah.
   - **Jika sudah terlanjur memilih wallpaper dan terus crash saat login:** jalankan `bash /Volumes/*/macos-tools/fix_gpu_freeze.sh` dari **Recovery Mode → Utilities → Terminal**, **atau** tambahkan `-NRedOff` sementara di `boot-args` supaya bisa masuk desktop tanpa akselerasi GPU, jalankan scriptnya, ganti wallpaper ke warna solid (`Colors`) di System Settings, lalu lepas `-NRedOff` dan restart.
   - Untuk browser/aplikasi berbasis Chromium (Chrome, Edge, Discord, Spotify), matikan **GPU Rasterization** (`chrome://flags`) / Hardware Acceleration, jalankan dengan `--disable-gpu`, atau gunakan **Safari**.

3. **Troubleshooting Display & Kecepatan Boot:**
   - **Jangan** memakai `NootedRed v0.8.10` di Sequoia `15.8.x` — versi lama memicu error `AMDRadeonAccelerator` `0xe00002bc` (layar hitam setelah login PIN); versi `v0.9.0` (`RELEASE`) mengatasi masalah ini.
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

5. **USB Mapping & Audio:**
   - Ganti `UTBDefault.kext` dengan `UTBMap.kext` hasil mapping port fisik (`XHC0` / `XHC1`) menggunakan `USBToolBox`.
   - Audio memakai `VoodooHDA_BL.kext` (`3.7.1`) untuk codec `14F1:1F87`; output jack 3.5mm berfungsi, sedangkan aktivasi amplifier speaker internal / *jack-sense* masih tahap penyempurnaan (`VoodooHDAVerboseLevel = 3`).
   - Alternatif Wi-Fi / Internet jika `AirportRTW.kext` tidak stabil: [`flany-dev/RealtekRTL8822C`](https://github.com/flany-dev/RealtekRTL8822C) atau adapter USB-to-Ethernet `Realtek RTL8153`.

6. **Sinkronisasi Jam Dual-Boot (Windows + macOS):**
   - Buka **Command Prompt (Run as Administrator)** di Windows lalu jalankan:
     ```cmd
     reg add "HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD /d 1 /f
     net start w32time
     w32tm /resync /force
     ```
   - Restart laptop satu kali; jam Windows dan macOS akan selalu sinkron.

---

## Credits
- [Acidanthera](https://github.com/acidanthera) (`OpenCorePkg`, `Lilu`, `VirtualSMC`, `AppleALC`, `NVMeFix`, `RestrictEvents`, `BrightnessKeys`, `VoodooPS2`, `OcBinaryData`)
- [ChefKissInc](https://github.com/ChefKissInc) (`NootedRed`, `ForgedInvariant`, `SMCRadeonSensors`)
- [CloverHackyColor](https://github.com/CloverHackyColor/VoodooHDA) (`VoodooHDA_BL`)
- [AMD-OSX](https://github.com/AMD-OSX/AMD_Vanilla) (`AMD_Vanilla` kernel patches)
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C)
- [USBToolBox](https://github.com/USBToolBox)
- [corpnewt](https://github.com/corpnewt/SSDTTime) (`SSDTTime`)
- [souissiak1-maker](https://github.com/souissiak1-maker/AirportRTW) (`AirportRTW`) & [kaoskinkae](https://github.com/kaoskinkae/AMFIPass) (`AMFIPass`)
