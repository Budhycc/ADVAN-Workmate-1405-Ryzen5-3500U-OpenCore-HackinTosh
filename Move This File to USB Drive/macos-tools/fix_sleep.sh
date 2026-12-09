#!/bin/bash
# Optimasi pengaturan power management (pmset) macOS agar laptop langsung masuk
# S3 sleep tanpa tertahan di DarkWake (hibernatemode / standby / tcpkeepalive /
# powernap / proximitywake), sehingga kipas tidak tetap berputar saat sleep.
#
# Cara pakai di Terminal macOS:
#   bash "Move This File to USB Drive/macos-tools/fix_sleep.sh"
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
        run_as_root pmset -a hibernatemode 3 standby 1 tcpkeepalive 1 powernap 0
        run_as_root pmset -b proximitywake 0
        run_as_root pmset -c proximitywake 1 sleep 0
        show_status
        echo ""
        echo "SELESAI: Pengaturan pmset dikembalikan ke default."
        exit 0
        ;;
    --ac-autosleep|"")
        echo "=== Menerapkan fix sleep macOS (pmset) ==="
        run_as_root pmset -a hibernatemode 0 standby 0 autopoweroff 0 tcpkeepalive 0 powernap 0 proximitywake 0
        if [ "${1:-}" = "--ac-autosleep" ]; then
            run_as_root pmset -c sleep 10
            echo "Auto-sleep saat AC aktif (10 menit)."
        fi
        show_status
        echo ""
        echo "SELESAI: Pengaturan sleep berhasil diterapkan."
        exit 0
        ;;
    *)
        echo "Opsi tidak dikenal: $1"
        echo "Gunakan: [--ac-autosleep | --status | --restore]"
        exit 1
        ;;
esac
