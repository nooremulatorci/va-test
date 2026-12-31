#!/bin/bash
set -x
cd "$(dirname "$0")/.." || exit 1
adb install -r app.apk || exit 1
adb shell pm grant com.seif.voiceagent android.permission.RECORD_AUDIO || true
adb shell appops set com.seif.voiceagent SYSTEM_ALERT_WINDOW allow || true
adb shell settings put secure enabled_accessibility_services com.seif.voiceagent/com.seif.voiceagent.AgentAccessibilityService
adb shell settings put secure accessibility_enabled 1
adb shell am start -n com.seif.voiceagent/.MainActivity
sleep 8
adb exec-out screencap -p > s1_main.png
dump() { adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb pull /sdcard/ui.xml /tmp/ui.xml >/dev/null 2>&1; }
tap() { dump; C=$(python3 tools/ui_tap.py /tmp/ui.xml "$1"); echo "TAP $1 -> $C"; adb shell input tap $C; sleep 3; }
tap btnKey
adb exec-out screencap -p > s2_settings.png
tap etKey
adb shell input text "$GROQ_KEY"
sleep 2
tap btnAddKey
sleep 2
adb exec-out screencap -p > s3_keyadded.png
adb shell dumpsys window | grep -m1 mCurrentFocus || true
adb shell input keyevent 4
sleep 1
adb shell input keyevent 4
sleep 3
adb shell dumpsys window | grep -m1 mCurrentFocus || true
tap etCommand
adb shell input text "open"
adb shell input keyevent 62
adb shell input text "settings"
sleep 1
adb shell input keyevent 4
sleep 2
adb exec-out screencap -p > s4_ready.png
dump
grep -o 'btnRun[^/]*' /tmp/ui.xml | head -2
tap btnRun
sleep 45
adb exec-out screencap -p > s5_after.png
dump
head -c 800 /tmp/ui.xml
echo "=== app log ==="
adb logcat -d -s VoiceAgent | tail -80
exit 0
