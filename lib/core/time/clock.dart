/// The clock of the application, as the code that needs an instant takes
/// it: the timers of the timed steps, the start of a run (its time), the
/// date of a run. A test gives a clock of its own; nothing else reads
/// `DateTime.now()` directly where an instant matters (plan, "Technical
/// choices"; uiux R6.5: a timer is computed from the instant it started,
/// never by counting ticks).
library;

/// An instant: the current time of a clock. What it gives is compared as an
/// instant (`isBefore`, `difference`) and stored in UTC (`toUtc()`); the day
/// of the diver is `AppDay`'s, never computed from it by a screen.
typedef Now = DateTime Function();

/// The clock of the phone.
DateTime systemNow() => DateTime.now();
