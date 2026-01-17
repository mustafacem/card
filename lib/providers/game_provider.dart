import 'package:flutter/material.dart';
import 'package:code/models/card_model.dart';
import 'package:code/models/game_state.dart';
import 'package:uuid/uuid.dart';
import 'dart:math';

class GameProvider extends ChangeNotifier {
  late GameState _state;
  
  GameState get state => _state;

  // Initialize a new game
  void startGame(Player p1, Player p2) {
    // Shuffle decks
    p1.deck.shuffle();
    p2.deck.shuffle();

    // Draw initial hands (7 cards)
    for (int i = 0; i < 7; i++) {
      if (p1.deck.isNotEmpty) p1.hand.add(p1.deck.removeLast());
      if (p2.deck.isNotEmpty) p2.hand.add(p2.deck.removeLast());
    }

    _state = GameState(
      matchId: const Uuid().v4(),
      player1: p1,
      player2: p2,
      activePlayerId: p1.id, // Randomize in real game
      currentPhase: GamePhase.untap,
    );
    notifyListeners();
  }

  // Phase Management
  void nextPhase() {
    if (_state.isGameOver) return;

    switch (_state.currentPhase) {
      case GamePhase.untap:
        _performUntap();
        _state.currentPhase = GamePhase.upkeep;
        break;
      case GamePhase.upkeep:
        _performUpkeep();
        _state.currentPhase = GamePhase.draw;
        break;
      case GamePhase.draw:
        _performDraw();
        _state.currentPhase = GamePhase.preCombatMain;
        break;
      case GamePhase.preCombatMain:
        _state.currentPhase = GamePhase.combat;
        break;
      case GamePhase.combat:
        // Combat logic is complex, usually has sub-phases (declare attackers, declare blockers)
        // Simplified for now: End combat
        _state.currentPhase = GamePhase.postCombatMain;
        break;
      case GamePhase.postCombatMain:
        _state.currentPhase = GamePhase.ending;
        break;
      case GamePhase.ending:
        _performEnding();
        _state.currentPhase = GamePhase.untap; // Next turn
        _switchTurn();
        break;
    }
    notifyListeners();
  }

  void _performUntap() {
    for (var card in _state.activePlayer.board) {
      card.isTapped = false;
      card.canAttack = true; // Remove summoning sickness if applicable (simplified)
    }
    // Update Mana (Reset or Add?)
    // In Magic, lands produce mana. Here we might use Hearthstone style (automatic mana) or Magic style (lands).
    // Prompt implied "Mana" but not explicitly lands. I'll assume simplified Hearthstone-style mana for mobile UX.
    // "Mana" listed as feature.
    // Let's go with: Max Mana increases by 1 each turn up to 10, refill on untap.
    if (_state.activePlayer.maxMana < 10) {
      _state.activePlayer.maxMana++;
    }
    _state.activePlayer.currentMana = _state.activePlayer.maxMana;
  }

  void _performUpkeep() {
    // Trigger upkeep effects
  }

  void _performDraw() {
    if (_state.activePlayer.deck.isNotEmpty) {
      _state.activePlayer.hand.add(_state.activePlayer.deck.removeLast());
    } else {
      // Mill out - loss condition?
      _state.activePlayer.health = 0;
      checkWinCondition();
    }
  }

  void _performEnding() {
    // Cleanup
    for (var card in _state.activePlayer.board) {
      card.currentHealth = card.maxHealth; // Heal at end of turn (Hearthstone style? Or Magic damage persists? Magic damage clears.)
      // Magic: Damage clears at end of turn.
    }
  }

  void _switchTurn() {
    _state.activePlayerId = _state.activePlayerId == _state.player1.id 
        ? _state.player2.id 
        : _state.player1.id;
    _state.turnCount++;
  }

  // Actions
  bool playCard(GameCard card) {
    if (_state.currentPhase != GamePhase.preCombatMain && _state.currentPhase != GamePhase.postCombatMain) {
      return false; // Can only play in Main phases
    }
    
    if (_state.activePlayer.currentMana >= card.manaCost) {
      _state.activePlayer.currentMana -= card.manaCost;
      _state.activePlayer.hand.remove(card);
      
      // Summoning Sickness: cannot attack unless it has Haste (default no haste)
      card.canAttack = false; 
      card.ownerId = _state.activePlayerId;
      
      _state.activePlayer.board.add(card);
      notifyListeners();
      return true;
    }
    return false;
  }

  void attack(GameCard attacker, dynamic target) {
    if (_state.currentPhase != GamePhase.combat) return;
    if (attacker.isTapped || !attacker.canAttack) return;

    attacker.isTapped = true;

    if (target is Player) {
      target.health -= attacker.attack;
    } else if (target is GameCard) {
      // Fight
      target.takeDamage(attacker.attack);
      attacker.takeDamage(target.attack);
      
      if (target.isDead) {
        _state.opponentPlayer.board.remove(target);
        _state.opponentPlayer.graveyard.add(target);
      }
      if (attacker.isDead) {
        _state.activePlayer.board.remove(attacker);
        _state.activePlayer.graveyard.add(attacker);
      }
    }
    
    checkWinCondition();
    notifyListeners();
  }

  void checkWinCondition() {
    if (_state.player1.health <= 0) {
      _state.winnerId = _state.player2.id;
    } else if (_state.player2.health <= 0) {
      _state.winnerId = _state.player1.id;
    }
  }

  // AI Hook
  Future<void> runAI() async {
    // Simplified Minimax logic would go here
    // For now, random moves
    if (_state.activePlayer.id == 'ai') {
        // AI Turn Logic
        nextPhase(); // Untap -> Upkeep
        await Future.delayed(const Duration(milliseconds: 500));
        nextPhase(); // Upkeep -> Draw
        await Future.delayed(const Duration(milliseconds: 500));
        nextPhase(); // Draw -> Main1
        
        // Play cards
        var playable = _state.activePlayer.hand.where((c) => c.manaCost <= _state.activePlayer.currentMana).toList();
        for (var card in playable) {
           playCard(card);
           await Future.delayed(const Duration(milliseconds: 500));
        }

        nextPhase(); // Main1 -> Combat
        
        // Attack
        var attackers = _state.activePlayer.board.where((c) => !c.isTapped && c.canAttack).toList();
        for (var card in attackers) {
           attack(card, _state.player1); // Face is the place
           await Future.delayed(const Duration(milliseconds: 500));
        }

        nextPhase(); // Combat -> Main2
        nextPhase(); // Main2 -> End
        nextPhase(); // End -> Untap (Switch Turn)
    }
  }
}
