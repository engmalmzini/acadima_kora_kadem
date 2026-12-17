import '../../l10n/app_localizations.dart';
import 'position_keys.dart';

class PositionQuizOption {
  final int optionIndex;
  final Map<String, int> scores;

  const PositionQuizOption({
    required this.optionIndex,
    required this.scores,
  });
}

class PositionQuizQuestion {
  final int questionIndex;
  final List<PositionQuizOption> options;

  const PositionQuizQuestion({
    required this.questionIndex,
    required this.options,
  });
}

/// Position quiz — each answer adds points to matching positions.
class PositionQuizData {
  static const questions = <PositionQuizQuestion>[
    PositionQuizQuestion(
      questionIndex: 0,
      options: [
        PositionQuizOption(
          optionIndex: 0,
          scores: {PositionKeys.goalkeeper: 3},
        ),
        PositionQuizOption(
          optionIndex: 1,
          scores: {PositionKeys.defender: 3},
        ),
        PositionQuizOption(
          optionIndex: 2,
          scores: {PositionKeys.midfielder: 3},
        ),
        PositionQuizOption(
          optionIndex: 3,
          scores: {PositionKeys.forward: 3},
        ),
      ],
    ),
    PositionQuizQuestion(
      questionIndex: 1,
      options: [
        PositionQuizOption(
          optionIndex: 0,
          scores: {PositionKeys.goalkeeper: 3},
        ),
        PositionQuizOption(
          optionIndex: 1,
          scores: {PositionKeys.defender: 3},
        ),
        PositionQuizOption(
          optionIndex: 2,
          scores: {PositionKeys.midfielder: 3},
        ),
        PositionQuizOption(
          optionIndex: 3,
          scores: {PositionKeys.forward: 3},
        ),
      ],
    ),
    PositionQuizQuestion(
      questionIndex: 2,
      options: [
        PositionQuizOption(
          optionIndex: 0,
          scores: {PositionKeys.goalkeeper: 2, PositionKeys.defender: 1},
        ),
        PositionQuizOption(
          optionIndex: 1,
          scores: {PositionKeys.defender: 3},
        ),
        PositionQuizOption(
          optionIndex: 2,
          scores: {PositionKeys.midfielder: 3},
        ),
        PositionQuizOption(
          optionIndex: 3,
          scores: {PositionKeys.forward: 3},
        ),
      ],
    ),
    PositionQuizQuestion(
      questionIndex: 3,
      options: [
        PositionQuizOption(
          optionIndex: 0,
          scores: {PositionKeys.goalkeeper: 3},
        ),
        PositionQuizOption(
          optionIndex: 1,
          scores: {PositionKeys.defender: 3},
        ),
        PositionQuizOption(
          optionIndex: 2,
          scores: {PositionKeys.midfielder: 2, PositionKeys.forward: 1},
        ),
        PositionQuizOption(
          optionIndex: 3,
          scores: {PositionKeys.forward: 2, PositionKeys.midfielder: 1},
        ),
      ],
    ),
    PositionQuizQuestion(
      questionIndex: 4,
      options: [
        PositionQuizOption(
          optionIndex: 0,
          scores: {PositionKeys.goalkeeper: 3},
        ),
        PositionQuizOption(
          optionIndex: 1,
          scores: {PositionKeys.defender: 3},
        ),
        PositionQuizOption(
          optionIndex: 2,
          scores: {PositionKeys.midfielder: 3},
        ),
        PositionQuizOption(
          optionIndex: 3,
          scores: {PositionKeys.forward: 3},
        ),
      ],
    ),
    PositionQuizQuestion(
      questionIndex: 5,
      options: [
        PositionQuizOption(
          optionIndex: 0,
          scores: {PositionKeys.goalkeeper: 2, PositionKeys.defender: 1},
        ),
        PositionQuizOption(
          optionIndex: 1,
          scores: {PositionKeys.defender: 2, PositionKeys.midfielder: 1},
        ),
        PositionQuizOption(
          optionIndex: 2,
          scores: {PositionKeys.midfielder: 3},
        ),
        PositionQuizOption(
          optionIndex: 3,
          scores: {PositionKeys.forward: 3},
        ),
      ],
    ),
  ];

  static String calculateBestPosition(Map<String, int> scores) {
    var best = PositionKeys.midfielder;
    var bestScore = -1;

    for (final position in PositionKeys.all) {
      final score = scores[position] ?? 0;
      if (score > bestScore) {
        bestScore = score;
        best = position;
      }
    }
    return best;
  }

  static String descriptionFor(String positionKey, AppLocalizations l10n) {
    if (PositionKeys.all.contains(positionKey)) {
      return l10n.positionQuizDescription(positionKey);
    }
    return l10n.positionQuizDefaultDesc;
  }
}
