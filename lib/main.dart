import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:code/providers/game_provider.dart';
import 'package:code/screens/game_screen.dart';
import 'package:code/models/card_model.dart';
import 'package:code/models/game_state.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GameProvider()),
      ],
      child: const CardGameApp(),
    ),
  );
}

class CardGameApp extends StatelessWidget {
  const CardGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gemini Card Game',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const GameSetupScreen(),
    );
  }
}

class GameSetupScreen extends StatelessWidget {
  const GameSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            // Setup Mock Game
            final p1 = Player(
              id: 'p1', 
              name: 'Hero', 
              deck: List.generate(20, (i) => GameCard(
                name: 'Soldier $i', 
                description: 'A brave soldier',
                manaCost: 1 + (i % 3), 
                attack: 1 + (i % 3), 
                maxHealth: 1 + (i % 3),
                imageUrl: 'https://placehold.co/150x200/png',
              ))
            );
            final p2 = Player(
              id: 'ai', 
              name: 'Bot', 
              deck: List.generate(20, (i) => GameCard(
                name: 'Goblin $i', 
                description: 'A nasty goblin',
                manaCost: 1 + (i % 3), 
                attack: 1 + (i % 3), 
                maxHealth: 1 + (i % 3),
                imageUrl: 'https://placehold.co/150x200/red/png',
              ))
            );

            context.read<GameProvider>().startGame(p1, p2);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen()));
          },
          child: const Text('Start Game vs AI'),
        ),
      ),
    );
  }
}