#!/bin/bash
# phone_test.sh vk|gl : installs the app on a small, slow test phone, taps into the game, keeps pictures and the log.
mkdir -p out; P=realms.exiled.godot
adb shell settings put secure immersive_mode_confirmations confirmed; adb shell wm size 540x1200; adb shell wm density 200
adb shell settings put global hide_error_dialogs 1; adb shell settings put system accelerometer_rotation 0; adb shell settings put system user_rotation 1; sleep 45
adb root; sleep 5; adb install -r Test-blank-$1.apk >/dev/null 2>&1; adb shell am start -W -n realms.blank/com.godot.game.GodotAppLauncher >/dev/null 2>&1; sleep 30; adb exec-out screencap -p > out/0_blank_screen.png; adb pull /data/data/realms.blank/files/shot_blank.png out/0_blank_inside.png; adb logcat -d | grep -E "blank done|Using Device|OpenGL API" > out/blank.txt; adb shell am force-stop realms.blank
adb install -r Test-$1.apk 2>&1 | tail -1 > out/info.txt
adb logcat -G 16M; adb logcat -c
adb shell am start -W -n $P/com.godot.game.GodotAppLauncher >> out/info.txt 2>&1
GO() { adb shell am start -W -n $P/com.godot.game.GodotAppLauncher; }
snap() { adb exec-out screencap -p > out/$1.png; echo "$1 pid $(adb shell pidof $P) $(date +%T)" >> out/info.txt; }
tap() { adb shell input swipe $1 $2 $1 $2 ${3:-600}; }
for i in $(seq 1 60); do sleep 10; adb logcat -d | grep -q "shots done" && break; [ -z "$(adb shell pidof $P)" ] && { echo "not running at $i" >> out/info.txt; GO >/dev/null; }; done
snap screen; adb root; sleep 5; for n in 1_title 2_village 3_forest 5_fields 4_boss 6_valley 7_caldera 8_underworld 9_labyrinth 91_desert 92_throne 93_swamp 94_theatre 95_frost 96_maw 97_waste 98_hollow 99_exile 99b_gate; do adb pull /data/data/$P/files/shot_$n.png out/$n.png 2>&1 | tail -1; done
adb shell cmd thermalservice override-status 2; sleep 45; adb shell dumpsys meminfo $P | grep -E "TOTAL|Graphics" >> out/info.txt
adb logcat -d | grep -E "godot|Terrain|Fatal signal|DEBUG  " | grep -v "broadcast\|AppIndexer\|AppFetcher\|unknown function\|Unknown function" | cut -c1-240 | tail -300 > out/log.txt
exit 0
