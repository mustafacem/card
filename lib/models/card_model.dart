import 'package:uuid/uuid.dart';

enum CardRarity { common, rare, legendary }

class GameCard {
  final String id;
  final String name;
  final String description;
  final int manaCost;
  final int attack;
  final int maxHealth;
  int currentHealth;
  final String imageUrl;
  final CardRarity rarity;
  
  // Game State Properties
  bool isTapped;
  bool canAttack; // Summoning sickness check
  String ownerId; // Player ID

  GameCard({
    String? id,
    required this.name,
    required this.description,
    required this.manaCost,
    required this.attack,
    required this.maxHealth,
    required this.imageUrl,
    this.rarity = CardRarity.common,
    this.ownerId = '',
    this.isTapped = false,
    this.canAttack = false,
  }) : id = id ?? const Uuid().v4(),
       currentHealth = maxHealth;

  bool get isDead => currentHealth <= 0;
  bool get isShattered => currentHealth <= (maxHealth / 2);

  void takeDamage(int amount) {
    currentHealth -= amount;
  }

  void heal(int amount) {
    currentHealth = (currentHealth + amount).clamp(0, maxHealth);
  }

  GameCard copyWith({
    String? ownerId,
    bool? isTapped,
    bool? canAttack,
    int? currentHealth,
  }) {
    return GameCard(
      id: id,
      name: name,
      description: description,
      manaCost: manaCost,
      attack: attack,
      maxHealth: maxHealth,
      imageUrl: imageUrl,
      rarity: rarity,
      ownerId: ownerId ?? this.ownerId,
      isTapped: isTapped ?? this.isTapped,
      canAttack: canAttack ?? this.canAttack,
    )..currentHealth = currentHealth ?? this.currentHealth;
  }
}
