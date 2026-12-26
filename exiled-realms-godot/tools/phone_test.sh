#!/bin/bash
# Installs the app on a test phone, taps into the game and keeps pictures and the log.
mkdir -p out; P=realms.exiled.godot
adb shell getprop ro.product.cpu.abilist > out/info.txt
adb install -r ExiledRealms-Godot.apk 2>&1 | tail -2 >> out/info.txt
adb logcat -G 16M; adb logcat -c
A=$(adb shell cmd package resolve-activity --brief $P | tail -1); echo "$A" >> out/info.txt
adb shell am start -W -n "$A" >> out/info.txt 2>&1
snap() { adb exec-out screencap -p > out/$1.png; echo "$1 pid $(adb shell pidof $P)" >> out/info.txt; }
tap() { adb shell input tap $1 $2; }
sleep 20; snap 1; sleep 40; snap 2; sleep 60; snap 3
tap 1988 666; sleep 15; snap 4; tap 210 400; sleep 25; snap 5
adb shell input swipe 270 830 270 690 6000; sleep 5; snap 6
for i in 1 2 3; do tap 2200 920; sleep 1; done; sleep 4; snap 7
adb shell dumpsys gfxinfo $P | head -30 >> out/info.txt; adb shell dumpsys meminfo $P | grep -E "TOTAL|Graphics" >> out/info.txt
I=$(adb shell pidof $P); adb logcat -d | grep -E " ($I|0) |godot|Terrain|limbo|Fatal signal|DEBUG  |tombstone|$P" | grep -v velour | tail -500 > out/log.txt
exit 0
