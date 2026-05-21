import 'package:flutter/material.dart';
import '../models/difficulty.dart';

class StatsBar extends StatelessWidget {
  final int moves;
  final int matchesFound;
  final int totalPairs;
  final String time;
  final Difficulty difficulty;

  const StatsBar({
    super.key,
    required this.moves,
    required this.matchesFound,
    required this.totalPairs,
    required this.time,
    required this.difficulty,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF6C63FF).withOpacity(0.12),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _Stat(
              label: 'Moves',
              value: '$moves',
              icon: '👆',
            ),
            _divider(),
            _Stat(
              label: 'Pairs',
              value: '$matchesFound / $totalPairs',
              icon: '🃏',
            ),
            _divider(),
            _Stat(
              label: 'Time',
              value: time,
              icon: '⏱️',
            ),
            _divider(),
            _Stat(
              label: 'Level',
              value: difficulty.label,
              icon: difficulty.emoji,
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
      height: 32,
      width: 1,
      color: const Color(0xFFE0E0E0),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  final String icon;

  const _Stat({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF3A3897),
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            color: Color(0xFF9E9E9E),
          ),
        ),
      ],
    );
  }
}
