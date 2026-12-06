/// The warnings that the level of a general rule gives to an event of a
/// run: a failed step (docs/step-7/rules.md, R10), a cell without a
/// manufacture or an installation date (R7), a timed test stopped before
/// its duration (R11), a solid state sensor that reads zero in air (R4, rule 7).
///
/// The event is defined by the rules (what a failed step is, what a zero
/// reading is: decision D39 (5) of the main session); its level is the
/// value of a general rule of the cell types file, read there and never
/// written here. What the sheet left open is judged under every answer
/// (decision D37): the open parts of the event itself (the tick of a row,
/// its role, the kind of a cell type), and the value of each general rule
/// whose level it may take, which has three answers when the sheet left it
/// open (decision D39 (6)).
library;

import '../data/format/format_model.dart';
import '../data/format/format_values.dart';
import 'general_rules.dart';
import 'judgement.dart';
import 'limits.dart';

/// A general rule whose value is a level, as a part of decision D37.
final class LevelRule extends FormatValue {
  const LevelRule._(this.id, this.rule, this.part, this.unusable);

  /// The general rule [id] of [file]: decided, its one level; left open,
  /// the three levels with its question; absent or of another form, why it
  /// cannot be used.
  factory LevelRule.of(CellTypesFile file, String id) {
    final rule = generalRuleById(file, id);
    const unread = OpenPart.generalRule(null, [null]);
    if (rule == null) {
      return LevelRule._(
        id,
        null,
        unread,
        const Because(NotJudgedReason.generalRuleMissing),
      );
    }
    final value = rule.value;
    if (value is Undecided<RuleValue>) {
      return LevelRule._(
        id,
        rule,
        OpenPart.generalRule(value.question, WarningLevel.values),
        null,
      );
    }
    final read = value.valueOrNull;
    if (read is! LevelRuleValue) {
      return LevelRule._(
        id,
        rule,
        unread,
        const Because(NotJudgedReason.generalRuleForm),
      );
    }
    return LevelRule._(
      id,
      rule,
      OpenPart.generalRule(null, [read.level]),
      null,
    );
  }

  /// The identifier of the rule.
  final String id;

  /// The rule, when the file has it.
  final GeneralRule? rule;

  /// Its level, as a part of decision D37.
  final OpenPart part;

  /// Why it cannot be used: absent, or of another form; null otherwise.
  final Why? unusable;

  @override
  List<Object?> get props => [id, rule, part, unusable];
}

/// What one answer of the open parts of an event gives: the general rule
/// whose level it raises ([rule]), nothing (both null), or nothing that can
/// be told ([why], with the rule it would have taken, if known).
typedef EventAnswer = ({String? rule, Why? why});

/// The warning raised under one answer: its level and its general rule.
typedef _Raised = ({WarningLevel level, GeneralRule rule});

/// The event at [place], whose warning has [cause], judged under every
/// answer of its own open [parts] (in the order of decision D37) and of the
/// levels of the general rules [rules]: [ruleOf] says, under one answer of
/// [parts] (one value of each, in their order), which of [rules] it takes
/// its level from.
///
/// One warning at most, keyed by its general rule, of the form `none`: the
/// level that every answer gives, or the lowest that every answer raises
/// (at equal levels, the first in the order of the answers), with an entry
/// not judged ("is it higher?") for the part named by decision 9.34 and for
/// every open general rule whose answers may make it higher (9.40); or not
/// judged, keyed by the general rule of the first answer that raises or
/// cannot be told.
RunJudgement judgeEvent({
  required RunPlace place,
  required WarningCause cause,
  required CellTypesFile cellTypes,
  required List<String> rules,
  List<OpenPart> parts = const [],
  required EventAnswer Function(List<Object?> answer) ruleOf,
}) {
  final levels = [for (final id in rules) LevelRule.of(cellTypes, id)];
  final own = parts.length;
  final told = <EventAnswer>[];
  final every = everyAnswer<_Raised>(
    parts: [...parts, for (final l in levels) l.part],
    outcomeOf: (answer) {
      final said = ruleOf(answer.take(own).toList());
      told.add(said);
      final ruleId = said.rule;
      final why = said.why;
      if (why != null) return CannotTell(why);
      if (ruleId == null) return const RaisesNothing();
      final k = rules.indexOf(ruleId);
      final level = levels[k];
      final unusable = level.unusable;
      if (unusable != null) return CannotTell(unusable);
      return Raises((
        level: answer[own + k] as WarningLevel,
        rule: level.rule!,
      ));
    },
    same: (a, b) => a.level == b.level,
    lower: (a, b) => lowerLevel(a.level, b.level),
  );
  // Only the question of a part of [levels] is looked up.
  String ruleOfQuestion(String question) =>
      levels.firstWhere((l) => l.part.question == question).id;
  switch (every.outcome) {
    case RaisesNothing<_Raised>():
      return RunJudgement();
    case Raises<_Raised>(value: final lowest):
      final higher = every.mayBeHigher;
      final named = higher?.question;
      return RunJudgement(
        warnings: [
          JudgedWarning(
            level: lowest.level,
            cause: cause,
            place: place,
            limit: AppliedLimitSpec(
              key: lowest.rule.id,
              form: LimitForm.none,
              source: recordedSource(lowest.rule.sources),
              editedByUser: editedByUser(lowest.rule.sources),
            ),
          ),
        ],
        notJudged: [
          if (higher != null && named != null)
            NotJudged(
              place: place,
              // The open general rule named, or, for an open part of the
              // event, the rule of an answer that may be higher.
              what: levels.any((l) => l.part.question == named)
                  ? ruleOfQuestion(named)
                  : (every.raised
                            .where((r) => r.rule.id != lowest.rule.id)
                            .firstOrNull
                            ?.rule
                            .id ??
                        lowest.rule.id),
              why: higher,
              wouldRaise: true,
            ),
          for (final also in every.alsoHigher)
            NotJudged(
              place: place,
              what: ruleOfQuestion(also.question),
              why: also,
              wouldRaise: true,
            ),
        ],
      );
    case CannotTell<_Raised>(:final why):
      final first = told
          .where((t) => t.rule != null || t.why != null)
          .firstOrNull;
      return RunJudgement(
        notJudged: [
          NotJudged(place: place, what: first?.rule ?? rules.first, why: why),
        ],
      );
  }
}
