# M2: the device run of its gate

Run on 2026-12-06 by the `device-tester` agent, on one Genymotion Cloud device (Android 16, API 36, the recipe of REQUIREMENTS.md "Tooling": an arm64 image with 8 processors and 8 GB of memory), with the debug package built from `main` at commit `e143367`. The agent changed no code. Its instance was stopped and the main session checked that none was left.

The gate of M2 (plan, "Milestones"): "Durable saving is timed on a device." The test is `integration_test/durable_saving_test.dart`. It was run twice; both runs passed.

## What the test asserts on the device

The four facts that the review of the first wave asked a device to confirm ([reviews/m2-wave-1/review-database-layer.md](reviews/m2-wave-1/review-database-layer.md), R3). The test fails when one does not hold; both runs passed.

| Fact | On the device |
|---|---|
| The SQLite library is the one that the application ships, not Android's own | SQLite 3.54.1, with the compile options of the package (`OMIT_AUTHORIZATION`, `OMIT_DEPRECATED`, `TEMP_STORE=2`, `MAX_EXPR_DEPTH=0` among them), the same version and source as on Linux; built with another compiler, as expected for arm64 |
| The schema of version 1, with its STRICT tables, is created | Passed |
| The connection is in WAL, with synchronous FULL, foreign keys and recursive triggers on | Passed |
| The shipped content is seeded | Passed: the saves below are made on the real Sidewinder list |

## What the test prints

The lines are copied from the result files of the two runs, kept in [m2-device-run/](m2-device-run/) (`durable-run-1.log`, `durable-run-2.log`, their exit codes, and the record of the device that was started and stopped).

| Run | Saves | Median | Slowest | Fastest | Closing the run with its hash |
|---|---|---|---|---|---|
| 1 | 52, each one transaction, on `sidewinder.L1` after 20 closed runs | 3.75 ms | 8.39 ms | 3.10 ms | 18.44 ms |
| 2 | the same | 4.57 ms | 11.38 ms | 3.61 ms | 21.96 ms |

The tester reports that the data partition of the device is ext4 (`/dev/block/vda5 on /data type ext4`); that output was not kept as a file. For comparison, the same test on the Linux target of this machine gives a median of 7.6 to 7.7 ms, on a file system in memory: neither is a phone.

## The release package

Built by the tester in the same checkout (`flutter build apk --release`, 55.5 MB, signed with the debug key for now; not installed on the device). Its checkout was removed with its package, so the main session built the package again from the same code and kept the outputs in [m2-release-package.txt](m2-release-package.txt); they are the same as the tester's. `aapt2 dump permissions` prints, whole:

```
package: io.github.arnauddupuis.universalccrchecklist
permission: io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
uses-permission: name='io.github.arnauddupuis.universalccrchecklist.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION'
```

So the release asks for no network permission (PLAT-07: "Offline first: offline is the main target. Only the Google Drive backup needs a network."; decision D33). The one permission is Android's own guard for receivers that are not exported. The package holds `libsqlite3.so` for arm64-v8a, armeabi-v7a and x86_64, and the three checklist files `assets/checklists/app-texts.json`, `cell-types.json` and `sidewinder.json`.

## What this run does not show

- **A phone.** A cloud device runs on a server's storage. A phone's flash memory can make a durable write several times slower. The number to trust comes from the build that Arnaud tests on a real phone at the end of M1 (A24 b): run this same test there, or read its two lines from a debug build.
- **The file on the device after the test.** `flutter test` removes the application when it ends, so the database file could not be listed afterwards.
- **A power cut.** The test proves that each save is its own transaction on a connection that asks for a full synchronisation; it does not cut the power.

## Decision

Recorded as D34 in [decisions.md](decisions.md): one durable transaction per field change stays as the plan chose it, with no batching and no delayed write.
