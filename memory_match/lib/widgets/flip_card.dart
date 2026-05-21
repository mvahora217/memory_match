import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/memory_card.dart';

// Fixed set of back-face colours — assigned randomly at shuffle time, NOT by card id
const _backColors = [
  Color(0xFF6C63FF),
  Color(0xFFFA8231),
  Color(0xFF43E97B),
  Color(0xFFFC5C7D),
  Color(0xFF4FC3F7),
  Color(0xFFFFD700),
  Color(0xFFBA68C8),
  Color(0xFF26C6DA),
  Color(0xFFFF7043),
  Color(0xFF66BB6A),
];

class FlipCard extends StatefulWidget {
  final MemoryCard card;
  final VoidCallback onTap;
  // Each card position gets a fixed random colour index (0-9)
  final int colorIndex;

  const FlipCard({
    super.key,
    required this.card,
    required this.onTap,
    required this.colorIndex,
  });

  @override
  State<FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<FlipCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );

    if (widget.card.isFlipped || widget.card.isMatched) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(FlipCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldBeFlipped = widget.card.isFlipped || widget.card.isMatched;
    final wasFlipped = oldWidget.card.isFlipped || oldWidget.card.isMatched;

    if (shouldBeFlipped && !wasFlipped) {
      _controller.forward();
    } else if (!shouldBeFlipped && wasFlipped) {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // All card backs use the SAME single purple colour — no hints!
    const backColor = Color(0xFF6C63FF);
    // Matched front highlight uses a fixed green
    const matchColor = Color(0xFF43E97B);

    return GestureDetector(
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final angle = _animation.value * math.pi;
          final isFront = angle > (math.pi / 2);

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: isFront
                ? Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()..rotateY(math.pi),
              child: _FrontFace(
                card: widget.card,
                matchColor: matchColor,
              ),
            )
                : const _BackFace(color: backColor),
          );
        },
      ),
    );
  }
}

class _BackFace extends StatelessWidget {
  final Color color;
  const _BackFace({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '?',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ),
    );
  }
}

class _FrontFace extends StatelessWidget {
  final MemoryCard card;
  final Color matchColor;

  const _FrontFace({required this.card, required this.matchColor});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: card.isMatched ? matchColor.withOpacity(0.15) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: card.isMatched ? matchColor : const Color(0xFFDDDDDD),
          width: card.isMatched ? 3 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: card.isMatched
                ? matchColor.withOpacity(0.3)
                : Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  card.emoji,
                  style: const TextStyle(fontSize: 36),
                ),
                const SizedBox(height: 4),
                Text(
                  card.label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          if (card.isMatched)
            Positioned(
              top: 6,
              right: 6,
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: matchColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Colors.white,
                  size: 12,
                ),
              ),
            ),
        ],
      ),
    );
  }
}