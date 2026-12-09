#!/bin/bash
# Aktifkan akselerasi GPU (NootedRed penuh) untuk boot berikutnya.
# Jalankan:  bash <drag file ini ke Terminal>   (akan diminta password)
defaults write com.apple.universalaccess reduceTransparency -bool true 2>/dev/null || echo "Reduce transparency gagal di-set otomatis, aktifkan manual di Accessibility > Display"
defaults write com.apple.universalaccess reduceMotion -bool true 2>/dev/null || echo "Reduce motion gagal di-set otomatis, aktifkan manual di Accessibility > Display"
sudo nvram boot-args="-v npci=0x2000 alcid=15 -NRedDPDelay"
echo "boot-args sekarang:"; nvram boot-args
echo "Akselerasi GPU AKTIF untuk boot berikutnya. Silakan restart."
echo "Kalau layar hitam setelah login: restart paksa, di OpenCore tekan Spasi > pilih Reset NVRAM (kembali ke mode aman)."