# ADVAN 1405 (Ryzen 5 3500U) — OpenCore EFI

[English](#english) | [Bahasa Indonesia](#bahasa-indonesia)

---

<a id="english"></a>
## English

OpenCore `1.0.8` EFI configuration tailored for **ADVAN 1405** (`SU APN21S-140P6-CS`), verified booting **macOS Sequoia 15.8.3 (`24H241`)** with full Vega 8 GPU acceleration.

> [!WARNING]
> **Before pushing or daily booting:** Regenerate your own `SystemSerialNumber`, `MLB`, `SystemUUID`, and `ROM` under `PlatformInfo -> Generic` using `GenSMBIOS` or `macserial` (`MacBookPro16,3`).
> Keep a known-working USB EFI backup before making changes.

### Hardware Specifications

| Component | Model / ID | Status / Notes |
| :--- | :--- | :--- |
| **Laptop / Board** | ADVAN 1405 (`SU APN21S-140P6-CS`, AMI BIOS `10.01`) | SMBIOS: `MacBookPro16,3` |
| **CPU** | AMD Ryzen 5 3500U (4C/8T, Zen+ / Picasso) | `AMD_Vanilla` patches (4 physical cores, `Shaneee / Zormeister` Fix PAT `15.0+`) + `ForgedInvariant` |
| **iGPU** | AMD Radeon Vega Mobile (`1002:15D8`, Rev `0x71`) | **Working** with `NootedRed.kext` `0.9.0` (`RELEASE`) + BIOS VRAM **2 GB** + `npci=0x2000` |
| **Display** | 1920×1200 @ 60Hz eDP (`INX0038` / `F140J50-401`) | **Working** with `SSDT-PNLF.aml` (`_UID = 17`) + `-NRedDPDelay` + `BrightnessKeys.kext` |
| **Audio** | AMD HD Audio (`1022:15E3`) / Senary CX8070 (`14F1:1F87`) | `AppleALC.kext` (`alcid=15`, alt `21`) |
| **NVMe SSD** | HighRel 256 GB (`1E4B:1202` Maxio MAP1202) | `NVMeFix.kext` |
| **Keyboard** | Standard PS/2 (`ACPI\MSFT0001`) | `VoodooPS2Controller.kext` (keyboard plugin only) |
| **Touchpad** | I2C HID (`ACPI\PNP0C50` on `AMDI0010` / `AMDI0030`) | `VoodooI2C.kext` + `VoodooI2CHID.kext` + `SSDT-XOSI.aml` |
| **Wi-Fi** | Realtek RTL8822CE (`10EC:C822`) | Experimental: `AirportRTW.kext` + `AMFIPass.kext` |
<<<<<<< HEAD
| **Bluetooth** | Realtek Bluetooth (`0BDA:C822`) | Unsupported on macOS |
=======
| **Bluetooth** | Realtek Bluetooth (`0BDA:C822`) | Experimental (**disabled** by default): `RealtekBluetoothFirmware.kext` + `BlueToolFixup.kext` |
>>>>>>> 8f8e95a (docs: update README with macOS Sequoia 15.8.3 verification and NootedRed 0.9.0 notes)
| **USB** | AMD xHCI `1022:15E0` (`XHC0`) & `1022:15E1` (`XHC1`) | `USBToolBox.kext` + `UTBDefault.kext` (replace with `UTBMap.kext`) |

### EFI Contents (`Move This File to USB Drive/EFI/OC`)

#### ACPI (`EFI/OC/ACPI/`)
Generated from the machine's native `DSDT`:
- `SSDT-EC.aml` — Laptop EC companion preserving `\_SB.PCI0.SBRG.EC0`
- `SSDT-USBX.aml` — USB power properties
- `SSDT-XOSI.aml` — `_OSI` override through Windows 10 (enables `\_SB.GPIO` & `\_SB.I2CD` for the I2C touchpad)
- `SSDT-HPET.aml` — Resolves `HPET` / `PIC` / `TMR` / `RTC0` IRQ conflicts (paired with ACPI patches in `config.plist`)
- `SSDT-PNLF.aml` — Backlight control (`_UID = 17` / `0x11` for internal eDP compatibility)
- `SSDT-ALS0.aml` — Fake Ambient Light Sensor (**disabled** by default alongside `SMCLightSensor.kext`)
- `SSDT-SBUS-MCHC.aml` — SMBus compatibility on `\_SB.PCI0.D01E`

#### Drivers (`EFI/OC/Drivers/`)
- `OpenRuntime.efi`
- `HfsPlus.efi`
- `OpenCanopy.efi` (graphical boot picker with `Acidanthera\GoldenGate` theme; `Chardonnay` and `Syrah` are also included in `Resources/Image/Acidanthera/`)
- `ResetNvramEntry.efi`
- `ToggleSipEntry.efi`
- `FirmwareSettingsEntry.efi`

#### Kexts (`EFI/OC/Kexts/`)
1. `Lilu.kext` (`1.7.2`)
2. `AMFIPass.kext` (`1.4.1`)
3. `AirportRTW.kext` (`2.3.3` Sequoia build)
4. `VirtualSMC.kext` (`1.3.8`)
5. `SMCBatteryManager.kext`
6. `SMCLightSensor.kext` *(disabled by default)*
7. `SMCRadeonSensors.kext` (`2.4.0`)
8. `ECEnabler.kext` (`1.0.6`)
9. `ForgedInvariant.kext` (`1.5.0`)
10. `NootedRed.kext` (`0.9.0` `RELEASE` nightly, commit `9ff85a6` — do **not** add `WhateverGreen.kext`)
11. `AppleALC.kext` (`1.9.8`)
12. `NVMeFix.kext` (`1.1.3`)
13. `RestrictEvents.kext` (`1.1.6`)
14. `BrightnessKeys.kext` (`1.0.3`)
15. `USBToolBox.kext` (`1.2.0`) + `UTBDefault.kext`
<<<<<<< HEAD
16. `VoodooPS2Controller.kext` (`2.3.7` — only `VoodooPS2Keyboard.kext` enabled)
17. `VoodooI2C.kext` (`2.9.1` — `VoodooGPIO`, `VoodooI2CServices`, `VoodooInput`) + `VoodooI2CHID.kext`
=======
16. `RealtekBluetoothFirmware.kext` (`1.0.0`, patched for `0BDA:C822`) + `BlueToolFixup.kext` (`2.7.2`) *(experimental, disabled by default)*
17. `VoodooPS2Controller.kext` (`2.3.7` — only `VoodooPS2Keyboard.kext` enabled)
18. `VoodooI2C.kext` (`2.9.1` — `VoodooGPIO`, `VoodooI2CServices`, `VoodooInput`) + `VoodooI2CHID.kext`
>>>>>>> 8f8e95a (docs: update README with macOS Sequoia 15.8.3 verification and NootedRed 0.9.0 notes)

### BIOS Prerequisites
- **Secure Boot:** Disabled
- **Fast Boot:** Disabled
- **UMA Frame Buffer Size (VRAM):** Set to **2 GB** (minimum 512 MB–1 GB; 2 GB verified working on 16 GB RAM)
- **Above 4G Decoding:** Not exposed in stock AMI BIOS `10.01`, so `npci=0x2000` is active in `boot-args`. *(If you unlock and enable Above 4G Decoding via Smokeless-UMAF, remove `npci=0x2000`.)*

### Setup, Boot & Post-Install Instructions
1. **Fresh macOS Recovery / Installer:**
   - During the initial macOS Recovery/Installer boot, add `-NRedOff` to `NVRAM -> Add -> 7C436110-AB2A-4BBB-A880-FE41995C9F82 -> boot-args` to avoid recovery black screens.
   - Once macOS is installed on the internal NVMe SSD, remove `-NRedOff` to restore the default accelerated `boot-args` (`-v npci=0x2000 alcid=15 -NRedDPDelay`).
2. **Troubleshooting Display / Acceleration:**
   - If you ever need temporary desktop access without 3D acceleration, add `-NRedNoAccel` to `boot-args` (keeps `X6000FB` display output active without `AMDRadeonX5000`).
   - Do **not** use `NootedRed v0.8.10` on Sequoia `15.8.x` — it triggers `AMDRadeonAccelerator` `0xe00002bc` / `Display Pipe transaction submission failed` black screens right after PIN login; `v0.9.0` (`RELEASE`) resolves this.
   - Always run **Reset NVRAM** (press `Space` in OpenCore picker if auxiliary entries are hidden) after updating kexts or `config.plist`.
3. **Boot Speed & Silent Boot:**
   - OpenCore is configured for fast booting (`Misc -> Debug -> Target = 0`, `AppleDebug = False`, `Misc -> Boot -> Timeout = 2`).
   - Once everything is verified stable, you may remove `-v` from `boot-args` for a clean Apple logo boot.
4. **Booting Without USB (Internal SSD):**
   - Mount your internal NVMe SSD's EFI partition and copy the `EFI` folder (`EFI/BOOT` and `EFI/OC`) from the USB drive into it.
5. **USB Mapping & Audio:**
   - Replace `UTBDefault.kext` with a custom `UTBMap.kext` generated via `USBToolBox` for `XHC0` / `XHC1`.
   - Audio defaults to `alcid=15` for Senary CX8070; try `alcid=21` if outputs/mic need adjustment.
   - Wi-Fi fallback options: [`flany-dev/RealtekRTL8822C`](https://github.com/flany-dev/RealtekRTL8822C) or a native `Realtek RTL8153` USB-to-Ethernet adapter.
6. **Dual-Boot Clock Sync (Windows + macOS):**
   - macOS stores UTC in the hardware RTC, while Windows defaults to local time (causing an 8-hour shift in `UTC+8`).
   - Open **Command Prompt (Run as Administrator)** in Windows and run:
     ```cmd
     reg add "HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD /d 1 /f
     net start w32time
     w32tm /resync /force
     ```
   - Reboot once; Windows and macOS will now stay synchronized.

---

<a id="bahasa-indonesia"></a>
## Bahasa Indonesia

Konfigurasi EFI OpenCore `1.0.8` yang disesuaikan khusus untuk laptop **ADVAN 1405** (`SU APN21S-140P6-CS`), terverifikasi berhasil boot **macOS Sequoia 15.8.3 (`24H241`)** dengan akselerasi GPU Vega 8 penuh.

> [!WARNING]
> **Sebelum push ke repo publik atau pemakaian harian:** Buat ulang `SystemSerialNumber`, `MLB`, `SystemUUID`, dan `ROM` milik Anda sendiri pada `PlatformInfo -> Generic` menggunakan `GenSMBIOS` atau `macserial` (`MacBookPro16,3`).
> Selalu simpan cadangan EFI USB yang sudah berjalan sebelum mengubah konfigurasi.

### Spesifikasi Hardware

| Komponen | Model / ID | Status / Catatan |
| :--- | :--- | :--- |
| **Laptop / Board** | ADVAN 1405 (`SU APN21S-140P6-CS`, AMI BIOS `10.01`) | SMBIOS: `MacBookPro16,3` |
| **CPU** | AMD Ryzen 5 3500U (4C/8T, Zen+ / Picasso) | Patch `AMD_Vanilla` (4 core fisik, `Shaneee / Zormeister` Fix PAT `15.0+`) + `ForgedInvariant` |
| **iGPU** | AMD Radeon Vega Mobile (`1002:15D8`, Rev `0x71`) | **Aktif** dengan `NootedRed.kext` `0.9.0` (`RELEASE`) + VRAM BIOS **2 GB** + `npci=0x2000` |
| **Layar** | 1920×1200 @ 60Hz eDP (`INX0038` / `F140J50-401`) | **Aktif** dengan `SSDT-PNLF.aml` (`_UID = 17`) + `-NRedDPDelay` + `BrightnessKeys.kext` |
| **Audio** | AMD HD Audio (`1022:15E3`) / Senary CX8070 (`14F1:1F87`) | `AppleALC.kext` (`alcid=15`, alternatif `21`) |
| **NVMe SSD** | HighRel 256 GB (`1E4B:1202` Maxio MAP1202) | `NVMeFix.kext` |
| **Keyboard** | Standard PS/2 (`ACPI\MSFT0001`) | `VoodooPS2Controller.kext` (hanya plugin keyboard aktif) |
| **Touchpad** | I2C HID (`ACPI\PNP0C50` pada `AMDI0010` / `AMDI0030`) | `VoodooI2C.kext` + `VoodooI2CHID.kext` + `SSDT-XOSI.aml` |
| **Wi-Fi** | Realtek RTL8822CE (`10EC:C822`) | Eksperimental: `AirportRTW.kext` + `AMFIPass.kext` |
<<<<<<< HEAD
| **Bluetooth** | Realtek Bluetooth (`0BDA:C822`) | Tidak didukung di macOS |
=======
| **Bluetooth** | Realtek Bluetooth (`0BDA:C822`) | Eksperimental (**nonaktif** secara default): `RealtekBluetoothFirmware.kext` + `BlueToolFixup.kext` |
>>>>>>> 8f8e95a (docs: update README with macOS Sequoia 15.8.3 verification and NootedRed 0.9.0 notes)
| **USB** | AMD xHCI `1022:15E0` (`XHC0`) & `1022:15E1` (`XHC1`) | `USBToolBox.kext` + `UTBDefault.kext` (ganti dengan `UTBMap.kext`) |

### Isi EFI (`Move This File to USB Drive/EFI/OC`)

#### ACPI (`EFI/OC/ACPI/`)
Dihasilkan langsung dari `DSDT` asli mesin ini:
- `SSDT-EC.aml` — Companion EC laptop (tetap menjaga `\_SB.PCI0.SBRG.EC0` bawaan)
- `SSDT-USBX.aml` — Properti daya port USB
- `SSDT-XOSI.aml` — Override `_OSI` hingga Windows 10 (mengaktifkan `\_SB.GPIO` & `\_SB.I2CD` untuk touchpad I2C)
- `SSDT-HPET.aml` — Mengatasi konflik IRQ `HPET` / `PIC` / `TMR` / `RTC0` (berpasangan dengan patch ACPI di `config.plist`)
- `SSDT-PNLF.aml` — Kontrol kecerahan layar (`_UID = 17` / `0x11` untuk kompatibilitas panel eDP internal)
- `SSDT-ALS0.aml` — Sensor cahaya virtual (**nonaktif** secara default bersama `SMCLightSensor.kext`)
- `SSDT-SBUS-MCHC.aml` — Kompatibilitas SMBus pada `\_SB.PCI0.D01E`

#### Drivers (`EFI/OC/Drivers/`)
- `OpenRuntime.efi`
- `HfsPlus.efi`
- `OpenCanopy.efi` (menu boot grafis dengan tema `Acidanthera\GoldenGate`; tema `Chardonnay` dan `Syrah` juga tersedia di `Resources/Image/Acidanthera/`)
- `ResetNvramEntry.efi`
- `ToggleSipEntry.efi`
- `FirmwareSettingsEntry.efi`

#### Kexts (`EFI/OC/Kexts/`)
1. `Lilu.kext` (`1.7.2`)
2. `AMFIPass.kext` (`1.4.1`)
3. `AirportRTW.kext` (`2.3.3` versi Sequoia)
4. `VirtualSMC.kext` (`1.3.8`)
5. `SMCBatteryManager.kext`
6. `SMCLightSensor.kext` *(nonaktif secara default)*
7. `SMCRadeonSensors.kext` (`2.4.0`)
8. `ECEnabler.kext` (`1.0.6`)
9. `ForgedInvariant.kext` (`1.5.0`)
10. `NootedRed.kext` (`0.9.0` nightly `RELEASE`, commit `9ff85a6` — **jangan** pasang `WhateverGreen.kext`)
11. `AppleALC.kext` (`1.9.8`)
12. `NVMeFix.kext` (`1.1.3`)
13. `RestrictEvents.kext` (`1.1.6`)
14. `BrightnessKeys.kext` (`1.0.3`)
15. `USBToolBox.kext` (`1.2.0`) + `UTBDefault.kext`
<<<<<<< HEAD
16. `VoodooPS2Controller.kext` (`2.3.7` — hanya `VoodooPS2Keyboard.kext` aktif)
17. `VoodooI2C.kext` (`2.9.1` — `VoodooGPIO`, `VoodooI2CServices`, `VoodooInput`) + `VoodooI2CHID.kext`
=======
16. `RealtekBluetoothFirmware.kext` (`1.0.0`, dipatch untuk `0BDA:C822`) + `BlueToolFixup.kext` (`2.7.2`) *(eksperimental, nonaktif secara default)*
17. `VoodooPS2Controller.kext` (`2.3.7` — hanya `VoodooPS2Keyboard.kext` aktif)
18. `VoodooI2C.kext` (`2.9.1` — `VoodooGPIO`, `VoodooI2CServices`, `VoodooInput`) + `VoodooI2CHID.kext`
>>>>>>> 8f8e95a (docs: update README with macOS Sequoia 15.8.3 verification and NootedRed 0.9.0 notes)

### Prasyarat BIOS
- **Secure Boot:** Disabled
- **Fast Boot:** Disabled
- **UMA Frame Buffer Size (VRAM):** Set ke **2 GB** (minimal 512 MB–1 GB; **2 GB** terverifikasi stabil pada RAM 16 GB)
- **Above 4G Decoding:** Menu tersembunyi di BIOS bawaan AMI `10.01`, sehingga `npci=0x2000` dipertahankan di `boot-args`. *(Jika Anda mengaktifkan Above 4G Decoding lewat Smokeless-UMAF, hapus `npci=0x2000`.)*

### Panduan Instalasi, Boot & Pasca-Instalasi
1. **Boot Recovery / Installer Awal:**
   - Saat proses instalasi awal lewat macOS Recovery/Installer, tambahkan `-NRedOff` sementara di `NVRAM -> Add -> 7C436110-AB2A-4BBB-A880-FE41995C9F82 -> boot-args` agar tidak black screen di layar installer.
   - Setelah macOS terpasang di NVMe SSD, hapus `-NRedOff` agar kembali ke `boot-args` akselerasi penuh (`-v npci=0x2000 alcid=15 -NRedDPDelay`).
2. **Troubleshooting Display / Akselerasi:**
   - Jika suatu saat butuh masuk desktop tanpa akselerasi 3D, tambahkan `-NRedNoAccel` sementara (framebuffer `X6000FB` tetap aktif tanpa `AMDRadeonX5000`).
   - **Jangan** memakai `NootedRed v0.8.10` di Sequoia `15.8.x` — versi lama memicu error `AMDRadeonAccelerator` `0xe00002bc` / `Display Pipe transaction submission failed` yang menyebabkan layar hitam setelah login PIN; versi `v0.9.0` (`RELEASE`) mengatasi masalah ini.
   - Selalu pilih **Reset NVRAM** (tekan **Spasi** di OpenCore picker jika opsi tersembunyi) setiap selesai mengubah kext atau `config.plist`.
3. **Mempercepat Booting OpenCore:**
   - Konfigurasi saat ini sudah diset untuk boot cepat (`Misc -> Debug -> Target = 0`, `AppleDebug = False`, `Misc -> Boot -> Timeout = 2`).
   - Jika semua sudah dirasa stabil, `-v` pada `boot-args` boleh dihapus agar langsung tampil logo Apple saat boot.
4. **Boot Tanpa USB (EFI di SSD Internal):**
   - Mount partisi EFI SSD NVMe internal lalu salin folder `EFI` (`EFI/BOOT` dan `EFI/OC`) dari USB ke partisi EFI SSD tersebut.
5. **USB Mapping & Audio:**
   - Ganti `UTBDefault.kext` dengan `UTBMap.kext` hasil mapping port fisik (`XHC0` / `XHC1`) menggunakan `USBToolBox`.
   - Audio default memakai `alcid=15` untuk Senary CX8070; coba `alcid=21` jika output/mic belum sesuai.
   - Alternatif Wi-Fi / Internet jika `AirportRTW.kext` tidak stabil: [`flany-dev/RealtekRTL8822C`](https://github.com/flany-dev/RealtekRTL8822C) atau adapter USB-to-Ethernet `Realtek RTL8153` yang didukung native.
6. **Sinkronisasi Jam Dual-Boot (Windows + macOS):**
   - macOS menyimpan jam BIOS (RTC) dalam format UTC, sedangkan Windows secara bawaan memakai waktu lokal (menyebabkan selisih 8 jam di zona `UTC+8`).
   - Buka **Command Prompt (Run as Administrator)** di Windows lalu jalankan:
     ```cmd
     reg add "HKLM\SYSTEM\CurrentControlSet\Control\TimeZoneInformation" /v RealTimeIsUniversal /t REG_DWORD /d 1 /f
     net start w32time
     w32tm /resync /force
     ```
   - Restart laptop satu kali; jam di Windows dan macOS akan selalu sinkron.

---

## Credits
- [Acidanthera](https://github.com/acidanthera) (`OpenCorePkg`, `Lilu`, `VirtualSMC`, `AppleALC`, `NVMeFix`, `RestrictEvents`, `BrightnessKeys`, `VoodooPS2`, `OcBinaryData`)
- [ChefKissInc](https://github.com/ChefKissInc) (`NootedRed`, `ForgedInvariant`, `SMCRadeonSensors`)
- [AMD-OSX](https://github.com/AMD-OSX/AMD_Vanilla) (`AMD_Vanilla` kernel patches)
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C)
- [USBToolBox](https://github.com/USBToolBox)
- [corpnewt](https://github.com/corpnewt/SSDTTime) (`SSDTTime`)
- [souissiak1-maker](https://github.com/souissiak1-maker/AirportRTW) (`AirportRTW`) & [kaoskinkae](https://github.com/kaoskinkae/AMFIPass) (`AMFIPass`)
