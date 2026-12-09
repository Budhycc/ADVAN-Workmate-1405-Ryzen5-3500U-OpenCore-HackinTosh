#!/bin/bash
# Fix LinkQuality (-2) pada AirportRTW.kext agar Apple Push Service (apsd),
# iMessage, FaceTime, Find My, dan iCloud Push bisa terhubung melalui Wi-Fi (en0).
#
# Penyebab:
#   AirportRTW.kext tidak melaporkan LinkQuality ke SystemConfiguration sehingga
#   State:/Network/Interface/en0/LinkQuality tertahan di -2 (off). Akibatnya
#   apsd menolak koneksi push dan iMessage macet (spinning) saat aktivasi.
#
# Cara pakai di Terminal macOS:
#   bash "Move This File to USB Drive/macos-tools/fix_wifi_lqm.sh"
#   bash "Move This File to USB Drive/macos-tools/fix_wifi_lqm.sh" --once
#   bash "Move This File to USB Drive/macos-tools/fix_wifi_lqm.sh" --uninstall

set -e

IFACE="en0"
HELPER_PATH="/usr/local/libexec/fix-wifi-lqm.sh"
PLIST_PATH="/Library/LaunchDaemons/com.advan.fix-wifi-lqm.plist"

run_as_root() {
    if [ "$(id -u)" -eq 0 ]; then
        "$@"
    else
        sudo "$@"
    fi
}

apply_lqm_now() {
    if /sbin/ifconfig "$IFACE" 2>/dev/null | grep -q "inet "; then
        run_as_root /usr/sbin/scutil >/dev/null <<EOF
d.init
d.add LinkQuality # 100
set State:/Network/Interface/${IFACE}/LinkQuality
EOF
        echo "LinkQuality pada ${IFACE} diset ke 100."
    else
        echo "PERINGATAN: ${IFACE} belum memiliki alamat IPv4 (pastikan Wi-Fi terhubung)."
    fi
}

case "${1:-}" in
    --uninstall)
        echo "=== Menghapus LaunchDaemon fix-wifi-lqm ==="
        run_as_root launchctl bootout system "$PLIST_PATH" 2>/dev/null || true
        run_as_root rm -f "$PLIST_PATH" "$HELPER_PATH"
        echo "SELESAI: LaunchDaemon dan helper berhasil dihapus."
        exit 0
        ;;
    --once)
        echo "=== Fix Wi-Fi LinkQuality (sekali jalan) ==="
        apply_lqm_now
        run_as_root killall apsd 2>/dev/null || true
        sleep 3
        echo ""
        echo "Status LinkQuality saat ini:"
        printf "show State:/Network/Interface/%s/LinkQuality\n" "$IFACE" | /usr/sbin/scutil
        echo ""
        echo "Status APNs production:"
        /System/Library/PrivateFrameworks/ApplePushService.framework/apsctl status 2>/dev/null | grep -A 12 "connection environment:.*production" || true
        exit 0
        ;;
esac

echo "=== Fix Wi-Fi LinkQuality (AirportRTW -> apsd / iMessage) ==="

run_as_root mkdir -p /usr/local/libexec

TMP_HELPER=$(mktemp)
cat >"$TMP_HELPER" <<'HELPER_EOF'
#!/bin/bash
IFACE="en0"
if /sbin/ifconfig "$IFACE" 2>/dev/null | /usr/bin/grep -q "inet "; then
    CUR=$(printf "show State:/Network/Interface/%s/LinkQuality\n" "$IFACE" | /usr/sbin/scutil 2>/dev/null | /usr/bin/awk '/LinkQuality/ {print $3}')
    if [ -z "$CUR" ] || [ "$CUR" -lt 11 ] 2>/dev/null; then
        /usr/sbin/scutil >/dev/null 2>&1 <<EOF
d.init
d.add LinkQuality # 100
set State:/Network/Interface/${IFACE}/LinkQuality
EOF
    fi
fi
HELPER_EOF

run_as_root cp "$TMP_HELPER" "$HELPER_PATH"
rm -f "$TMP_HELPER"
run_as_root chmod 755 "$HELPER_PATH"
run_as_root chown root:wheel "$HELPER_PATH"

TMP_PLIST=$(mktemp)
cat >"$TMP_PLIST" <<PLIST_EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.advan.fix-wifi-lqm</string>
    <key>ProgramArguments</key>
    <array>
        <string>${HELPER_PATH}</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>StartInterval</key>
    <integer>15</integer>
</dict>
</plist>
PLIST_EOF

run_as_root cp "$TMP_PLIST" "$PLIST_PATH"
rm -f "$TMP_PLIST"
run_as_root chmod 644 "$PLIST_PATH"
run_as_root chown root:wheel "$PLIST_PATH"

run_as_root launchctl bootout system "$PLIST_PATH" 2>/dev/null || true
run_as_root launchctl bootstrap system "$PLIST_PATH"
apply_lqm_now

echo "Merestart Apple Push Service (apsd) dan identityservicesd ..."
run_as_root killall apsd 2>/dev/null || true
killall identityservicesd imagent 2>/dev/null || true
sleep 4

echo ""
echo "Status LinkQuality saat ini:"
printf "show State:/Network/Interface/%s/LinkQuality\n" "$IFACE" | /usr/sbin/scutil
echo ""
echo "Status APNs production:"
/System/Library/PrivateFrameworks/ApplePushService.framework/apsctl status 2>/dev/null | grep -A 12 "connection environment:.*production" || true
echo ""
echo "SELESAI. Tutup (Cmd+Q) lalu buka kembali Messages / iMessage."
