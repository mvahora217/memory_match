enum Difficulty {
  easy,
  medium,
  hard,
}

extension DifficultyExtension on Difficulty {
  String get label {
    switch (this) {
      case Difficulty.easy:
        return 'Easy';
      case Difficulty.medium:
        return 'Medium';
      case Difficulty.hard:
        return 'Hard';
    }
  }

  int get gridColumns {
    switch (this) {
      case Difficulty.easy:
        return 3;
      case Difficulty.medium:
        return 4;
      case Difficulty.hard:
        return 5;
    }
  }

  int get totalCards {
    switch (this) {
      case Difficulty.easy:
        return 12; // 6 pairs
      case Difficulty.medium:
        return 16; // 8 pairs
      case Difficulty.hard:
        return 20; // 10 pairs
    }
  }

  String get emoji {
    switch (this) {
      case Difficulty.easy:
        return '🌱';
      case Difficulty.medium:
        return '🔥';
      case Difficulty.hard:
        return '⚡';
    }
  }
}
