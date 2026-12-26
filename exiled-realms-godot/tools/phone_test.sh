#!/bin/bash
# Installs the app on a test phone, taps through the first screens and keeps pictures and the log.
mkdir -p out; P=realms.exiled.godot
adb shell getprop ro.product.cpu.abilist | tee out/info.txt
adb install -r ExiledRealms-Godot.apk 2>&1 | tail -2 | tee -a out/info.txt
adb logcat -c
A=$(adb shell cmd package resolve-activity --brief $P | tail -1); echo "$A" >> out/info.txt
adb shell am start -W -n "$A" >> out/info.txt 2>&1
for i in 1 2 3 4 5 6 7 8; do sleep 20; adb exec-out screencap -p > out/$i.png; echo "$i $(adb shell pidof $P)" >> out/info.txt; done
adb shell dumpsys meminfo $P | grep -E "TOTAL|Graphics" >> out/info.txt
adb logcat -d | grep -iE "godot|terrain|limbo|fatal|crash|$P|DEBUG  " | tail -400 > out/log.txt
exit 0
