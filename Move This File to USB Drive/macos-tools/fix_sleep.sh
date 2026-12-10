#!/bin/bash
# Konfigurasi power management (pmset) macOS untuk laptop AMD Ryzen / NootedRed:
# Mode default (--display-only) menonaktifkan auto system sleep (S3) dan memakai
# Display Sleep saja agar tidak memicu bug wake S3 (kipas berputar / keyboard
# macet / slider brightness eDP terkunci).
#
# Cara pakai di Terminal macOS:
#   bash "Move This File to USB Drive/macos-tools/fix_sleep.sh"
#   bash "Move This File to USB Drive/macos-tools/fix_sleep.sh" --disable-all-sleep
#   bash "Move This File to USB Drive/macos-tools/fix_sleep.sh" --ac-autosleep
#   bash "Move This File to USB Drive/macos-tools/fix_sleep.sh" --status
#   bash "Move This File to USB Drive/macos-tools/fix_sleep.sh" --restore

set -e

run_as_root() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    else
        sudo "$@"
    fi
}

show_status() {
    echo ""
    echo "Status pmset saat ini:"
    pmset -g custom
}

case "${1:-}" in
    --status)
        show_status
        exit 0
        ;;
    --restore)
        echo "=== Mengembalikan pengaturan pmset ke default macOS ==="
        run_as_root pmset -a disablesleep 0 hibernatemode 3 standby 1 tcpkeepalive 1 powernap 0
        run_as_root pmset -b proximitywake 0 sleep 1 displaysleep 2
        run_as_root pmset -c proximitywake 1 sleep 0 displaysleep 10
        show_status
        echo ""
        echo "SELESAI: Pengaturan pmset dikembalikan ke default."
        exit 0
        ;;
    --ac-autosleep)
        echo "=== Menerapkan mode S3 autosleep macOS (eksperimental) ==="
        run_as_root pmset -a disablesleep 0 hibernatemode 0 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0 proximitywake 0
        run_as_root pmset -b sleep 1 -c sleep 10
        show_status
        echo ""
        echo "SELESAI: Pengaturan S3 autosleep diterapkan."
        exit 0
        ;;
    --disable-all-sleep)
        echo "=== Mengaktifkan Display Sleep saja + memblokir semua system sleep ==="
        run_as_root pmset -a disablesleep 1 sleep 0 hibernatemode 0 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0 proximitywake 0
        run_as_root pmset -b displaysleep 2 -c displaysleep 10
        show_status
        echo ""
        echo "SELESAI: Semua system sleep (termasuk tutup layar) diblokir; gunakan Lock Screen / Shut Down sebelum masuk tas."
        exit 0
        ;;
    --display-only|"")
        echo "=== Mengaktifkan mode Display Sleep saja (nonaktifkan idle system sleep) ==="
        run_as_root pmset -a disablesleep 0 sleep 0 hibernatemode 0 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0 proximitywake 0
        run_as_root pmset -b displaysleep 2 -c displaysleep 10
        show_status
        echo ""
        echo "SELESAI: Idle system sleep dimatikan; layar otomatis mati (2 mnt baterai / 10 mnt AC)."
        exit 0
        ;;
    *)
        echo "Opsi tidak dikenal: $1"
        echo "Gunakan: [--display-only | --disable-all-sleep | --ac-autosleep | --status | --restore]"
        exit 1
        ;;
esac
