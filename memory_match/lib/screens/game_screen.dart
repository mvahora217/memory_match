import 'package:flutter/material.dart';
import '../controllers/game_controller.dart';
import '../models/difficulty.dart';
import '../widgets/card_grid.dart';
import '../widgets/stats_bar.dart';
import 'result_screen.dart';

class GameScreen extends StatefulWidget {
  final Difficulty difficulty;
  const GameScreen({super.key, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late GameController _controller;

  @override
  void initState() {
    super.initState();
    _controller = GameController();
    _controller.addListener(_onStateChange);
    _controller.startGame(widget.difficulty);
  }

  void _onStateChange() {
    if (!mounted) return;
    setState(() {});

    final s = _controller.state;
    if (s != null && s.isGameOver) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => ResultScreen(
                moves: s.moves,
                elapsedSeconds: s.elapsedSeconds,
                difficulty: s.difficulty,
                bestScore: s.bestScore,
                onPlayAgain: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => GameScreen(difficulty: widget.difficulty),
                    ),
                  );
                },
                onHome: () => Navigator.of(context).popUntil((r) => r.isFirst),
              ),
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onStateChange);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = _controller.state;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFEEF2FF), Color(0xFFE8F4FD)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ---- App Bar ----
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_ios_rounded),
                      color: const Color(0xFF3A3897),
                    ),
                    const Expanded(
                      child: Text(
                        'Memory Match',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF3A3897),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => _controller.startGame(widget.difficulty),
                      icon: const Icon(Icons.refresh_rounded),
                      color: const Color(0xFF3A3897),
                    ),
                  ],
                ),
              ),

              // ---- Stats bar ----
              if (state != null)
                StatsBar(
                  moves: state.moves,
                  matchesFound: state.matchesFound,
                  totalPairs: state.totalPairs,
                  time: _controller.formattedTime,
                  difficulty: state.difficulty,
                ),

              const SizedBox(height: 8),

              // ---- Card grid ----
              Expanded(
                child: state == null
                    ? const Center(child: CircularProgressIndicator())
                    : CardGrid(
                        cards: state.cards,
                        columns: state.difficulty.gridColumns,
                        onCardTap: _controller.onCardTapped,
                      ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
