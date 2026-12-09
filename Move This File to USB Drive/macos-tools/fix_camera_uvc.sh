#!/bin/bash
# Tuning parameter UVC kamera internal ADVAN 1405 (Realtek/SunplusIT 0bda:5830)
# agar tidak gelap / kontras rendah di macOS.
#
# Pengaturan default optimal (low-noise):
#   ae_priority=1, power_line_freq=1 (50Hz), backlight_comp=1,
#   brightness=12, contrast=34, gain=4, gamma=122, sharpness=1
#
# Cara pakai:
#   bash "Move This File to USB Drive/macos-tools/fix_camera_uvc.sh"
#   bash "Move This File to USB Drive/macos-tools/fix_camera_uvc.sh" --brighter
#   bash "Move This File to USB Drive/macos-tools/fix_camera_uvc.sh" --reset
#   bash "Move This File to USB Drive/macos-tools/fix_camera_uvc.sh" --install-autostart
#   bash "Move This File to USB Drive/macos-tools/fix_camera_uvc.sh" --uninstall-autostart

set -e

BIN_DIR="$HOME/.local/bin"
BIN_PATH="$BIN_DIR/advan-uvc-tune"
PLIST_PATH="$HOME/Library/LaunchAgents/com.advan.fix-camera-uvc.plist"

build_binary() {
    mkdir -p "$BIN_DIR"
    local src
    src=$(mktemp /tmp/advan_uvc_XXXXXX.c)
    cat >"$src" <<'CEOF'
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <IOKit/IOKitLib.h>
#include <IOKit/IOCFPlugIn.h>
#include <IOKit/usb/IOUSBLib.h>
#include <CoreFoundation/CoreFoundation.h>

#define VID 0x0bda
#define PID 0x5830
#define UVC_SET_CUR 0x01
#define UVC_GET_CUR 0x81
#define UVC_GET_MIN 0x82
#define UVC_GET_MAX 0x83
#define UVC_GET_DEF 0x87

static int uvc_req(IOUSBDeviceInterface **dev, uint8_t req, uint8_t unit, uint8_t cs, uint8_t iface, void *buf, uint16_t len) {
    IOUSBDevRequest r;
    r.bmRequestType = (req == UVC_SET_CUR)
        ? USBmakebmRequestType(kUSBOut, kUSBClass, kUSBInterface)
        : USBmakebmRequestType(kUSBIn, kUSBClass, kUSBInterface);
    r.bRequest = req;
    r.wValue = (uint16_t)(cs << 8);
    r.wIndex = (uint16_t)((unit << 8) | iface);
    r.wLength = len;
    r.pData = buf;
    r.wLenDone = 0;
    return ((*dev)->DeviceRequest(dev, &r) == kIOReturnSuccess) ? (int)r.wLenDone : -1;
}

static int64_t read_val(const uint8_t *b, int len, int is_signed) {
    if (len == 1) return is_signed ? (int8_t)b[0] : (uint8_t)b[0];
    if (len == 2) { uint16_t v = (uint16_t)(b[0] | (b[1] << 8)); return is_signed ? (int16_t)v : v; }
    if (len == 4) { uint32_t v = (uint32_t)(b[0] | (b[1] << 8) | (b[2] << 16) | (b[3] << 24)); return is_signed ? (int32_t)v : v; }
    return 0;
}

static void write_val(uint8_t *b, int len, int64_t val) {
    for (int i = 0; i < len; i++) b[i] = (uint8_t)((val >> (8 * i)) & 0xff);
}

typedef struct { const char *name; uint8_t unit_type; uint8_t cs; uint16_t len; int is_signed; } CtrlDef;
static const CtrlDef CTRLS[] = {
    {"ae_mode",         1, 0x02, 1, 0},
    {"ae_priority",     1, 0x03, 1, 0},
    {"exposure_abs",    1, 0x04, 4, 0},
    {"backlight_comp",  2, 0x01, 2, 0},
    {"brightness",      2, 0x02, 2, 1},
    {"contrast",        2, 0x03, 2, 0},
    {"gain",            2, 0x04, 2, 0},
    {"power_line_freq", 2, 0x05, 1, 0},
    {"hue",             2, 0x06, 2, 1},
    {"saturation",      2, 0x07, 2, 0},
    {"sharpness",       2, 0x08, 2, 0},
    {"gamma",           2, 0x09, 2, 0},
    {"wb_temp",         2, 0x0a, 2, 0},
    {"wb_temp_auto",    2, 0x0b, 1, 0},
};

int main(int argc, char **argv) {
    CFMutableDictionaryRef match = IOServiceMatching(kIOUSBDeviceClassName);
    io_iterator_t iter = 0;
    if (IOServiceGetMatchingServices(kIOMainPortDefault, match, &iter) != KERN_SUCCESS) return 1;
    IOUSBDeviceInterface **dev = NULL;
    io_service_t svc;
    while ((svc = IOIteratorNext(iter))) {
        IOCFPlugInInterface **plug = NULL; SInt32 score = 0;
        if (IOCreatePlugInInterfaceForService(svc, kIOUSBDeviceUserClientTypeID, kIOCFPlugInInterfaceID, &plug, &score) == KERN_SUCCESS && plug) {
            IOUSBDeviceInterface **d = NULL;
            (*plug)->QueryInterface(plug, CFUUIDGetUUIDBytes(kIOUSBDeviceInterfaceID), (LPVOID *)&d);
            (*plug)->Release(plug);
            if (d) {
                UInt16 vid = 0, pid = 0;
                (*d)->GetDeviceVendor(d, &vid); (*d)->GetDeviceProduct(d, &pid);
                if (vid == VID && pid == PID) { dev = d; IOObjectRelease(svc); break; }
                (*d)->Release(d);
            }
        }
        IOObjectRelease(svc);
    }
    IOObjectRelease(iter);
    if (!dev) { fprintf(stderr, "Camera 0bda:5830 not found\n"); return 1; }

    IOUSBConfigurationDescriptorPtr cfg = NULL;
    uint8_t vc_iface = 0, ct_id = 1, pu_id = 2;
    if ((*dev)->GetConfigurationDescriptorPtr(dev, 0, &cfg) == kIOReturnSuccess && cfg) {
        const uint8_t *p = (const uint8_t *)cfg; uint16_t total = cfg->wTotalLength, off = 0;
        uint8_t cur_iface = 0; int in_vc = 0;
        while (off + 2 <= total) {
            uint8_t blen = p[off], btype = p[off + 1];
            if (blen < 2 || off + blen > total) break;
            if (btype == 0x04 && blen >= 9) { cur_iface = p[off + 2]; in_vc = (p[off + 5] == 0x0e && p[off + 6] == 0x01); if (in_vc) vc_iface = cur_iface; }
            else if (btype == 0x24 && in_vc && blen >= 4) {
                if (p[off + 2] == 0x02 && blen >= 8 && p[off + 4] == 0x01 && p[off + 5] == 0x02) ct_id = p[off + 3];
                else if (p[off + 2] == 0x05) pu_id = p[off + 3];
            }
            off += blen;
        }
    }
    if (argc >= 3 && strcmp(argv[1], "set") == 0) {
        for (int a = 2; a + 1 < argc; a += 2) {
            for (size_t i = 0; i < sizeof(CTRLS)/sizeof(CTRLS[0]); i++) {
                if (strcmp(CTRLS[i].name, argv[a]) == 0) {
                    uint8_t unit = (CTRLS[i].unit_type == 1) ? ct_id : pu_id;
                    uint8_t buf[4] = {0}; write_val(buf, CTRLS[i].len, strtoll(argv[a + 1], NULL, 0));
                    int r = uvc_req(dev, UVC_SET_CUR, unit, CTRLS[i].cs, vc_iface, buf, CTRLS[i].len);
                    printf("SET %-16s = %s -> %s\n", argv[a], argv[a + 1], (r >= 0) ? "OK" : "FAIL");
                    break;
                }
            }
        }
    }
    for (size_t i = 0; i < sizeof(CTRLS)/sizeof(CTRLS[0]); i++) {
        uint8_t unit = (CTRLS[i].unit_type == 1) ? ct_id : pu_id;
        uint8_t bcur[4]={0};
        if (uvc_req(dev, UVC_GET_CUR, unit, CTRLS[i].cs, vc_iface, bcur, CTRLS[i].len) >= 0) {
            printf("%-16s : %lld\n", CTRLS[i].name, read_val(bcur, CTRLS[i].len, CTRLS[i].is_signed));
        }
    }
    (*dev)->Release(dev);
    return 0;
}
CEOF
    clang -O2 -framework IOKit -framework CoreFoundation "$src" -o "$BIN_PATH"
    rm -f "$src"
}

[ -x "$BIN_PATH" ] || build_binary

case "${1:-}" in
    --reset)
        "$BIN_PATH" set ae_priority 0 power_line_freq 1 backlight_comp 0 brightness 0 contrast 26 gain 4 gamma 120 sharpness 2
        ;;
    --brighter)
        "$BIN_PATH" set ae_priority 1 power_line_freq 1 backlight_comp 2 brightness 22 contrast 38 gain 5 gamma 128 sharpness 1
        ;;
    --install-autostart)
        mkdir -p "$HOME/Library/LaunchAgents"
        cat >"$PLIST_PATH" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>com.advan.fix-camera-uvc</string>
    <key>ProgramArguments</key>
    <array>
        <string>${BIN_PATH}</string>
        <string>set</string>
        <string>ae_priority</string><string>1</string>
        <string>power_line_freq</string><string>1</string>
        <string>backlight_comp</string><string>1</string>
        <string>brightness</string><string>12</string>
        <string>contrast</string><string>34</string>
        <string>gain</string><string>4</string>
        <string>gamma</string><string>122</string>
        <string>sharpness</string><string>1</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
</dict>
</plist>
EOF
        launchctl bootout "gui/$(id -u)" "$PLIST_PATH" 2>/dev/null || true
        launchctl bootstrap "gui/$(id -u)" "$PLIST_PATH"
        echo "Autostart kamera terpasang di $PLIST_PATH"
        ;;
    --uninstall-autostart)
        launchctl bootout "gui/$(id -u)" "$PLIST_PATH" 2>/dev/null || true
        rm -f "$PLIST_PATH"
        echo "Autostart kamera dihapus."
        ;;
    *)
        "$BIN_PATH" set ae_priority 1 power_line_freq 1 backlight_comp 1 brightness 12 contrast 34 gain 4 gamma 122 sharpness 1
        ;;
esac
