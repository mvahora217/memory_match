import 'package:flutter/material.dart';
import '../models/memory_card.dart';
import 'flip_card.dart';

class CardGrid extends StatelessWidget {
  final List<MemoryCard> cards;
  final int columns;
  final void Function(int index) onCardTap;

  const CardGrid({
    super.key,
    required this.cards,
    required this.columns,
    required this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: GridView.builder(
        physics: const BouncingScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
          childAspectRatio: 0.85,
        ),
        itemCount: cards.length,
        itemBuilder: (context, index) {
          final card = cards[index];
          return FlipCard(
            card: card,
            colorIndex: index,
            onTap: () => onCardTap(index),
          );
        },
      ),
    );
  }
}