#!/bin/bash
# signs.sh NAME [noshade] : capture S1..S7 into runs/NAME-*
S=/tmp/claude-1000/s/999080772659/scratchpad/k14-notif-probe
A="/home/arnaud/Android/Sdk/platform-tools/adb -s localhost:38877"
R=$S/runs/$1
{ echo "captured at (device): $($A shell date +%T.%N)"; $A shell dumpsys power | grep -E "mWakefulness=|mHoldingDisplaySuspendBlocker|Display Power: state"; $A shell dumpsys activity activities | grep -E "topResumedActivity|mResumedActivity" | head -3; } > $R-state.log
$A shell dumpsys notification --noredact > $R-notif-full.log
{ python3 -I $S/rec.py $R-notif-full.log; echo "--- polite/cooldown lines in the dump:"; grep -n -i -E "polite|cooldown|attenuat|strategy" $R-notif-full.log | head -20; } > $R-notif.log
$A shell dumpsys vibrator_manager > $R-vib-full.log
sed -n '/Recent vibrations/,/Aggregated vibration/p' $R-vib-full.log | grep -E "usage:|^    [A-Z_]+:" | sed 's/| played:.*//' > $R-vib.log
$A shell dumpsys audio > $R-audio-full.log
grep -E "requestAudioFocus\(\)|abandonAudioFocus|new player piid|player piid:[0-9]+ (new AudioAttributes|event:started|event:stopped)" $R-audio-full.log | grep -v -E "^[0-9-]+ [0-9:]+ .*SoundPool" | tail -14 > $R-audio.log
$A logcat -d -v time > $R-logcat-full.log
$A logcat -d -t 400 -v time > $R-logcat-400.log
grep -i -E "NotificationService|NotificationAttentionHelper|GroupHelper|buzz|beep|polite|cooldown|Aggregate|autogroup|RingtonePlayer|FlashNotif|MediaFocusControl|NotifRow|NotificationHistory" $R-logcat-full.log | grep -v "W/dumpsys" > $R-logcat.log
if [ "$2" != "noshade" ]; then
  $A shell cmd statusbar expand-notifications; sleep 2
  $A exec-out screencap -p > $R-shade.png
  $A shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; $A exec-out cat /sdcard/ui.xml > $R-shade.xml
  python3 -I $S/ui.py $R-shade.xml > $R-shade.txt
  $A shell cmd statusbar collapse; sleep 1
fi
echo "=== $1"; cat $R-state.log; grep -v "^GH" $R-notif.log; grep -A30 "Autogrouped" $R-notif.log | grep GH; echo "--- vib (entries naming the package, last 6)"; grep universalccr $R-vib.log | sed 's/| scale.*usage:/| usage:/; s/| android (uid.*reason:/| reason:/' | tail -6; echo "--- audio (last 14)"; cat $R-audio.log; echo "--- logcat filtered"; tail -15 $R-logcat.log; echo "--- shade"; [ -f $R-shade.txt ] && grep -E "Alerted|CCR Checklist|End of a timer|Step [0-9]+:|nears|^'[0-9]+' " $R-shade.txt
