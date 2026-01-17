import 'package:code/models/card_model.dart';

enum GamePhase {
  untap,
  upkeep,
  draw,
  preCombatMain,
  combat,
  postCombatMain,
  ending
}

class Player {
  final String id;
  final String name;
  int health;
  int maxMana;
  int currentMana;
  List<GameCard> deck;
  List<GameCard> hand;
  List<GameCard> board;
  List<GameCard> graveyard;

  Player({
    required this.id,
    required this.name,
    this.health = 20,
    this.maxMana = 0,
    this.currentMana = 0,
    List<GameCard>? deck,
    List<GameCard>? hand,
    List<GameCard>? board,
    List<GameCard>? graveyard,
  }) : deck = deck ?? [],
       hand = hand ?? [],
       board = board ?? [],
       graveyard = graveyard ?? [];
}

class GameState {
  final String matchId;
  final Player player1;
  final Player player2;
  GamePhase currentPhase;
  int turnCount;
  String activePlayerId;
  String? winnerId;

  GameState({
    required this.matchId,
    required this.player1,
    required this.player2,
    this.currentPhase = GamePhase.untap,
    this.turnCount = 1,
    required this.activePlayerId,
    this.winnerId,
  });

  Player get activePlayer => activePlayerId == player1.id ? player1 : player2;
  Player get opponentPlayer => activePlayerId == player1.id ? player2 : player1;
  
  bool get isGameOver => winnerId != null;
}
