#!/bin/bash
# Kembali ke mode aman (-NRedNoAccel) untuk boot berikutnya.
sudo nvram boot-args="-v npci=0x2000 alcid=15 -NRedNoAccel -NRedDPDelay"
echo "boot-args sekarang:"; nvram boot-args
echo "Mode aman (tanpa akselerasi) untuk boot berikutnya."