#!/bin/bash
# phone_test.sh vk|gl : installs the app on a small, slow test phone, taps into the game, keeps pictures and the log.
mkdir -p out; P=realms.exiled.godot
adb shell settings put secure immersive_mode_confirmations confirmed; adb shell wm size 540x1200; adb shell wm density 200
adb shell settings put global hide_error_dialogs 1; adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1; sleep 45
adb install -r Test-blank.apk >/dev/null 2>&1; adb shell am start -W -n realms.blank/com.godot.game.GodotAppLauncher >/dev/null 2>&1; sleep 25; adb exec-out screencap -p > out/0_blank.png; adb shell am force-stop realms.blank
adb install -r Test-$1.apk 2>&1 | tail -1 > out/info.txt
adb logcat -G 16M; adb logcat -c
adb shell am start -W -n $P/com.godot.game.GodotAppLauncher >> out/info.txt 2>&1
GO() { adb shell am start -W -n $P/com.godot.game.GodotAppLauncher; }
snap() { adb exec-out screencap -p > out/$1.png; echo "$1 pid $(adb shell pidof $P) $(date +%T)" >> out/info.txt; }
tap() { adb shell input swipe $1 $2 $1 $2 ${3:-600}; }
for i in $(seq 1 70); do sleep 10; [ -z "$(adb shell pidof $P)" ] && { echo "not running at $i, starting again" >> out/info.txt; GO >/dev/null; }; adb logcat -d | grep -q "godot.*ready " && break; [ $((i % 15)) = 0 ] && snap load$i; done
sleep 20; snap a_title; tap 994 333 1500; sleep 25; snap b_heroes; tap 105 200 1500; sleep 40; snap c_start
adb shell input swipe 135 415 135 345 9000; sleep 8; snap d_walk; tap 1100 460 1500; sleep 10; snap e_attack
adb shell input swipe 600 200 400 200 3000; sleep 8; snap f_look
adb shell dumpsys meminfo $P | grep -E "TOTAL|Graphics" >> out/info.txt
adb logcat -d | grep -E "godot|Terrain|Fatal signal|DEBUG  " | grep -v "broadcast\|AppIndexer\|AppFetcher\|unknown function\|Unknown function" | cut -c1-240 | tail -300 > out/log.txt
exit 0
