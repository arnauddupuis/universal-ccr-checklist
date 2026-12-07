## Review of the correction round of task G (M4, wave 3): the wall test

**What I reviewed:** commit 06d2dd1 (branch worktree-wf_725792d9-b37-1, with main 08a0825 merged in), in /home/arnaud/Code/universal-ccr-checklist/.claude/worktrees/review-gc-wall. `rev-parse` gives that folder and 06d2dd1515…. I read the diffs 56f7d55..e7221ee and e7221ee..06d2dd1. Neither the second round nor the merge touches the wall files.

My scratch folder is /tmp/claude-1000/s/825097398976/scratchpad/rc-g-wall. It holds my copy (its build and .dart_tool folders are deleted, and its lib/ is the same as the commit's again), the probes in `probes/`, the fault script `tools/faults.py`, and the outputs `faults.out`, `probes13.out` and `probes-new.out`.

### tools/check.sh
- **The whole check passes, first run on the corrected branch with what main gained.** It ends with `test report: 115 suites, 1 skipped test(s), 1 allowed`, then `All tests passed!`, `PASS`, `real 3m57,701s`, exit 0.
- **`git status --short`:** empty before and after.
- **`python3 -I tools/gate.py M4`:** `M4: 32 requirements, 10 not proven`, as the author reported. The wall test names no requirement, only decisions.

### The corrections
**1. Which files are screens: closed.**
- **The 13 probes of the first review:** I put each back where it was, with P4 applied to today's lib/app.dart. All are refused (`probes13.out`):
  - app.dart: 5 refusals (lines 154 and 155);
  - lib/core/zz/helpers.dart (P1, P2, P3, P9): 17;
  - lib/core/zz/p12_type.dart: 11;
  - lib/features/zz (P5): 11;
  - lib/ui/zz/p12.dart: 3;
  - p13.dart: `importsStartUp lib/startup/zz_other.dart`;
  - p6.dart (P6, P8): 6;
  - p_screens.dart (P7): 8.
- **Faults:** c1 and a-t1 fail.
- **No hidden exceptions:** app.dart, lib/rules, lib/platform and lib/l10n pass with no exception. `notScreenFiles` holds only main.dart, and the only exemption is the seam file, for deletions.
- **Generated files are read:** a dynamic call added to lib/l10n/app_localizations_en.dart is refused.
- **A syntax error fails loudly:** a broken file in lib/core gives 4 analysis errors in the list.

**2. Dynamic calls: closed.**
- **The forms of the first review:** P6, P7 and P8 are refused. Typedefs of `dynamic` and of `Function` are refused too, and so are `F.apply` and a tear-off of `Function.apply` (q2).
- **Faults:** m1 to m7 and c5 to c12 fail.
- **Ordinary code passes:** a pattern on a sealed class, `==` and `!=` on records, ints, nullables, DateTime and functions, typed callbacks, `parse.call(...)`, and JSON read with casts.
- **Two false refusals,** listed below: the crash on an F-bounded type parameter, and the tear-off `f.call`.

**3. The fixtures: closed, with three gaps.**
- **The author's 6 faults:** all fail.
- **The reviewer's 21:** 20 fail. m20 passes, and the author's claim holds: I replaced the case for a top-level variable with `throw StateError('reached')` (fault m20t) and the test still passes, while the fixture's `variable: LocalDatabase` is still found through its getter. The case is dead code.
- **My 15:** 12 fail (r2 to r8, r10, r11, r13, r14, r15). Three pass:
  - **r1:** `==` and `!=` added back to the operators that are never checked. No fixture holds `d == x`.
  - **r9:** `_givenOut` no longer reads the members that a class inherits from lib/ (wall.dart 469-473). No fixture holds them.
  - **r12:** the loop of the lib test is narrowed to lib/ui. Nothing shows that lib/core, lib/rules or app.dart are really read by that loop. Only `isScreen` is asserted on their paths.

**4. Deletions only through the seam: closed inside the screens.**
- **Refused:** an alias `typedef U = UnitsRepository`, an extension and a helper in lib/core, `then((u) => u.deleteCell)`, a cascade, `?.`, and a tear-off: 6 of 6 (q4). Faults c13, c14, c15 and c23 fail.
- **Not refused** (q1, 0 refusals, and the files that screens may import give no finding):
  - a helper and an extension in lib/data/settings, and a helper in a new folder lib/data/zznew;
  - a public `zqPurge(DiverData d, int id) => (await d.units()).deleteUnit(id)` added to application_data.dart;
  - an extension added to units_repository.dart that calls `deleteUnit`;
  - a `Future<void> Function(int)` variable in lib/core, set to `o.database.deleteUnit` by a file of lib/startup;
  - `RepositoryDeletions(data).deleteUnit(1)` built in any screen.

**5. Every failing file is reported: closed.** Fault c18 fails, and my probe runs list every failing file.

**6. database.md: closed for what the first review found.** The sentences match the code. The gaps that I found and that it does not name are below (S2).

### Must be corrected before the merge
- **M1. The test crashes on ordinary code: an F-bounded type parameter.** `T pick<T extends Comparable<T>>(T a, T b) => …` in any screen makes `Wall._contains` recurse forever (wall.dart 401 and 419, from `TypeParameterType` to its bound, `Comparable<T>`, to `T` again). The lib test dies with "Stack Overflow" (probe `fbound.dart`). Tasks H and I start from this branch, and a sort helper or a self-bounded base class would hit it, which pushes them to edit wall.dart.
  - **Fix:** carry a set of the type parameters already visited in `_contains`.
  - **Test:** a fixture with `T extends Comparable<T>` and `class N<T extends N<T>>`, in form-allowed.

### Should be corrected, can come later
- **S1 (wave 4, or now since it is cheap). lib/data stays a free way around:** a screen may import every folder of lib/data but db, and nothing there is read. I ran the screen rules on the real lib/data/settings and lib/data/format: both pass today.
  - **Fix:** read every file of lib/data as a screen but db, repositories and seeding. Refuse a screen import of lib/data/seeding.
  - **Why it matters:** this is where an implementer will move code that the wall refuses (an untyped `onError`, a chained JSON read).
- **S2 (with M1). database.md, "What the test does NOT see", is short of what I found:**
  - helpers and extensions in lib/data/repositories and application_data.dart that delete (its list names only the other folders of lib/data);
  - a typed closure over the layer or a deletion, built by code that is not a screen and handed to a screen (P4 moved from app.dart to lib/startup, not refused);
  - `RepositoryDeletions` is public, so any screen can build one and skip the frame's instance. That matters once wave 4 adds the scheduler to the frame's instance. Its constructor should be called only by lib/app.dart: add that check.
- **S3 (wave 4). Wiring the scheduler needs no exception, and none of the texts says how.**
  - **The texts disagree:** D51 (a) speaks of a named exception in app.dart. database.md and the report say the seam will import lib/reminders.
  - **A way that needs none:** start_up.dart is not a screen and holds OpenedData. It can build the scheduler and give app.dart a value of function type, as `runDeletion(through:)` already takes. My zqSlot probe shows that this passes the wall.
  - **Fix:** database.md says which way wave 4 takes. If it takes an exception, name it.
- **S4 (with M1). Fixtures for r1, r9 and r12:**
  - `d == x` in form-dynamic;
  - an inherited public member of layer type in form-gives;
  - an assertion that the screens read by the lib test include lib/core, lib/rules and app.dart.
- **S5 (low). `final t = f.call;` on a typed function is refused** as a member with no element. Allow `call` on a target of function type, like a record field, or say it in database.md.

### Remarks
- An untyped `onError: (e, st)`, `catchError((e) => e.hashCode)` and `m['a']['b']` are refused, which is correct. database.md could tell implementers to type `(Object e, StackTrace s)`.
- **Time:** the test file takes 48.4 s summed, and its lib test 38.7 s, inside a check of 3 min 58 s. Its timeout is 5 min per test. Its results are sorted and do not depend on file order. It needs the generated l10n and drift files: run alone without them, it fails. The analyzer is pinned at 14.7.0.
- The dead case for a top-level variable (m20) can be removed or kept with a comment that says it is never reached.

### What I did not review
- The frame and the home screen: another reviewer reads them.
- The growth of the checklist file format that main gained.
- The author's 23 faults c1 to c23: I rely on their output in faults-final.out and did not rerun them.

### Questions for Arnaud
None.

**Verdict: do not merge yet.** M1 is a small fix, and S2 can be done in the same commit.
