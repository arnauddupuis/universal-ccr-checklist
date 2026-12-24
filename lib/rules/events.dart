// Copyright 2026 Arnaud Dupuis
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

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

/// Beside a warning raised under one answer, a part of the event that the
/// sheet left open and that would raise [rule] too ([why], its question):
/// whether the warning is higher waits for it (decision D37 (c)).
typedef EventOpen = ({String rule, Why why});

/// What one answer of the open parts of an event gives: the general rules
/// whose levels it raises ([rules]: the highest of them is the level of the
/// warning, the first at equal levels), nothing (no rule, no [why]), or
/// nothing that can be told ([why], with the rule it would have taken,
/// [whyRule], if known).
final class EventAnswer {
  /// Nothing under this answer.
  const EventAnswer.nothing()
    : rules = const [],
      open = const [],
      why = null,
      whyRule = null;

  /// The level of the general rule [rule].
  EventAnswer.raises(String rule) : this.highest([rule]);

  /// The highest level among the general rules [rules] (one or more), with
  /// [open], the parts left open beside them that may raise a higher one.
  const EventAnswer.highest(this.rules, {this.open = const []})
    : why = null,
      whyRule = null;

  /// Nothing can be told, [why]; [whyRule] the rule it would have taken.
  const EventAnswer.cannotTell(this.whyRule, Why this.why)
    : rules = const [],
      open = const [];

  /// The general rules raised, the first taken at equal levels.
  final List<String> rules;

  /// The parts left open beside [rules] that would raise a rule too.
  final List<EventOpen> open;

  /// Why nothing can be told, when [rules] is empty.
  final Why? why;

  /// The rule that [why] would have taken.
  final String? whyRule;
}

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
/// not judged ("is it higher?") for the part named by decision 9.34, for
/// every open part beside a raised rule that would raise a higher one
/// ([EventAnswer.open]; or whose rule cannot be read, so that under its
/// answers nothing can be told), and for every open general rule whose
/// answers may
/// make it higher (9.40), one entry for one question; or not judged, keyed
/// by the general rule of the first answer that raises or cannot be told.
///
/// [allowed], when given, keeps only the answers of [parts] that the
/// format allows (two open roles never name the same role); when it keeps
/// none, every answer is judged.
RunJudgement judgeEvent({
  required RunPlace place,
  required WarningCause cause,
  required CellTypesFile cellTypes,
  required List<String> rules,
  List<OpenPart> parts = const [],
  bool Function(List<Object?> answer)? allowed,
  required EventAnswer Function(List<Object?> answer) ruleOf,
}) {
  final levels = [for (final id in rules) LevelRule.of(cellTypes, id)];
  final own = parts.length;
  // For each answer worked out that raises or cannot be told, the general
  // rule it names, in the order of the answers.
  final named = <String?>[];
  // The open parts that would raise a higher rule, in the order found.
  final higherOpen = <EventOpen>[];
  final every = everyAnswer<_Raised>(
    parts: [...parts, for (final l in levels) l.part],
    allowed: allowed == null ? null : (a) => allowed(a.take(own).toList()),
    outcomeOf: (answer) {
      final said = ruleOf(answer.take(own).toList());
      final why = said.why;
      if (said.rules.isEmpty) {
        if (why == null) return const RaisesNothing();
        named.add(said.whyRule);
        return CannotTell(why);
      }
      WarningLevel? levelOf(String id) {
        final k = rules.indexOf(id);
        return levels[k].unusable == null
            ? answer[own + k] as WarningLevel
            : null;
      }

      // The highest level among the rules raised, the first at equal
      // levels; a rule that cannot be read leaves it unknown, unless a rule
      // that can be read is at the top level, which no level exceeds
      // (review of the gate of M3, finding 1): that level is then what every
      // reading gives, and the rule that cannot be read is said beside it.
      _Raised? top;
      String? unread;
      for (final id in said.rules) {
        final level = levelOf(id);
        if (level == null) {
          unread ??= id;
          continue;
        }
        if (top == null || lowerLevel(top.level, level)) {
          top = (level: level, rule: levels[rules.indexOf(id)].rule!);
        }
      }
      if (unread != null) {
        final why = levels[rules.indexOf(unread)].unusable!;
        final reached = top;
        if (reached == null ||
            WarningLevel.values.any((l) => lowerLevel(reached.level, l))) {
          named.add(unread);
          return CannotTell(why);
        }
        if (!higherOpen.any((h) => h.why == why)) {
          higherOpen.add((rule: unread, why: why));
        }
      }
      named.add(top!.rule.id);
      for (final o in said.open) {
        final level = levelOf(o.rule);
        // A rule that cannot be read (absent, or of another form): under the
        // answers where that part raises it, nothing can be told (decision
        // D37 (d)), whatever the level of the warning, so it is said beside
        // it (rules.md, decision 9.48).
        if ((level == null || lowerLevel(top.level, level)) &&
            !higherOpen.any((h) => h.why == o.why)) {
          higherOpen.add(o);
        }
      }
      return Raises(top);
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
      final question = higher?.question;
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
          if (higher != null && question != null)
            NotJudged(
              place: place,
              // The open general rule named, or, for an open part of the
              // event, the rule of an answer that may be higher.
              what: levels.any((l) => l.part.question == question)
                  ? ruleOfQuestion(question)
                  : (every.raised
                            .where((r) => r.rule.id != lowest.rule.id)
                            .firstOrNull
                            ?.rule
                            .id ??
                        lowest.rule.id),
              why: higher,
              wouldRaise: true,
            ),
          for (final open in higherOpen)
            if (open.why != higher)
              NotJudged(
                place: place,
                what: open.rule,
                why: open.why,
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
      return RunJudgement(
        notJudged: [
          NotJudged(
            place: place,
            what: named.firstOrNull ?? rules.first,
            why: why,
          ),
        ],
      );
  }
}
