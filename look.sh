adb install /tmp/ExiledRealms.apk; adb logcat -c; timeout 30 adb shell am start -W -n realms.exiled/.Main
for i in 1 2 3 4 5 6 7; do sleep 25; timeout 30 adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1; T=$(timeout 10 adb shell cat /sdcard/u.xml | grep -oE '(text|content-desc)="[^"]+"' | sort -u | head -12 | tr '\n' ' '); echo "CHECK $i pid=$(adb shell pidof realms.exiled) $T"; echo "$T" | grep -q "New game" && break; done
adb logcat -d | grep -E "chromium.*(CONSOLE|ERROR)|AndroidRuntime|FATAL" | cut -c1-260 | tail -20 | sed 's/^/LOGCAT /'
exit 0
