import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:code/providers/game_provider.dart';
import 'package:code/models/game_state.dart';
import 'package:code/models/card_model.dart';
import 'package:code/widgets/game/card_widget.dart';
import 'package:flutter_animate/flutter_animate.dart';

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameProvider>();
    final state = game.state;
    final isMyTurn = state.activePlayerId == state.player1.id;

    return Scaffold(
      backgroundColor: Colors.black87,
      body: Column(
        children: [
          // Opponent Area (Top)
          Expanded(
            flex: 2,
            child: _buildOpponentArea(context, state.player2),
          ),
          
          // Battlefield (Middle)
          Expanded(
            flex: 4,
            child: Row(
              children: [
                 // Opponent Side
                 Expanded(
                   child: Column(
                     children: [
                       Expanded(child: _buildBoardRow(context, state.player2, false)),
                       const Divider(color: Colors.white24, height: 1),
                       Expanded(child: _buildBoardRow(context, state.player1, true)),
                     ],
                   ),
                 ),
                 // Phase Indicator
                 SizedBox(
                   width: 60,
                   child: _buildPhaseIndicator(context, state.currentPhase),
                 )
              ],
            ),
          ),

          // Player Area (Bottom)
          Expanded(
            flex: 3,
            child: _buildPlayerArea(context, state.player1, isMyTurn),
          ),
        ],
      ),
      floatingActionButton: isMyTurn 
        ? FloatingActionButton(
            onPressed: () => context.read<GameProvider>().nextPhase(),
            child: const Icon(Icons.arrow_forward),
          )
        : null,
    );
  }

  Widget _buildOpponentArea(BuildContext context, Player player) {
    return Container(
      color: Colors.black54,
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Avatar / HP (Drag Target for Face Attack)
          DragTarget<GameCard>(
            onAccept: (attacker) {
              context.read<GameProvider>().attack(attacker, player);
            },
            builder: (context, candidates, rejects) {
              return CircleAvatar(
                radius: 30,
                backgroundColor: candidates.isNotEmpty ? Colors.red : Colors.red[900],
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.person, color: Colors.white),
                    Text('${player.health}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              );
            },
          ),
          // Hand (Facedown)
          Row(
            children: List.generate(player.hand.length, (index) => 
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                width: 40, height: 60, 
                color: Colors.brown,
                child: const Center(child: Icon(Icons.diamond, size: 12, color: Colors.white54)),
              )
            ),
          ),
          // Mana
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.bolt, color: Colors.blue),
              Text('${player.currentMana}/${player.maxMana}', style: const TextStyle(color: Colors.white)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerArea(BuildContext context, Player player, bool isMyTurn) {
    return Container(
      color: Colors.black54,
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          // Stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(player.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  const Icon(Icons.bolt, color: Colors.blue),
                  Text(' ${player.currentMana}/${player.maxMana} ', style: const TextStyle(color: Colors.white)),
                  const Icon(Icons.favorite, color: Colors.red),
                  Text(' ${player.health} ', style: const TextStyle(color: Colors.white)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Hand
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: player.hand.length,
              itemBuilder: (context, index) {
                final card = player.hand[index];
                final canPlay = isMyTurn && 
                                (context.read<GameProvider>().state.currentPhase == GamePhase.preCombatMain || 
                                 context.read<GameProvider>().state.currentPhase == GamePhase.postCombatMain) &&
                                player.currentMana >= card.manaCost;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: GestureDetector(
                    onTap: canPlay ? () => context.read<GameProvider>().playCard(card) : null,
                    child: GameCardWidget(card: card, isPlayable: canPlay)
                        .animate(target: canPlay ? 1 : 0)
                        .scale(begin: const Offset(1, 1), end: const Offset(1.1, 1.1), duration: 200.ms),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBoardRow(BuildContext context, Player player, bool isMe) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      color: isMe ? Colors.blue.withOpacity(0.1) : Colors.red.withOpacity(0.1),
      child: Wrap(
        alignment: WrapAlignment.center,
        children: player.board.map((card) {
          if (isMe) {
            // My cards are draggables (Attackers)
            return Draggable<GameCard>(
              data: card,
              feedback: Opacity(opacity: 0.7, child: GameCardWidget(card: card)),
              childWhenDragging: Opacity(opacity: 0.3, child: GameCardWidget(card: card)),
              child: GameCardWidget(card: card),
            );
          } else {
            // Enemy cards are targets
            return DragTarget<GameCard>(
              onAccept: (attacker) {
                context.read<GameProvider>().attack(attacker, card);
              },
              builder: (context, candidates, rejects) {
                return GameCardWidget(card: card)
                    .animate(target: candidates.isNotEmpty ? 1 : 0)
                    .shake(duration: 300.ms); // Visual feedback when targeted
              },
            );
          }
        }).toList(),
      ),
    );
  }

  Widget _buildPhaseIndicator(BuildContext context, GamePhase phase) {
    final phases = GamePhase.values;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: phases.map((p) {
        final isActive = p == phase;
        return Container(
          margin: const EdgeInsets.symmetric(vertical: 2),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isActive ? Colors.green : Colors.grey[900],
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            p.name.substring(0, 3).toUpperCase(),
            style: TextStyle(
              fontSize: 10, 
              color: isActive ? Colors.white : Colors.grey,
              fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        );
      }).toList(),
    );
  }
}
