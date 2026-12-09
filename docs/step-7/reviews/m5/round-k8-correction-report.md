## Round K8, letter (e) as D81 changes it: done

After any ask that leaves notifications not allowed, the settings now show the line under the button again. Its words are true whether Android refused or the request failed. `tools/check.sh` exits 0 on my last commit, 317c59d, with a clean tree.

### `tools/check.sh`
Run on 317c59d, with the tree clean.
- Unit and widget tests: `04:51 +6531 ~1: All tests passed!`
- It also ran the integration tests on the Linux target ("== integration tests on the Linux target"): `02:04 +10: All tests passed!`
- Last lines: `PASS`, then exit 0. The log is in /tmp/claude-1000/s/999080772659/scratchpad/trip-k8/d81/check.log.

### State
- **Commits:** 317c59d, on top of 1fe9196, which is where I started.
- **`git status --short`:** empty.
- **Start checks:** all four from the brief matched (toplevel, branch, HEAD 1fe9196, clean tree).
- **One check did not pass:** my standing rule `git merge-base --is-ancestor main HEAD` exits 1. That is because `main` has moved on to 260d219 (the D81 commit), while the round was cut at 2723b7f. The brief describes exactly this, so I went on.

### What changed, file by file
- **`lib/ui/common/reminder_permission_asks.dart`:** there is now one flag, `_askedNotPermitted`. The second flag (`_askedLeftNotPermitted`) and the listener on the status during the call are gone.
  - `ask` sets the flag to "status after the call != permitted". `noticeHidden` reads `_notNow || _askedNotPermitted`.
  - I used one flag rather than two so the notice and the line cannot differ. A refusal that tells no status cannot be told from a failed request, so a second flag would have nothing to tell apart.
  - The flag is not reset when an ask starts, so the line stays while Android's dialog is up. Only an ask that ends "permitted" clears it.
  - The class comment now says this, citing D81.
- **`lib/ui/settings/settings_screen.dart`:** only comments changed (item 4 of the section's doc comment, and the comment above the line).
  - The condition stays `notAllowed && asks.askedNotPermitted`, so the line goes as soon as the status says "permitted".
- **`lib/l10n/app_{en,fr,de,es,pl}.arb`:** new text for `settingsRemindersRefused`. Each language keeps its "Draft, not validated by Arnaud" mark.
  - The English description drops the D80 (e) sentence. It now says when the line shows (D81), quotes the old words, and explains why it no longer says that Android refused.
  - The other four descriptions add one sentence about the same change.
- **Tests:** in the three test files and the screen case (details below).

### The text in the five languages
| Language | Text |
|---|---|
| en | "Notifications are still not allowed; they are turned on in the notification settings of Android." |
| fr | "Les notifications ne sont toujours pas autorisées ; elles s'activent dans les réglages des notifications d'Android." |
| de | "Benachrichtigungen sind weiterhin nicht erlaubt; sie werden in den Einstellungen der Benachrichtigungen von Android eingeschaltet." |
| es | "Las notificaciones siguen sin estar permitidas; se activan en los ajustes de notificaciones de Android." |
| pl | "Powiadomienia nadal nie są dozwolone; włącza się je w ustawieniach powiadomień Androida." |

### Tests
**`test/ui/common/reminder_permission_asks_test.dart`.** The D80 (e) tests are replaced by two D81 tests.
- The first checks these cases in turn:
  - a refusal that sets an equal status (the test asserts that nothing was told) gives true, with the notice hidden;
  - a failed request on a new object gives true;
  - a call that tells a status gives true;
  - "permitted" clears the flag and the notice;
  - a new object says nothing.
- The second checks that while a second call runs, true stays, also when the earlier call told nothing.

**`test/ui/settings/settings_reminders_test.dart`.** A new D81 group of five tests:
- a refusal that tells no status: the line is shown under the button, with the new words;
- a failed request: the line is shown, the English is exactly D81's sentence, and no language contains its old "refused" words;
- "permitted", told outside or by an ask: the line is gone;
- a second ask: the line keeps the same rect, and the row under it does not move;
- a new start: no line.

The helper `_aRefusalTellsNothing` replaces `_aPassSaysNotPermitted`.

**`test/ui/screen_cases/settings_cases.dart`.** The case "settings, notifications not allowed, after an ask that changed nothing…" already showed the line again, since its ask tells no status. It now also expects `remindersRefused` to be found. That case runs at 200% in the five languages, so the check covers all of them.

### Existing tests I corrected
- **`reminder_permission_asks_test.dart`, "an ask that leaves the status not permitted…":** `askedNotPermitted` is expected true again, as on main. D81 counts an ask that tells no status.
- **`settings_reminders_test.dart`, "after an ask that left the notifications not allowed…" and "what a screen reader hears…":**
  - The round's line `reminders.onAskPermission = () => _aPassSaysNotPermitted(reminders);` is removed, as on main: a told status is no longer needed.
  - In the first test's description, "Android did not allow them" becomes "they are still not allowed". The assertions are unchanged.
- **`reminder_permission_notice_test.dart`, "after an ask that left…":** the settings line is expected again (`findsOneWidget` for the key and the text), as on main. The description now cites D81. The checks on the button and on the hidden notice are unchanged.

### Faults
I ran each one in the copy at /tmp/claude-1000/s/999080772659/scratchpad/trip-k8/copy, on the three test files. Each failed (exit 1), and the copy was restored after each.
- **G1, the line not shown after a refusal that told no status:** this puts back the round's rule that only a status told during the call counts. 11 tests fail, for example:
  - `Found 0 widgets with key [<'remindersRefused'>]`;
  - `Found 0 widgets with text "Notifications are still not allowed…`;
  - in the notice test, `Expected: no matching candidates / Actual: Found 1 widget with key [<'reminderPermissionNotice'>]`.
- **G2, the line hidden while asking:** this adds `&& !asks.asking` back. The test "while Android's dialog is up for a second ask…" fails with `Found 0 widgets with key [<'remindersRefused'>]`.
- **G3, the old English words "Android did not allow the notifications…":** this puts them back and regenerates. The test "a request that failed…" fails with `Expected: 'Notifications are still not allowed; …' / Actual: 'Android did not allow the notifications; …'`.

### FOR THE DEVICE TESTER
1. With notifications off, open Settings and touch "Allow notifications".
2. Refuse in Android's dialog. After a second refusal Android may show no dialog at all; the result is the same.
3. Under the line "Notifications are not allowed." and the "Allow notifications" button, the section now shows: "Notifications are still not allowed; they are turned on in the notification settings of Android."
4. Under that comes the row "Notification settings of Android".
5. Touch the button again: the line stays in place while Android's dialog is up.
6. Turn notifications on in Android and come back: the line and the button go, and the section reads "Notifications are allowed."
7. Close and restart the application: no line until the next ask.

### What I did not do
- No device, no build.
- The picture `docs/step-7/trip-device-run/k8-settings-reminders-200.png` from the first implementer is unchanged. It shows the line after an ask, which is still right, but with the old words.
- No change is needed in shared files.
- I did not call the advisor.
- The scratch copy remains in /tmp/claude-1000/s/999080772659/scratchpad/trip-k8/copy, with its `build` and `.dart_tool` removed. My scripts and logs are in /tmp/claude-1000/s/999080772659/scratchpad/trip-k8/d81.

### Questions for Arnaud
None.
