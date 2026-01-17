import 'package:flutter/material.dart';
import 'package:code/models/card_model.dart';
import 'package:flutter_animate/flutter_animate.dart';

class GameCardWidget extends StatelessWidget {
  final GameCard card;
  final bool isPlayable;
  final VoidCallback? onTap;

  const GameCardWidget({
    super.key,
    required this.card,
    this.isPlayable = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Shatter effect if health <= max/2
    final isShattered = card.isShattered;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedRotation(
        turns: card.isTapped ? 0.25 : 0,
        duration: const Duration(milliseconds: 300),
        child: Container(
          width: 80,
          height: 120,
          margin: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.grey[800],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isPlayable ? Colors.green : (card.canAttack ? Colors.red : Colors.black),
              width: isPlayable || card.canAttack ? 2 : 1,
            ),
            boxShadow: [
              if (isPlayable)
                BoxShadow(color: Colors.green.withOpacity(0.5), blurRadius: 10, spreadRadius: 2),
            ],
          ),
          child: Stack(
            children: [
              // Image Placeholder
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(card.imageUrl, fit: BoxFit.cover, errorBuilder: (_,__,___) => Container(color: Colors.grey)),
                ),
              ),
              // Stats
              Positioned(
                top: 4,
                left: 4,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.blue,
                  child: Text('${card.manaCost}', style: const TextStyle(fontSize: 12, color: Colors.white)),
                ),
              ),
              Positioned(
                bottom: 4,
                left: 4,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.orange,
                  child: Text('${card.attack}', style: const TextStyle(fontSize: 12, color: Colors.white)),
                ),
              ),
              Positioned(
                bottom: 4,
                right: 4,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: isShattered ? Colors.red.withOpacity(0.8) : Colors.red,
                  child: Text('${card.currentHealth}', style: const TextStyle(fontSize: 12, color: Colors.white)),
                ),
              ),
              // Shatter Visual
              if (isShattered)
                Positioned.fill(
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white.withOpacity(0.3)),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.transparent,
                            Colors.white.withOpacity(0.1),
                            Colors.transparent,
                          ],
                          stops: const [0.4, 0.5, 0.6],
                        ),
                      ),
                    ).animate(onPlay: (c) => c.loop()).shimmer(duration: 2.seconds),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
