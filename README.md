# Game Mania

Game Mania is a Flutter arcade collection that bundles several classic and casual games into one Android app. It includes board games, race games, a reaction duel, and a minesweeper-style challenge, all wrapped in a single Material 3 interface.

## What It Does

The app gives you:

- a game hub with a responsive card layout
- per-game setup screens for choosing players
- separate play screens for each game
- local in-app stats for plays, wins, and best scores
- smooth board movement and simple animated transitions

Games included:

- Chess
- Checkers
- Ludo Lite
- Snakes & Ladders
- Quick Draw
- Mine Field
- Tic Tac Toe

## Screenshots

The screenshots below are kept intentionally compact so the README stays readable.

### Menu and Setup

![Menu and setup](assets/screenshots/menu_and_setup.png)

### Board Games

![Board games](assets/screenshots/board_games.png)

### Race and Reaction Games

![Race and reaction](assets/screenshots/race_reaction.png)

## How It Is Structured

The project is organized around a few simple ideas:

- `GameDefinition` keeps the home screen data-driven so each game can be registered in one place.
- `GameRecords` stores local stats for each game.
- Each game is its own `StatefulWidget`, which keeps the rules isolated and easier to maintain.
- The home page uses `LayoutBuilder` and `GridView` so the card layout adapts to different screen widths.
- Board-style games use `GridView`, `Stack`, and animation widgets to render tokens, tiles, and highlights.
- Timed games like Quick Draw use `Timer`, while step-by-step movement uses `Future.delayed`.

## Design Notes

The UI is built to feel like a friendly arcade rather than a plain utility app:

- Material 3 theme with a seeded color scheme
- card-based home screen with clear categories
- large, touch-friendly buttons for mobile use
- color-coded boards for different game types
- compact stat chips so progress stays visible
- subtle animations instead of heavy transitions

## How the Games Work

- Chess: full piece movement, checks, checkmate, castling, en passant, and promotion.
- Checkers: diagonal movement, captures, and king promotion.
- Ludo Lite: a simplified token race with captures and a home lane.
- Snakes & Ladders: serpentine board numbering, snakes, ladders, and win detection.
- Quick Draw: random delay, then first valid shot wins.
- Mine Field: first tap is safe, mines are placed after the first move, and zero-cells flood-fill outward.
- Tic Tac Toe: classic 3x3 win checking with round tracking.

## How To Use

### Run From Source

1. Install Flutter and Android Studio.
2. Open this project in the Flutter SDK environment.
3. Run:

```bash
flutter pub get
flutter run
```

### Install the APK

If you only want to try the app on an Android phone:

1. Download the APK from the repo.
2. Copy it to your Android device.
3. Allow installs from unknown sources if Android asks.
4. Open the APK and install it.

APK file:

- [GameMania-release.apk](apk/GameMania-release.apk)

## Build Your Own APK

To generate a fresh Android build:

```bash
flutter build apk --release
```

The output APK is created at:

`build/app/outputs/flutter-apk/app-release.apk`

If you want a Play Store ready build instead, use:

```bash
flutter build appbundle
```

## Project Structure

```text
lib/main.dart                 # All game UI and logic
android/                      # Android Flutter project files
assets/screenshots/           # Compressed README screenshots
apk/GameMania-release.apk     # Installable Android APK
```

## Notes

- Stats are stored only in memory, so they reset when the app restarts.
- The APK is intended for direct device installation and testing.
- If you want, the app icon, package name, and release signing can be customized next.
