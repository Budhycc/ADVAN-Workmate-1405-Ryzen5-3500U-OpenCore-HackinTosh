#!/bin/bash
# Nonaktifkan Metal Transfer Session CoreMedia (fix GPU hang VTMTSComputeFunction / Wallpaper / Memoji),
# aktifkan Reduce Transparency & Reduce Motion, matikan Screen Saver,
# serta reset cache Wallpaper yang memicu crash loop.
#
# Cara pakai di Desktop macOS (Terminal):
#   bash <drag file ini ke Terminal>
# Cara pakai di Recovery Mode (Utilities > Terminal):
#   bash /Volumes/*/macos-tools/fix_gpu_freeze.sh

set -e

run_as_root() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    else
        sudo "$@"
    fi
}

apply_user_prefs() {
    local run_as="$1"
    if [ -n "$run_as" ] && [ "$run_as" != "root" ] && [ "$(id -un)" != "$run_as" ]; then
        sudo -u "$run_as" defaults write com.apple.universalaccess reduceTransparency -bool true 2>/dev/null || true
        sudo -u "$run_as" defaults write com.apple.universalaccess reduceMotion -bool true 2>/dev/null || true
        sudo -u "$run_as" defaults -currentHost write com.apple.screensaver idleTime -int 0 2>/dev/null || true
    else
        defaults write com.apple.universalaccess reduceTransparency -bool true 2>/dev/null || true
        defaults write com.apple.universalaccess reduceMotion -bool true 2>/dev/null || true
        defaults -currentHost write com.apple.screensaver idleTime -int 0 2>/dev/null || true
    fi
}

echo "=== Fix GPU Freeze NootedRed (CoreMedia Metal Transfer Session) ==="

if ls /Users/*/Library/Preferences >/dev/null 2>&1; then
    echo "Mode terdeteksi: Desktop macOS"
    echo "Menonaktifkan allowMetalTransferSession di /Library/Preferences/com.apple.coremedia ..."
    run_as_root defaults write /Library/Preferences/com.apple.coremedia allowMetalTransferSession -bool NO
    run_as_root chmod 644 /Library/Preferences/com.apple.coremedia.plist

    TARGET_USER="${SUDO_USER:-$USER}"
    UHOME=$(eval echo "~$TARGET_USER")
    echo "Mengaktifkan Reduce Transparency, Reduce Motion, dan menonaktifkan Screen Saver untuk user: $TARGET_USER"
    apply_user_prefs "$TARGET_USER"

    if [ -d "$UHOME/Library/Application Support/com.apple.wallpaper/Store" ]; then
        killall -9 WallpaperAgent 2>/dev/null || true
        mv "$UHOME/Library/Application Support/com.apple.wallpaper/Store" "$UHOME/Library/Application Support/com.apple.wallpaper/Store.bak_$(date +%Y%m%d_%H%M%S)"
        killall Dock 2>/dev/null || true
        echo "Cache wallpaper di-reset (backup: Store.bak_...)."
    fi

    echo ""
    echo "Verifikasi allowMetalTransferSession (0 = NO):"
    defaults read /Library/Preferences/com.apple.coremedia allowMetalTransferSession || true
    echo ""
    echo "SELESAI. Jika sebelumnya memakai '-NRedOff', lepas kembali dari config.plist lalu Restart macOS."
else
    echo "Mode terdeteksi: Recovery Mode"
    TARGET_VOL=""

    if [ -n "$1" ] && [ -d "/Volumes/$1/Library/Preferences" ] && [ -w "/Volumes/$1/Library/Preferences" ]; then
        TARGET_VOL="/Volumes/$1"
    else
        for vol in /Volumes/*; do
            case "$(basename "$vol")" in
                "Preboot"|"Recovery"|"VM"|"Update"|"Image Volume") continue ;;
            esac
            if [ -d "$vol/Users" ] && [ -d "$vol/Library/Preferences" ] && [ -w "$vol/Library/Preferences" ]; then
                TARGET_VOL="$vol"
                break
            fi
        done
    fi

    if [ -z "$TARGET_VOL" ]; then
        echo "GAGAL: Volume macOS yang writable tidak ditemukan otomatis."
        echo "Daftar /Volumes saat ini:"
        ls -1 /Volumes
        echo ""
        echo "Jika partisi macOS terkunci FileVault, buka Disk Utility di Recovery -> Mount/Unlock volume Data dulu."
        echo "Atau jalankan ulang dengan menyebut nama volume:"
        echo '  bash /Volumes/*/macos-tools/fix_gpu_freeze.sh "Macintosh HD - Data"'
        exit 1
    fi

    echo "Target volume ditemukan: $TARGET_VOL"
    defaults write "$TARGET_VOL/Library/Preferences/com.apple.coremedia" allowMetalTransferSession -bool NO
    chmod 644 "$TARGET_VOL/Library/Preferences/com.apple.coremedia.plist"

    for udir in "$TARGET_VOL"/Users/*; do
        [ -d "$udir/Library/Preferences" ] || continue
        case "$(basename "$udir")" in
            "Shared"|"Guest") continue ;;
        esac
        echo "Memperbarui preferensi & mereset wallpaper untuk user: $(basename "$udir")"
        defaults write "$udir/Library/Preferences/com.apple.universalaccess" reduceTransparency -bool true 2>/dev/null || true
        defaults write "$udir/Library/Preferences/com.apple.universalaccess" reduceMotion -bool true 2>/dev/null || true
        if [ -d "$udir/Library/Application Support/com.apple.wallpaper/Store" ]; then
            mv "$udir/Library/Application Support/com.apple.wallpaper/Store" "$udir/Library/Application Support/com.apple.wallpaper/Store.bak_$(date +%Y%m%d_%H%M%S)"
            echo "  -> Wallpaper Store dipindah ke Store.bak_..."
        fi
    done

    echo "Verifikasi allowMetalTransferSession (0 = NO):"
    defaults read "$TARGET_VOL/Library/Preferences/com.apple.coremedia" allowMetalTransferSession || true
    echo ""
    echo "SELESAI. Silakan Restart macOS."
fi
