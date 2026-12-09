ANSWER: Mostly (B). One part of (A) is also true, but it is not what stopped the test. Measured on the device: when a worksheet field loses focus, an info box about 4562 px (about 3318 logical px) tall appears under that field, and everything below it moves down. On the other side of the question, the list's scrollable node ends exactly at the bottom of the screen at both text sizes (`[0,190][570,1230]` at 200%), so it is not laid out taller than the screen. The part of (A) that is true is that the list runs under the Android navigation bar (frame `[0,1164][570,1230]`) at both sizes, and the last 22 px of the big button sit under it. The test's miss was 54 logical px below the bottom of the screen (894.5), which the navigation bar cannot explain.

Scale used: 220 dpi, so 1 logical px = 1.375 physical px; the screen is 570x1230 physical = 414.5x894.5 logical. All bounds below are physical and quoted from uiautomator dumps.

**Setup**
- Checkout: `/home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-m4w2-d`, HEAD `f6c707e05b7c58fad67ff5ac3059f83995d4b929`. `git status --short` was empty before and after. I built nothing and changed no file.
- The sha256 of the APK is `16af0dbeaa2ac1cc82079f2b03a39ce0927dbab92d5501461f87004aebfa427e`, the same as in `docs/step-7/trip-release-package.md` line 38.
- `gmsaas doctor` exited 0 ("Authentication OK. Android SDK OK.").
- `gmsaas instances start dba512d7-021a-4f18-8fe5-38d4548dbcfb trip-dt-look --max-run-duration 90` exited 0. The 90 minutes was my choice (the brief gave no duration; the skill's default is 60).
  - UUID `a29e5b79-adc6-443e-b271-e5649bb0eea5`, listed ONLINE.
  - `adbconnect` gave `localhost:34561`, shown as "device" by `adb devices`.
- I ran `wm dismiss-keyguard` and `svc power stayon true`. `wm size` gave 570x1230 and `wm density` 220, on Android 16.
- `adb install` printed "Success" for package `io.github.arnauddupuis.universalccrchecklist`.

All files are in `/tmp/claude-1000/s/999080772659/scratchpad/dt-trip-look/`. That folder holds `progress.md`, the copied `ui.py`, a `dump.sh` adapted to this serial, and every .png/.xml named below.

**1. Normal text size (font_scale 1.0)**
- I accepted the disclaimer and created the unit "Invented Look Unit" (an INVENTED name), Sidewinder, 3 cells.
- Each cell: "Galvanic cell", installation date 2026-11-01 (INVENTED), no manufacture date. The form also offers an optional manufacture date.
- I started "Predive Checklist" from the unit screen and chose Metric.
- On the run screen:
  - Title `[88,58][465,96]` on one line.
  - Progress "0 of 34 steps answered" `[490,132][548,165]`.
  - Scrollable list `[0,165][570,1230]`.
  - Step 1 box `[22,176][110,264]`.
- Picture: `3a-run-top-100.png`; dump: `.xml` of the same name.
- Navigation bar, from `dumpsys window`: `InsetsSource type=navigationBars frame=[0,1164][570,1230]`, in `2a-dumpsys-window.txt`.

**2. End of the list at 1.0**
- The last nodes were the same after 9 swipes.
- Last element: "Are you certain that you correctly checked everything (need I remind you that your life depends on it)?" `[22,1021][548,1186]`, clickable=true.
- It is whole on the screen (bottom 1186 < 1230). Its lowest 22 px (1164 to 1186, 16 logical) lie under the navigation bar, which is drawn semi-transparent over it.
- The part from 1021 to 1164 (143 px, 104 logical) is free to touch.
- The list keeps 44 px below the button to the bottom of the screen; the navigation bar is 66 px tall.
- Pictures: `3b-run-end-100.png`, `3b-run-end-100-bottom-zoom.png`.

**3. At 200%**
- `settings put system font_scale 2.0`, read back as "2.0". The app was not restarted (pidof 5631 before and after).
- Top of the run screen:
  - Title "Predive Checklist" `[88,47][465,107]`, still on ONE line here (in the test's picture it wrapped on two).
  - Progress `[447,132][548,190]`.
  - List `[0,190][570,1230]`.
  - Picture: `4b-run-top-200.png`.
- End of the list (same last nodes after 22 swipes):
  - Big button `[22,864][548,1186]`, clickable=true, whole on the screen.
  - The same 22 px are under the navigation bar; 864 to 1164 (300 px, 218 logical) is free to touch.
  - List bottom 1230 = bottom of the screen.
  - Pictures: `4c-run-end-200.png`, `4c-run-end-200-bottom-zoom.png`.
  - I did NOT tap the button, because that would have completed the run.
- R13 is `sidewinder.R13`, step 5 "Analyse O2 cylinder: ____% O2", from `assets/checklists/sidewinder.json`. It is the first row after the worksheet of readings in air (step 4, the Linearity Worksheet).
  - Brought whole onto the screen by swiping: box `[22,514][110,602]`, text `[121,514][427,770]`, field `[121,792][548,894]` (`5a-R13-200.png`).
  - I typed 98.7 (the INVENTED fixture of V8) and tapped the box. It read back "Step 5, … Passed: touch to clear it" and the progress became "1 of 34 steps answered" (`5d-R13-ticked`).
- Step 6 (R14), whole: box `[22,411][110,499]`, text `[121,411][427,1013]` (`5e-R14-200`).
- Step 15, whole: box `[22,302][110,390]`, text `[121,302][427,615]` (`5f-step15-200`).

**4. The move, at 200%**
- I typed 10.3 (INVENTED fixture of C1, cell 1) in the first field, `[118,621][223,855]`.
- The dump with the keyboard "shown" (`6b`), the dump after the back key (`6c`) and the dump after tapping the "Linearity Worksheet" text (`6d`) are identical: Cell 2 row at 1152 in all three. Neither the back key nor a tap on a text removed the focus (the field stayed focused=true).
- When I tapped the cell 2 field, the focus left cell 1. An info box then appeared under the cell 1 field, inside the narrow MV column: `'Info: Its manufacture date is missing: the warning from the manufacture date cannot be shown.' [146,190][201,1069]`, one character per line.
  - I measured it with slow swipes whose displacement is exact (checked: a 200 px drag moved the node exactly 200 px). It is 4562 px tall, about 3318 logical px.
  - The cell 1 row grew from 531 px (621 to 1152) to 4840 px.
  - Files: `6f`, `6g`, `6h`, `6i`.
- The same happened under cell 2 when I went to cell 3, and under cell 3 when I moved the focus to the step 5 field (`6j`, `6o`).
- In that last case, step 5's box went from `[22,724]` to `[22,819]` (+95 px). The focused field was scrolled into view at `[121,1097][548,1198]`, that is 34 px under the navigation bar (`6m`, `6n`).
- Limit of this check: this device has no visible on-screen keyboard. The IME frame is `[0,1230][570,1230]`, zero height, even with `mInputShown=true`. So the keyboard closing could not be observed.
- Not done: I did not reproduce the exact 54-logical-px miss of the test. I showed the move that can cause it.

**5. Cleanup**
- `font_scale` was put back to 1.0 and read back as "1.0". `svc power stayon false`.
- I cancelled the run with "Abort or cancel this checklist", then "Cancel the checklist", then confirmed. The home screen returned (`7d-after-cancel`).
- Left on the device before the stop: the app, the unit "Invented Look Unit" with 3 cells, and no run in progress.

**WHAT A DIVER WHO USES THE LARGEST TEXT WOULD MEET (facts only)**
- Every row I tried (steps 5, 6, 15 and 16, and the end of the list) can be swiped whole onto the screen. The box of step 5 changes state when touched.
- The big button at the end is whole and has a 300 px tall area that can be touched. Its bottom 22 px are under the navigation bar (the same at 1.0).
- Moving from one cell's worksheet field to the next adds a box about 3300 logical px tall (several screens) under the field that was left. It reads one letter per line. The diver has to swipe through about 4 to 5 screen heights of this box per cell to reach the next row.
- The value typed in a worksheet field is not visible in the field, at 200% and also at 1.0 (`7a-worksheet-100-field-zoom.png`):
  - The field shows only "mV" with the label "Cell 1, column MV" squeezed over it.
  - "Required" stays under the field after the value is typed.
  - The dump has text="10.3", so the value is stored but not drawn.
- At 200%, the floating label of the worksheet field spills out of the field, one character per line, over the step text and the column headers (`6a-worksheet-200.png`, `6a-worksheet-200-zoom.png`, `6d-ws-field-left-zoom.png`).
- At 200%, the text of the big button spills past the black pill shape at the left and right ends of its first line ("Are … you"). It stays readable.

**Other things that looked wrong**
- The worksheet info box is narrow and tall at 1.0 too: `[143,720][199,1230]`, one letter per line (`7a-worksheet-100.png`).
- On the run screen the list's viewport runs to 1230, under the navigation bar, while the home and unit screens stop their lists at 1164. A field brought into view by focus can end under the navigation bar (1198 > 1164).
- The cell 3 field in this run and the step 5 value field (`[121,1202][548,1230]` in `6k`) can end under the navigation bar.

**Not done, and why**
- No tap on the big button (it would complete the run).
- The keyboard closing could not be observed (no on-screen keyboard on this device).
- The exact 54-logical-px offset was not reproduced.

**Instance stopped**
- `gmsaas instances stop a29e5b79-adc6-443e-b271-e5649bb0eea5` exited 0.
- `gmsaas instances list` after the stop:
```
UUID                                  NAME             ADB SERIAL    STATE
------------------------------------  ---------------  ------------  --------
d2e32707-e1b8-4ed2-9606-9593fe0f6a9c  demo-android-16  0.0.0.0       RECYCLED
```
- trip-dt-look is gone. demo-android-16 is not ours and was not touched.
- The advisor tool was not called.

**Questions for Arnaud:** none.
