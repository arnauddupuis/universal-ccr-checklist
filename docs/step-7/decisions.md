# Step 7: decisions of the main session

Decisions about tooling, engineering and presentation that the main session took during step 7, where no file decided and where the point is not a domain fact. They are written here so that Arnaud can overrule any of them, and so that an agent that meets one knows it is not a requirement. A point that needs Arnaud is not here: it is in [questions-for-arnaud.md](questions-for-arnaud.md).

Each line gives the date, the decision, and why. A decision that Arnaud overrules stays in the list, with his words.

| # | Date | Decision | Why |
|---|---|---|---|
| D1 | 2026-12-05 | Exact decimals are a type of ours, with no package. | The plan says typed values are exact decimals stored as scaled integers, with our own parser. The `decimal` package has no verified publisher ([storage research](../step-5/research/storage.md), section 8). |
| D2 | 2026-12-05 | A number shown back in an entry field has no thousands separator. | What is shown must be readable by the parser again (interface research, rule R8.17). The display of numbers elsewhere is not decided. |
| D3 | 2026-12-05 | The gap between two touch targets side by side is 8 dp. | Interface research, rule R1.4. Default P15 of the plan adopts the sizes of the research. |
| D4 | 2026-12-05 | Whether a date field may be left empty is a parameter of the field, with no default. | REQUIREMENTS.md has dates that can be empty ("as long as the date is empty") and dates that cannot. |
| D5 | 2026-12-05 | The parser of typed numbers takes, per field, the largest number of digits before the decimal mark, and refuses a longer number. | A number too long to be stored must be refused when it is typed, not fail when it is saved. The value per field is not decided: it comes with each field. |
| D6 | 2026-12-05 | Until the database of milestone M2, the few settings of the shell are kept with the `shared_preferences` plugin, behind an interface of ours. | The plan puts the database in M2 and the disclaimer in M0. Only the choice "do not show anymore" is kept there today. |
| D7 | 2026-12-05 | The log holds the type and the stack trace of an error, never its text. When the log cannot write an error, the error is printed, and the system may then print its full text to the phone's own system log, also in a release build. | The text of an error can quote what the diver typed, so it stays out of our file. But an error must never be lost, and the system log stays on the phone. |
| D8 | 2026-12-05 | The log lives in a folder `logs` of the application's support directory, in files of 256 KiB at most, with two older files kept. | Engineering defaults for a phone; they are parameters. |
| D9 | 2026-12-05 | The disclaimer sits above everything else of the application: no screen, dialog or sheet can show before "Accept". | REQUIREMENTS.md: "an "Accept" button blocks the application until it is accepted." A rule that every screen must follow could be forgotten. |
| D10 | 2026-12-05 | The application remembers for which version of the disclaimer text "do not show anymore" was chosen, and shows the disclaimer again when the text changes. | The conservative side while question U9 is open: a tester who ticked the box on a draft text would otherwise never see the validated one. |
| D11 | 2026-12-05 | On the disclaimer, the back gesture does what Android does at the root of an application: it leaves the application. | The simplest behaviour once the disclaimer sits above the navigation; nothing can be reached that way. Question U7 is open. |
| D12 | 2026-12-05 | Packages are pinned by the committed `pubspec.lock`, and `tools/check.sh` refuses any other version, and any other Flutter than 3.50.1 with Dart 3.14.0. | The plan: "versions pinned in M0". |
| D13 | 2026-12-05 | Until Arnaud answers U1, the application follows the language of the phone and falls back to English. | It is what Flutter does by default; the tests name it "present behaviour, not decided". |
| D14 | 2026-12-05 | Until Arnaud answers U3, a typed number with a space at either end or with a unit after it is refused. | Refusing is the safe side: nothing is guessed. The interface research (rule R3.15) would drop them silently. |
| D15 | 2026-12-05 | `tools/gh-perso.sh` is used by the main session only, never by a sub-agent. | A sub-agent has no reason to write on GitHub; Arnaud's rule on `gh` is in [questions-for-arnaud.md](questions-for-arnaud.md), K2. |
