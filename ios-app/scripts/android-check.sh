#!/usr/bin/env bash
# エミュレータで：起動→シェア会30秒をスタート→画面を離れて通知が時刻どおり出るか→戻ったら予約が消えるか
set -x
OUT=check; mkdir -p $OUT
PKG=jp.ibashonokidx.speechtimer
adb logcat -c; (adb logcat -v time > $OUT/logcat_live.txt 2>&1 &)
adb install -r android/app/build/outputs/apk/debug/app-debug.apk
adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS
adb shell pm grant $PKG android.permission.RECORD_AUDIO
adb shell am start -n $PKG/.MainActivity
sleep 8
adb exec-out screencap -p > $OUT/01_home.png
PID=$(adb shell pidof $PKG | tr -d '\r')
adb forward tcp:9222 localabstract:webview_devtools_remote_$PID
timeout 25 node scripts/android-cdp.mjs noaudio > $OUT/02_eval.txt 2>&1
timeout 25 node scripts/android-cdp.mjs tabS >> $OUT/02_eval.txt 2>&1
sleep 2
adb exec-out screencap -p > $OUT/01b_share_tab.png
timeout 25 node scripts/android-cdp.mjs start30 >> $OUT/02_eval.txt 2>&1
sleep 2
adb devices > $OUT/02_adb_devices.txt 2>&1
adb exec-out screencap -p > $OUT/02_running.png
# 前に出したまま「まもなく終了」(20秒後) まで待つ → 通知は出ないはず
sleep 21
adb shell dumpsys notification --noredact | grep -E "pkg=$PKG|android.title" > $OUT/03_foreground_notifications.txt
adb exec-out screencap -p > $OUT/03_warn_foreground.png
# 終了して、もう一度スタートし、すぐホームへ（画面を離れる）
timeout 25 node scripts/android-cdp.mjs reset >> $OUT/02_eval.txt 2>&1; sleep 4; timeout 25 node scripts/android-cdp.mjs start30 >> $OUT/02_eval.txt 2>&1
sleep 1
adb shell input keyevent KEYCODE_HOME
sleep 3
adb shell dumpsys alarm | grep -i -B3 -A8 speechtimer > $OUT/04_alarms_after_home.txt
sleep 30
adb shell dumpsys notification --noredact | grep -E "pkg=$PKG|android.title|android.text" > $OUT/05_background_notifications.txt
adb shell cmd statusbar expand-notifications
sleep 2
adb exec-out screencap -p > $OUT/05_notification_shade.png
adb shell cmd statusbar collapse
# アプリへ戻る → 予約が消えること
adb shell cmd notification cancel_all 2>/dev/null; adb shell am start -n $PKG/.MainActivity
timeout 25 node scripts/android-cdp.mjs reset >> $OUT/02_eval.txt 2>&1; sleep 4; timeout 25 node scripts/android-cdp.mjs start30 >> $OUT/02_eval.txt 2>&1
adb shell input keyevent KEYCODE_HOME; sleep 3
adb shell am start -n $PKG/.MainActivity; sleep 3
adb shell dumpsys alarm | grep -i -B3 -A8 speechtimer > $OUT/06_alarms_after_return.txt
adb exec-out screencap -p > $OUT/06_returned.png
adb logcat -d | grep -iE "Capacitor|chromium|LocalNotif" | tail -200 > $OUT/logcat.txt
exit 0
