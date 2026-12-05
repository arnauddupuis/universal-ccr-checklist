# M0: first run of the application on Android

Run on 2026-12-05 by the `device-tester` agent, on one Genymotion Cloud device (Android 16, API 36, the recipe of REQUIREMENTS.md "Tooling"), with the debug package built from `main` at commit `41286ba`. The device was stopped at the end and the main session checked that no instance was left.

The agent drove the application with `adb`, finding what to tap from a dump of the screen, and took a screenshot at each step. It changed no code.

![The disclaimer, the disclaimer at twice the text size, the disclaimer in French in the dark theme, the home screen](m0-device-run.png)

From left to right: the disclaimer at the first start; the same at twice the text size; in French with the dark theme; the empty home screen after a restart, once "Do not show anymore" was chosen.

## What was tried

Expected, from REQUIREMENTS.md: "It is shown when the application starts, with a "do not show anymore" checkbox, and an "Accept" button blocks the application until it is accepted."

| Step | Expected | Result |
|---|---|---|
| 1. Data cleared, first start | The disclaimer, its text, the checkbox, "Accept" | As expected. Texts read from the screen: "Universal CCR Checklist", "The application does not replace the manufacturer's procedures or proper rebreather training.", "Do not show anymore", "Accept". |
| 2. Back on the disclaimer, then start again | To report | Back leaves the application; the disclaimer is shown again when it is opened again (question U7). |
| 3. "Accept" with the box unticked | The empty home screen | As expected. |
| 4. Application killed, started again | The disclaimer again | As expected. |
| 5. Box ticked, "Accept", application killed, started again | The home screen, no disclaimer | As expected. This was the point that no test had proven: the choice survives a kill of the process. |
| 6. Text size at 200% | Everything can be reached, nothing is cut | As expected, without scrolling on this device. |
| 7. Application language set to French | To report | "L'application ne remplace pas les procédures du fabricant ni une formation adéquate au recycleur.", "Ne plus afficher", "Accepter". These are drafts (question U8). |
| 8. Dark theme | A screenshot | Taken (third picture). |
| 9. The system log | No crash | No crash and no error from the application. |

## What is not proven

- **The integration test of the repository did not pass on the device** (`integration_test/disclaimer_test.dart`, written for the Linux target): it timed out. The device was most likely still on its lock screen when it ran, so the result says nothing about the application. The test also reads a file that only exists on Linux. A device version of it is written with the first device suite (milestone M2); the lock screen must be dismissed before any device test.
- One device, one size of screen. The field test in the sun and with wet hands is Arnaud's (default P15).
