import 'package:flutter/material.dart';
import '../models/difficulty.dart';

class ResultScreen extends StatelessWidget {
  final int moves;
  final int elapsedSeconds;
  final Difficulty difficulty;
  final int bestScore;
  final VoidCallback onPlayAgain;
  final VoidCallback onHome;

  const ResultScreen({
    super.key,
    required this.moves,
    required this.elapsedSeconds,
    required this.difficulty,
    required this.bestScore,
    required this.onPlayAgain,
    required this.onHome,
  });

  String get _formattedTime {
    final m = elapsedSeconds ~/ 60;
    final s = elapsedSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String get _rating {
    final pairs = difficulty.totalCards ~/ 2;
    if (moves <= pairs + 2) return '⭐⭐⭐';
    if (moves <= pairs * 2) return '⭐⭐';
    return '⭐';
  }

  @override
  Widget build(BuildContext context) {
    final isNewBest = bestScore == moves;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6C63FF), Color(0xFF3A3897)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('🎉', style: TextStyle(fontSize: 72)),
                  const SizedBox(height: 16),
                  const Text(
                    'You Win!',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _rating,
                    style: const TextStyle(fontSize: 36),
                  ),
                  if (isNewBest) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD700),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        '🏆 New Best Score!',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF3A3897),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 40),
                  _StatCard(
                    icon: '👆',
                    label: 'Moves',
                    value: '$moves',
                  ),
                  const SizedBox(height: 16),
                  _StatCard(
                    icon: '⏱️',
                    label: 'Time',
                    value: _formattedTime,
                  ),
                  const SizedBox(height: 16),
                  _StatCard(
                    icon: '🏅',
                    label: 'Best Moves',
                    value: bestScore > 0 ? '$bestScore' : '—',
                  ),
                  const SizedBox(height: 16),
                  _StatCard(
                    icon: difficulty.emoji,
                    label: 'Difficulty',
                    value: difficulty.label,
                  ),
                  const SizedBox(height: 48),
                  _ActionButton(
                    label: 'Play Again',
                    icon: Icons.refresh_rounded,
                    color: const Color(0xFF43E97B),
                    onTap: onPlayAgain,
                  ),
                  const SizedBox(height: 16),
                  _ActionButton(
                    label: 'Home',
                    icon: Icons.home_rounded,
                    color: Colors.white24,
                    onTap: onHome,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String icon;
  final String label;
  final String value;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 16),
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
