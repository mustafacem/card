# Project GEMINI - Card Game

## Overview
A cross-platform (PC, Android, Mobile) card game inspired by Magic: The Gathering.
Features online play, solo vs AI (Minimax), deck building, and a rich fantasy UI.

## Tech Stack
- **Framework**: Flutter (Dart)
- **State Management**: Provider
- **Animations**: flutter_animate
- **Icons**: font_awesome_flutter, cupertino_icons
- **Backend (Mock/Planned)**: Local Services with potential for Firebase integration.

## Architecture
- **Layered Architecture**:
  - `presentation`: Widgets, Screens, Providers
  - `domain`: Models, Game Logic (Entities)
  - `data`: Repositories, Data Sources (Mock/Local)

## Game Mechanics
- **Phases**: Beginning (Untap, Upkeep, Draw), Precombat Main, Combat, Postcombat Main, Ending.
- **Entities**: Player, Card (Creature only, no Spells), GameState.
- **Combat**: Attacker declares attacks, Defender declares blocks (simplified or target-based as requested).
  - *Note*: User requested "selecting targets" for attacks.
- **Win Condition**: Reduce opponent HP to 0.

## Roadmap
1. [x] Project Initialization
2. [ ] Core Models & Game State
3. [ ] UI Shell (Home, Navigation)
4. [ ] Game Board UI
5. [ ] Game Logic Implementation (Phases, Combat)
6. [ ] Minimax AI
7. [ ] Polish (Animations, Sound)
