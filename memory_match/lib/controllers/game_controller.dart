import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/memory_card.dart';
import '../models/game_state.dart';
import '../models/difficulty.dart';

/// All available emoji pairs used across difficulty levels.
const List<Map<String, String>> _allEmojis = [
  {'emoji': '🐶', 'label': 'Dog'},
  {'emoji': '🐱', 'label': 'Cat'},
  {'emoji': '🐭', 'label': 'Mouse'},
  {'emoji': '🐹', 'label': 'Hamster'},
  {'emoji': '🐰', 'label': 'Rabbit'},
  {'emoji': '🦊', 'label': 'Fox'},
  {'emoji': '🐻', 'label': 'Bear'},
  {'emoji': '🐼', 'label': 'Panda'},
  {'emoji': '🐨', 'label': 'Koala'},
  {'emoji': '🐯', 'label': 'Tiger'},
  {'emoji': '🦁', 'label': 'Lion'},
  {'emoji': '🐮', 'label': 'Cow'},
  {'emoji': '🐷', 'label': 'Pig'},
  {'emoji': '🐸', 'label': 'Frog'},
  {'emoji': '🐵', 'label': 'Monkey'},
  {'emoji': '🐔', 'label': 'Chicken'},
  {'emoji': '🐧', 'label': 'Penguin'},
  {'emoji': '🐦', 'label': 'Bird'},
  {'emoji': '🦋', 'label': 'Butterfly'},
  {'emoji': '🐙', 'label': 'Octopus'},
];

class GameController extends ChangeNotifier {
  GameState? _state;
  Timer? _timer;

  GameState? get state => _state;

  // ---------------------------------------------------------------------------
  // Initialise / restart
  // ---------------------------------------------------------------------------

  Future<void> startGame(Difficulty difficulty) async {
    _timer?.cancel();

    final prefs = await SharedPreferences.getInstance();
    final bestKey = 'best_${difficulty.name}';
    final bestScore = prefs.getInt(bestKey) ?? 0;

    final int pairsNeeded = difficulty.totalCards ~/ 2;
    final selected = List.of(_allEmojis)..shuffle();
    final pairs = selected.take(pairsNeeded).toList();

    // Build card list: two of each
    final rawCards = <MemoryCard>[];
    for (int i = 0; i < pairs.length; i++) {
      rawCards.add(MemoryCard(id: i, emoji: pairs[i]['emoji']!, label: pairs[i]['label']!));
      rawCards.add(MemoryCard(id: i, emoji: pairs[i]['emoji']!, label: pairs[i]['label']!));
    }
    rawCards.shuffle();

    _state = GameState(
      cards: rawCards,
      moves: 0,
      matchesFound: 0,
      totalPairs: pairsNeeded,
      isGameOver: false,
      isChecking: false,
      elapsedSeconds: 0,
      difficulty: difficulty,
      bestScore: bestScore,
    );

    notifyListeners();
    _startTimer();
  }

  // ---------------------------------------------------------------------------
  // Card tap handler
  // ---------------------------------------------------------------------------

  Future<void> onCardTapped(int index) async {
    if (_state == null) return;
    final s = _state!;

    // Guard: ignore if already matched, flipped, or mid-check
    if (s.isChecking) return;
    if (s.cards[index].isMatched) return;
    if (s.cards[index].isFlipped) return;

    // Flip the tapped card
    final updatedCards = List<MemoryCard>.from(s.cards);
    updatedCards[index] = updatedCards[index].copyWith(isFlipped: true);

    if (s.firstFlippedIndex == null) {
      // First card of the pair
      _state = s.copyWith(
        cards: updatedCards,
        firstFlippedIndex: index,
      );
      notifyListeners();
    } else {
      // Second card of the pair — evaluate
      final firstIndex = s.firstFlippedIndex!;
      _state = s.copyWith(
        cards: updatedCards,
        moves: s.moves + 1,
        isChecking: true,
        clearFirstFlipped: true,
      );
      notifyListeners();

      await Future.delayed(const Duration(milliseconds: 800));

      if (_state == null) return; // game was reset

      final first = _state!.cards[firstIndex];
      final second = _state!.cards[index];

      final matched = first.id == second.id;
      final newCards = List<MemoryCard>.from(_state!.cards);

      if (matched) {
        newCards[firstIndex] = newCards[firstIndex].copyWith(isMatched: true, isFlipped: true);
        newCards[index] = newCards[index].copyWith(isMatched: true, isFlipped: true);
      } else {
        newCards[firstIndex] = newCards[firstIndex].copyWith(isFlipped: false);
        newCards[index] = newCards[index].copyWith(isFlipped: false);
      }

      final newMatches = _state!.matchesFound + (matched ? 1 : 0);
      final isGameOver = newMatches == _state!.totalPairs;

      if (isGameOver) {
        _timer?.cancel();
        await _saveBestScore(_state!.difficulty, _state!.moves + 1);
      }

      _state = _state!.copyWith(
        cards: newCards,
        matchesFound: newMatches,
        isGameOver: isGameOver,
        isChecking: false,
        bestScore: isGameOver ? (_state!.moves + 1) : null,
      );
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Timer
  // ---------------------------------------------------------------------------

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_state != null && !_state!.isGameOver) {
        _state = _state!.copyWith(elapsedSeconds: _state!.elapsedSeconds + 1);
        notifyListeners();
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Persistence
  // ---------------------------------------------------------------------------

  Future<void> _saveBestScore(Difficulty difficulty, int moves) async {
    final prefs = await SharedPreferences.getInstance();
    final bestKey = 'best_${difficulty.name}';
    final existing = prefs.getInt(bestKey) ?? 0;
    if (existing == 0 || moves < existing) {
      await prefs.setInt(bestKey, moves);
      _state = _state?.copyWith(bestScore: moves);
    }
  }

  // ---------------------------------------------------------------------------
  // Cleanup
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get formattedTime {
    if (_state == null) return '00:00';
    final s = _state!.elapsedSeconds;
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }
}
