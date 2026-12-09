#!/bin/bash
# Kumpulkan log GPU / WindowServer ke folder USB tempat script ini berada.
# Jalankan:  sudo bash <drag file ini ke Terminal>
HERE="$(cd "$(dirname "$0")" && pwd)"
DEST="$HERE/maclogs_$(date +%Y%m%d_%H%M%S)"
UHOME=$(eval echo "~${SUDO_USER:-$USER}")
mkdir -p "$DEST/diag_system" "$DEST/diag_user"
echo "Menyimpan log ke: $DEST"
sw_vers > "$DEST/sw_vers.txt" 2>&1
nvram boot-args > "$DEST/nvram_bootargs.txt" 2>&1
kextstat 2>/dev/null | grep -v com.apple > "$DEST/kext_thirdparty.txt"
system_profiler SPDisplaysDataType > "$DEST/displays.txt" 2>&1
ioreg -lw0 > "$DEST/ioreg.txt" 2>&1
find /Library/Logs/DiagnosticReports -maxdepth 2 -type f -mtime -2 -exec cp {} "$DEST/diag_system/" \; 2>/dev/null
find "$UHOME/Library/Logs/DiagnosticReports" -maxdepth 2 -type f -mtime -2 -exec cp {} "$DEST/diag_user/" \; 2>/dev/null
echo "Mengambil unified log (bisa 1-3 menit)..."
log show --last 12h --style compact --predicate 'process == "WindowServer" OR process == "loginwindow" OR process == "Dock" OR process == "WallpaperAgent"' > "$DEST/log_windowserver.txt" 2>&1
log show --last 12h --style compact --predicate 'process == "kernel" AND (eventMessage CONTAINS[c] "AMD" OR eventMessage CONTAINS[c] "NRed" OR eventMessage CONTAINS[c] "gpu" OR eventMessage CONTAINS[c] "Radeon")' > "$DEST/log_kernel_gpu.txt" 2>&1
sync
echo "SELESAI. Folder: $DEST"