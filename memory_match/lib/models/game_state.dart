import 'memory_card.dart';
import 'difficulty.dart';

class GameState {
  final List<MemoryCard> cards;
  final int moves;
  final int matchesFound;
  final int totalPairs;
  final bool isGameOver;
  final int? firstFlippedIndex;
  final bool isChecking;
  final int elapsedSeconds;
  final Difficulty difficulty;
  final int bestScore; // best moves for this difficulty

  const GameState({
    required this.cards,
    required this.moves,
    required this.matchesFound,
    required this.totalPairs,
    required this.isGameOver,
    this.firstFlippedIndex,
    required this.isChecking,
    required this.elapsedSeconds,
    required this.difficulty,
    required this.bestScore,
  });

  GameState copyWith({
    List<MemoryCard>? cards,
    int? moves,
    int? matchesFound,
    int? totalPairs,
    bool? isGameOver,
    int? firstFlippedIndex,
    bool clearFirstFlipped = false,
    bool? isChecking,
    int? elapsedSeconds,
    Difficulty? difficulty,
    int? bestScore,
  }) {
    return GameState(
      cards: cards ?? this.cards,
      moves: moves ?? this.moves,
      matchesFound: matchesFound ?? this.matchesFound,
      totalPairs: totalPairs ?? this.totalPairs,
      isGameOver: isGameOver ?? this.isGameOver,
      firstFlippedIndex:
          clearFirstFlipped ? null : (firstFlippedIndex ?? this.firstFlippedIndex),
      isChecking: isChecking ?? this.isChecking,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      difficulty: difficulty ?? this.difficulty,
      bestScore: bestScore ?? this.bestScore,
    );
  }
}
