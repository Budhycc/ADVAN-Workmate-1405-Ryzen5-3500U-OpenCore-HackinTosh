# ADVAN 1405 (Ryzen 5 3500U) — OpenCore EFI

[English](#english) | [Bahasa Indonesia](#bahasa-indonesia)

---

<a id="english"></a>
## English

OpenCore `1.0.8` EFI configuration tailored for **ADVAN 1405** (`SU APN21S-140P6-CS`), targeting **macOS Sequoia 15.x**.

> [!WARNING]
> **Before pushing or booting:** Regenerate your own `SystemSerialNumber`, `MLB`, `SystemUUID`, and `ROM` under `PlatformInfo -> Generic` using `GenSMBIOS` or `macserial`.
> Keep a known-working USB EFI backup before making changes.

### Hardware Specifications

| Component | Model / ID | Status / Notes |
| :--- | :--- | :--- |
| **Laptop / Board** | ADVAN 1405 (`SU APN21S-140P6-CS`, AMI BIOS `10.01`) | SMBIOS: `MacBookPro16,2` |
| **CPU** | AMD Ryzen 5 3500U (4C/8T, Zen+ / Picasso) | `AMD_Vanilla` patches (4 cores) + `ForgedInvariant` |
| **iGPU** | AMD Radeon Vega Mobile (`1002:15D8`) | `NootedRed.kext` (requires >= 512 MB VRAM; 1–2 GB recommended) |
| **Display** | 1920×1200 @ 60Hz eDP | `SSDT-PNLF.aml` (`_UID = 19`) + `BrightnessKeys.kext` |
| **Audio** | AMD HD Audio (`1022:15E3`) / Senary CX8070 (`14F1:1F87`) | `AppleALC.kext` (`alcid=15`, alt `21`) |
| **NVMe SSD** | HighRel 256 GB (`1E4B:1202` Maxio MAP1202) | `NVMeFix.kext` |
| **Keyboard** | Standard PS/2 (`ACPI\MSFT0001`) | `VoodooPS2Controller.kext` (keyboard plugin only) |
| **Touchpad** | I2C HID (`ACPI\PNP0C50` on `AMDI0010` / `AMDI0030`) | `VoodooI2C.kext` + `VoodooI2CHID.kext` + `SSDT-XOSI.aml` |
| **Wi-Fi** | Realtek RTL8822CE (`10EC:C822`) | Experimental: `AirportRTW.kext` + `AMFIPass.kext` |
| **Bluetooth** | Realtek Bluetooth (`0BDA:C822`) | Experimental (`experimental` branch): `RealtekBluetoothFirmware.kext` + `BlueToolFixup.kext` |
| **USB** | AMD xHCI `1022:15E0` (`XHC0`) & `1022:15E1` (`XHC1`) | `USBToolBox.kext` + `UTBDefault.kext` (replace with `UTBMap.kext`) |

### EFI Contents (`Move This File to USB Drive/EFI/OC`)

#### ACPI (`EFI/OC/ACPI/`)
Generated from the machine's native `DSDT`:
- `SSDT-EC.aml` — Laptop EC companion preserving `\_SB.PCI0.SBRG.EC0`
- `SSDT-USBX.aml` — USB power properties
- `SSDT-XOSI.aml` — `_OSI` override through Windows 10 (enables `\_SB.GPIO` & `\_SB.I2CD` for the I2C touchpad)
- `SSDT-HPET.aml` — Resolves `HPET` / `PIC` / `TMR` / `RTC0` IRQ conflicts (paired with ACPI patches in `config.plist`)
- `SSDT-PNLF.aml` — Backlight control (`_UID = 19`)
- `SSDT-ALS0.aml` — Fake Ambient Light Sensor for brightness persistence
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
6. `SMCLightSensor.kext`
7. `SMCRadeonSensors.kext` (`2.4.0`)
8. `ECEnabler.kext` (`1.0.6`)
9. `ForgedInvariant.kext` (`1.5.0`)
10. `NootedRed.kext` (`0.8.10` — do **not** add `WhateverGreen.kext`)
11. `AppleALC.kext` (`1.9.8`)
12. `NVMeFix.kext` (`1.1.3`)
13. `RestrictEvents.kext` (`1.1.6`)
14. `BrightnessKeys.kext` (`1.0.3`)
15. `USBToolBox.kext` (`1.2.0`) + `UTBDefault.kext`
16. `RealtekBluetoothFirmware.kext` (`1.0.0`, patched for `0BDA:C822`) + `BlueToolFixup.kext` (`2.7.2`) — experimental
17. `VoodooPS2Controller.kext` (`2.3.7` — only `VoodooPS2Keyboard.kext` enabled)
18. `VoodooI2C.kext` (`2.9.1` — `VoodooGPIO`, `VoodooI2CServices`, `VoodooInput`) + `VoodooI2CHID.kext`

### BIOS Prerequisites
- **Secure Boot:** Disabled
- **Fast Boot:** Disabled
- **UMA Frame Buffer Size (VRAM):** Set to at least **512 MB** (**1 GB – 2 GB recommended**; use Smokeless-UMAF if hidden in stock BIOS)

### Current Debug / Installer Notes
- **Recovery / Installer Boot:** `boot-args` currently includes `-NRedOff` (`-v keepsyms=1 debug=0x100 npci=0x2000 alcid=15 -NRedOff`) to bypass black screens during macOS Recovery installation. Remove `-NRedOff` after installation completes to enable Vega GPU acceleration (or test `-NRedNoAccel AMDBacklight=0` if troubleshooting eDP output/backlight).
- **Debug Logging:** `Misc -> Debug -> Target` is currently `67` (saves `opencore-*.txt` to the EFI drive). If USB 2.0 flash drive writes stall during boot, change `Target` to `3` (or `0` after setup).
- **USB Mapping:** Replace `UTBDefault.kext` with a custom `UTBMap.kext` generated via `USBToolBox` for your physical ports (`XHC0` / `XHC1`).
- **Audio:** `alcid=15` is set by default for Senary CX8070; try `alcid=21` if needed.
- **Wi-Fi Fallback:** If `AirportRTW.kext` is unstable on Sequoia, alternatives are [`flany-dev/RealtekRTL8822C`](https://github.com/flany-dev/RealtekRTL8822C) or a native `Realtek RTL8153` USB-to-Ethernet adapter.

---

<a id="bahasa-indonesia"></a>
## Bahasa Indonesia

Konfigurasi EFI OpenCore `1.0.8` yang disesuaikan khusus untuk laptop **ADVAN 1405** (`SU APN21S-140P6-CS`), dengan target **macOS Sequoia 15.x**.

> [!WARNING]
> **Sebelum push ke repo publik atau booting:** Buat ulang `SystemSerialNumber`, `MLB`, `SystemUUID`, dan `ROM` milik Anda sendiri pada `PlatformInfo -> Generic` menggunakan `GenSMBIOS` atau `macserial`.
> Selalu simpan cadangan EFI USB yang sudah berjalan sebelum mengubah konfigurasi.

### Spesifikasi Hardware

| Komponen | Model / ID | Status / Catatan |
| :--- | :--- | :--- |
| **Laptop / Board** | ADVAN 1405 (`SU APN21S-140P6-CS`, AMI BIOS `10.01`) | SMBIOS: `MacBookPro16,2` |
| **CPU** | AMD Ryzen 5 3500U (4C/8T, Zen+ / Picasso) | Patch `AMD_Vanilla` (4 core fisik) + `ForgedInvariant` |
| **iGPU** | AMD Radeon Vega Mobile (`1002:15D8`) | `NootedRed.kext` (butuh VRAM >= 512 MB; disarankan 1–2 GB) |
| **Layar** | 1920×1200 @ 60Hz eDP | `SSDT-PNLF.aml` (`_UID = 19`) + `BrightnessKeys.kext` |
| **Audio** | AMD HD Audio (`1022:15E3`) / Senary CX8070 (`14F1:1F87`) | `AppleALC.kext` (`alcid=15`, alternatif `21`) |
| **NVMe SSD** | HighRel 256 GB (`1E4B:1202` Maxio MAP1202) | `NVMeFix.kext` |
| **Keyboard** | Standard PS/2 (`ACPI\MSFT0001`) | `VoodooPS2Controller.kext` (hanya plugin keyboard aktif) |
| **Touchpad** | I2C HID (`ACPI\PNP0C50` pada `AMDI0010` / `AMDI0030`) | `VoodooI2C.kext` + `VoodooI2CHID.kext` + `SSDT-XOSI.aml` |
| **Wi-Fi** | Realtek RTL8822CE (`10EC:C822`) | Eksperimental: `AirportRTW.kext` + `AMFIPass.kext` |
| **Bluetooth** | Realtek Bluetooth (`0BDA:C822`) | Eksperimental (branch `experimental`): `RealtekBluetoothFirmware.kext` + `BlueToolFixup.kext` |
| **USB** | AMD xHCI `1022:15E0` (`XHC0`) & `1022:15E1` (`XHC1`) | `USBToolBox.kext` + `UTBDefault.kext` (ganti dengan `UTBMap.kext`) |

### Isi EFI (`Move This File to USB Drive/EFI/OC`)

#### ACPI (`EFI/OC/ACPI/`)
Dihasilkan langsung dari `DSDT` asli mesin ini:
- `SSDT-EC.aml` — Companion EC laptop (tetap menjaga `\_SB.PCI0.SBRG.EC0` bawaan)
- `SSDT-USBX.aml` — Properti daya port USB
- `SSDT-XOSI.aml` — Override `_OSI` hingga Windows 10 (mengaktifkan `\_SB.GPIO` & `\_SB.I2CD` untuk touchpad I2C)
- `SSDT-HPET.aml` — Mengatasi konflik IRQ `HPET` / `PIC` / `TMR` / `RTC0` (berpasangan dengan patch ACPI di `config.plist`)
- `SSDT-PNLF.aml` — Kontrol kecerahan layar (`_UID = 19`)
- `SSDT-ALS0.aml` — Sensor cahaya virtual untuk persistensi brightness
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
6. `SMCLightSensor.kext`
7. `SMCRadeonSensors.kext` (`2.4.0`)
8. `ECEnabler.kext` (`1.0.6`)
9. `ForgedInvariant.kext` (`1.5.0`)
10. `NootedRed.kext` (`0.8.10` — **jangan** pasang `WhateverGreen.kext`)
11. `AppleALC.kext` (`1.9.8`)
12. `NVMeFix.kext` (`1.1.3`)
13. `RestrictEvents.kext` (`1.1.6`)
14. `BrightnessKeys.kext` (`1.0.3`)
15. `USBToolBox.kext` (`1.2.0`) + `UTBDefault.kext`
16. `RealtekBluetoothFirmware.kext` (`1.0.0`, dipatch untuk `0BDA:C822`) + `BlueToolFixup.kext` (`2.7.2`) — eksperimental
17. `VoodooPS2Controller.kext` (`2.3.7` — hanya `VoodooPS2Keyboard.kext` aktif)
18. `VoodooI2C.kext` (`2.9.1` — `VoodooGPIO`, `VoodooI2CServices`, `VoodooInput`) + `VoodooI2CHID.kext`

### Prasyarat BIOS
- **Secure Boot:** Disabled
- **Fast Boot:** Disabled
- **UMA Frame Buffer Size (VRAM):** Minimal **512 MB** (**disarankan 1 GB – 2 GB**; gunakan Smokeless-UMAF jika menunya tersembunyi di BIOS bawaan)

### Catatan Debug & Instalasi
- **Boot Recovery / Installer:** `boot-args` saat ini menyertakan `-NRedOff` (`-v keepsyms=1 debug=0x100 npci=0x2000 alcid=15 -NRedOff`) untuk menghindari black screen saat instalasi via macOS Recovery. Hapus `-NRedOff` setelah instalasi selesai untuk mengaktifkan akselerasi GPU Vega (atau uji `-NRedNoAccel AMDBacklight=0` saat troubleshooting output/backlight eDP).
- **Logging Debug:** `Misc -> Debug -> Target` saat ini diset `67` (menyimpan `opencore-*.txt` ke partisi EFI). Jika penulisan log membuat flashdisk USB 2.0 lambat/macet saat boot, ubah `Target` ke `3` (atau `0` setelah sistem stabil).
- **USB Mapping:** Ganti `UTBDefault.kext` dengan `UTBMap.kext` hasil mapping port fisik (`XHC0` / `XHC1`) menggunakan `USBToolBox`.
- **Audio:** Default memakai `alcid=15` untuk Senary CX8070; coba `alcid=21` jika output/mic belum sesuai.
- **Alternatif Wi-Fi / Internet:** Jika `AirportRTW.kext` tidak stabil di Sequoia, alternatifnya adalah [`flany-dev/RealtekRTL8822C`](https://github.com/flany-dev/RealtekRTL8822C) atau adapter USB-to-Ethernet berchipset `Realtek RTL8153` yang didukung native.

---

## Credits
- [Acidanthera](https://github.com/acidanthera) (`OpenCorePkg`, `Lilu`, `VirtualSMC`, `AppleALC`, `NVMeFix`, `RestrictEvents`, `BrightnessKeys`, `VoodooPS2`, `OcBinaryData`)
- [ChefKissInc](https://github.com/ChefKissInc) (`NootedRed`, `ForgedInvariant`, `SMCRadeonSensors`)
- [AMD-OSX](https://github.com/AMD-OSX/AMD_Vanilla) (`AMD_Vanilla` kernel patches)
- [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C)
- [USBToolBox](https://github.com/USBToolBox)
- [corpnewt](https://github.com/corpnewt/SSDTTime) (`SSDTTime`)
- [souissiak1-maker](https://github.com/souissiak1-maker/AirportRTW) (`AirportRTW`) & [kaoskinkae](https://github.com/kaoskinkae/AMFIPass) (`AMFIPass`)
