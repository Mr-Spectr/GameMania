import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const GameManiaApp());
}

class GameManiaApp extends StatelessWidget {
  const GameManiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Game Mania',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF006D77),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5FAFB),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
        ),
      ),
      home: const GameManiaHomePage(),
    );
  }
}

class Position {
  const Position(this.row, this.col);

  final int row;
  final int col;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Position && other.row == row && other.col == col;
  }

  @override
  int get hashCode => Object.hash(row, col);
}

class GameRecord {
  int plays = 0;
  int bestScore = 0;
  String bestBy = '-';
  final Map<String, int> wins = <String, int>{};

  String topWinnerLabel() {
    if (wins.isEmpty) return 'No winner yet';
    String name = wins.keys.first;
    int count = wins[name] ?? 0;
    for (final MapEntry<String, int> e in wins.entries) {
      if (e.value > count) {
        name = e.key;
        count = e.value;
      }
    }
    return '$name ($count wins)';
  }
}

class GameRecords {
  final Map<String, GameRecord> _records = <String, GameRecord>{};

  GameRecord of(String gameId) {
    return _records.putIfAbsent(gameId, GameRecord.new);
  }

  void registerPlay(String gameId) {
    of(gameId).plays++;
  }

  void registerScore(String gameId, int score, String by) {
    final GameRecord record = of(gameId);
    if (score > record.bestScore) {
      record.bestScore = score;
      record.bestBy = by;
    }
  }

  void registerWin(String gameId, String winner, {int score = 0}) {
    final GameRecord record = of(gameId);
    record.plays++;
    record.wins[winner] = (record.wins[winner] ?? 0) + 1;
    if (score > record.bestScore) {
      record.bestScore = score;
      record.bestBy = winner;
    }
  }
}

typedef GameBuilder = Widget Function(int players, GameRecords records);

class GameDefinition {
  const GameDefinition({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.minPlayers,
    required this.maxPlayers,
    required this.builder,
  });

  final String id;
  final String name;
  final IconData icon;
  final String description;
  final int minPlayers;
  final int maxPlayers;
  final GameBuilder builder;
}

class GameManiaHomePage extends StatefulWidget {
  const GameManiaHomePage({super.key});

  @override
  State<GameManiaHomePage> createState() => _GameManiaHomePageState();
}

class _GameManiaHomePageState extends State<GameManiaHomePage> {
  final GameRecords records = GameRecords();

  late final List<GameDefinition> games = <GameDefinition>[
    GameDefinition(
      id: 'chess',
      name: 'Chess',
      icon: Icons.emoji_events,
      description: 'Classic strategy board game with full rules.',
      minPlayers: 2,
      maxPlayers: 2,
      builder: (int players, GameRecords rec) => ChessGamePage(records: rec),
    ),
    GameDefinition(
      id: 'checkers',
      name: 'Checkers',
      icon: Icons.circle_outlined,
      description: 'Diagonal movement, captures, and king promotion.',
      minPlayers: 2,
      maxPlayers: 2,
      builder: (int players, GameRecords rec) => CheckersGamePage(records: rec),
    ),
    GameDefinition(
      id: 'ludo_lite',
      name: 'Ludo Lite',
      icon: Icons.casino,
      description: 'Fast token race with dice, captures, and turn logic.',
      minPlayers: 2,
      maxPlayers: 4,
      builder: (int players, GameRecords rec) =>
          LudoLitePage(players: players, records: rec),
    ),
    GameDefinition(
      id: 'snakes_ladders',
      name: 'Snakes & Ladders',
      icon: Icons.call_split,
      description: 'Roll dice, climb ladders, avoid snakes.',
      minPlayers: 2,
      maxPlayers: 4,
      builder: (int players, GameRecords rec) =>
          SnakesAndLaddersPage(players: players, records: rec),
    ),
    GameDefinition(
      id: 'quick_draw',
      name: 'Quick Draw',
      icon: Icons.flash_on,
      description: 'Reaction shooting duel, first to shoot wins round.',
      minPlayers: 2,
      maxPlayers: 2,
      builder: (int players, GameRecords rec) => QuickDrawPage(records: rec),
    ),
    GameDefinition(
      id: 'minesweeper',
      name: 'Mine Field',
      icon: Icons.warning_amber_rounded,
      description: 'Reveal safe cells, avoid mines, and beat high score.',
      minPlayers: 1,
      maxPlayers: 1,
      builder: (int players, GameRecords rec) => MinesweeperPage(records: rec),
    ),
    GameDefinition(
      id: 'tic_tac_toe',
      name: 'Tic Tac Toe',
      icon: Icons.grid_3x3,
      description: 'Quick 3x3 multiplayer classic.',
      minPlayers: 2,
      maxPlayers: 2,
      builder: (int players, GameRecords rec) => TicTacToePage(records: rec),
    ),
  ];

  static const List<List<Color>> _cardGradients = <List<Color>>[
    <Color>[Color(0xFF006D77), Color(0xFF83C5BE)],
    <Color>[Color(0xFF1D3557), Color(0xFF457B9D)],
    <Color>[Color(0xFFE76F51), Color(0xFFF4A261)],
    <Color>[Color(0xFF2A9D8F), Color(0xFFA8DADC)],
    <Color>[Color(0xFFB23A48), Color(0xFFE76F51)],
    <Color>[Color(0xFF4E944F), Color(0xFFA7C957)],
    <Color>[Color(0xFF264653), Color(0xFF2A9D8F)],
  ];

  static const List<List<Color>> _cardShadows = <List<Color>>[
    <Color>[Color(0x44006D77), Color(0x22006D77)],
    <Color>[Color(0x441D3557), Color(0x222A9D8F)],
    <Color>[Color(0x44E76F51), Color(0x22F4A261)],
    <Color>[Color(0x442A9D8F), Color(0x2283C5BE)],
    <Color>[Color(0x44B23A48), Color(0x22E76F51)],
    <Color>[Color(0x444E944F), Color(0x22A7C957)],
    <Color>[Color(0x44264653), Color(0x222A9D8F)],
  ];

  LinearGradient _gradientFor(int index) {
    final List<Color> colors = _cardGradients[index % _cardGradients.length];
    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: colors,
    );
  }

  List<BoxShadow> _shadowFor(int index) {
    final List<Color> colors = _cardShadows[index % _cardShadows.length];
    return <BoxShadow>[
      BoxShadow(
        color: colors.first,
        blurRadius: 24,
        offset: const Offset(0, 12),
      ),
      BoxShadow(
        color: colors.last,
        blurRadius: 40,
        offset: const Offset(0, 18),
      ),
    ];
  }

  Widget _chip({
    required String label,
    required IconData icon,
    Color? backgroundColor,
    Color? foregroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: Colors.white.withOpacity(0.22),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: foregroundColor ?? Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: foregroundColor ?? Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF173A40),
          ),
    );
  }

  Widget _buildDashStrip() {
    const List<Color> colors = <Color>[
      Color(0xFF006D77),
      Color(0xFF2A9D8F),
      Color(0xFFE76F51),
      Color(0xFFF4A261),
      Color(0xFF457B9D),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(colors.length, (int index) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: 16 + (index * 6),
          height: 7,
          decoration: BoxDecoration(
            color: colors[index].withOpacity(0.95),
            borderRadius: BorderRadius.circular(999),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: colors[index].withOpacity(0.35),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildGameCard(
    BuildContext context,
    GameDefinition game,
    GameRecord record,
    int index,
  ) {
    final LinearGradient gradient = _gradientFor(index);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => GameSetupPage(
                game: game,
                records: records,
              ),
            ),
          );
          setState(() {});
        },
        borderRadius: BorderRadius.circular(28),
        child: Ink(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(28),
            boxShadow: _shadowFor(index),
          ),
          child: Stack(
            children: <Widget>[
              Positioned(
                left: -18,
                top: -18,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.11),
                  ),
                ),
              ),
              Positioned(
                right: -20,
                bottom: -20,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withOpacity(0.06),
                  ),
                ),
              ),
              Positioned(
                right: 14,
                top: 14,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.22),
                    ),
                  ),
                  child: Text(
                    game.id == 'chess'
                        ? 'Board'
                        : game.id == 'checkers'
                            ? 'Classic'
                            : game.id == 'ludo_lite'
                                ? 'Race'
                                : game.id == 'snakes_ladders'
                                    ? 'Dice'
                                    : game.id == 'quick_draw'
                                        ? 'Duel'
                                        : game.id == 'minesweeper'
                                            ? 'Logic'
                                            : 'Fast',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                top: 14,
                child: _chip(
                  label: '${game.minPlayers}-${game.maxPlayers} players',
                  icon: Icons.people_alt_rounded,
                  backgroundColor: Colors.white.withOpacity(0.16),
                  foregroundColor: Colors.white,
                ),
              ),
              Positioned(
                right: 12,
                top: 92,
                child: Icon(
                  game.icon,
                  size: 96,
                  color: Colors.white.withOpacity(0.14),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 74, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      height: 8,
                      width: 56,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.28),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      game.name,
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      game.description,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.25,
                        color: Colors.white.withOpacity(0.92),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        _chip(
                          label: 'Plays ${record.plays}',
                          icon: Icons.play_arrow_rounded,
                          backgroundColor: Colors.white.withOpacity(0.14),
                          foregroundColor: Colors.white,
                        ),
                        _chip(
                          label: 'Best ${record.bestScore}',
                          icon: Icons.emoji_events_rounded,
                          backgroundColor: Colors.white.withOpacity(0.14),
                          foregroundColor: Colors.white,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: 0.72,
                        minHeight: 6,
                        backgroundColor: Colors.white.withOpacity(0.18),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.white.withOpacity(0.88),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: <Widget>[
                        Text(
                          'Tap to open',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.92),
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int totalPlays = games.fold<int>(
      0,
      (int sum, GameDefinition game) => sum + records.of(game.id).plays,
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFFF7FBFC),
              Color(0xFFE6F6F4),
              Color(0xFFFDF7F2),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: <Widget>[
              Positioned(
                left: -70,
                top: -55,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF006D77).withOpacity(0.10),
                  ),
                ),
              ),
              Positioned(
                right: -85,
                top: 120,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFE76F51).withOpacity(0.10),
                  ),
                ),
              ),
              Positioned(
                right: -30,
                bottom: -40,
                child: Container(
                  width: 240,
                  height: 240,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF2A9D8F).withOpacity(0.09),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: 0,
                right: 0,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 0.15,
                    child: Column(
                      children: List<Widget>.generate(
                        6,
                        (int row) => Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List<Widget>.generate(
                            8,
                            (int col) => Container(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              width: 12 + ((row + col) % 3) * 6,
                              height: 4,
                              decoration: BoxDecoration(
                                color: (row + col).isEven
                                    ? const Color(0xFF083344)
                                    : const Color(0xFFB23A48),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final int crossAxisCount = constraints.maxWidth > 1100
                      ? 4
                      : constraints.maxWidth > 820
                          ? 3
                          : constraints.maxWidth > 540
                              ? 2
                              : 1;
                  final double cardAspectRatio = constraints.maxWidth > 1100
                      ? 0.92
                      : constraints.maxWidth > 820
                          ? 0.90
                          : 0.88;

                  return CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: <Widget>[
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              _buildDashStrip(),
                              const SizedBox(height: 12),
                              Row(
                                children: <Widget>[
                                  _sectionLabel(context, 'Pick your game'),
                                  const Spacer(),
                                  Text(
                                    '${games.length} picks',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: const Color(0xFF4F7C7B),
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
                        sliver: SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            childAspectRatio: cardAspectRatio,
                          ),
                          delegate: SliverChildBuilderDelegate(
                            (BuildContext context, int index) {
                              final GameDefinition game = games[index];
                              final GameRecord record = records.of(game.id);
                              return _buildGameCard(
                                context,
                                game,
                                record,
                                index,
                              );
                            },
                            childCount: games.length,
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                        sliver: SliverToBoxAdapter(
                          child: Row(
                            children: <Widget>[
                              _chip(
                                label: '$totalPlays total plays',
                                icon: Icons.leaderboard_rounded,
                                backgroundColor: const Color(0xFF083344),
                                foregroundColor: Colors.white,
                              ),
                              const SizedBox(width: 10),
                              _chip(
                                label: 'Arcade mode',
                                icon: Icons.auto_awesome_rounded,
                                backgroundColor: const Color(0xFF0F766E),
                                foregroundColor: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GameSetupPage extends StatefulWidget {
  const GameSetupPage({
    super.key,
    required this.game,
    required this.records,
  });

  final GameDefinition game;
  final GameRecords records;

  @override
  State<GameSetupPage> createState() => _GameSetupPageState();
}

class _GameSetupPageState extends State<GameSetupPage> {
  late int players;

  List<Color> get _palette {
    switch (widget.game.id) {
      case 'chess':
        return const <Color>[Color(0xFF083344), Color(0xFF0F766E)];
      case 'checkers':
        return const <Color>[Color(0xFF1D3557), Color(0xFF457B9D)];
      case 'ludo_lite':
        return const <Color>[Color(0xFFD32F2F), Color(0xFFF9A825)];
      case 'snakes_ladders':
        return const <Color>[Color(0xFF2A9D8F), Color(0xFFA8DADC)];
      case 'quick_draw':
        return const <Color>[Color(0xFF4E944F), Color(0xFFA7C957)];
      case 'minesweeper':
        return const <Color>[Color(0xFFB23A48), Color(0xFFE76F51)];
      case 'tic_tac_toe':
        return const <Color>[Color(0xFF264653), Color(0xFF2A9D8F)];
      default:
        return const <Color>[Color(0xFF006D77), Color(0xFF83C5BE)];
    }
  }

  Color get _accent => _palette.first;

  LinearGradient get _gradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: _palette,
      );

  Widget _pill({
    required String label,
    required IconData icon,
    Color? backgroundColor,
    Color? foregroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: foregroundColor ?? Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: foregroundColor ?? Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    players = widget.game.minPlayers;
  }

  @override
  Widget build(BuildContext context) {
    final bool fixedPlayers = widget.game.minPlayers == widget.game.maxPlayers;

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.game.name} Setup'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: const Color(0xFF102A2A),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              _accent.withOpacity(0.06),
              const Color(0xFFF7FBFC),
              _palette.last.withOpacity(0.10),
            ],
          ),
        ),
        child: Stack(
          children: <Widget>[
            Positioned(
              left: -60,
              top: 20,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _accent.withOpacity(0.10),
                ),
              ),
            ),
            Positioned(
              right: -55,
              top: 160,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _palette.last.withOpacity(0.10),
                ),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double cardWidth = min(constraints.maxWidth - 32, 520);

                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: cardWidth),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                gradient: _gradient,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: const <BoxShadow>[
                                  BoxShadow(
                                    color: Color(0x22000000),
                                    blurRadius: 26,
                                    offset: Offset(0, 14),
                                  ),
                                ],
                              ),
                              child: Stack(
                                children: <Widget>[
                                  Positioned(
                                    right: -12,
                                    top: -18,
                                    child: Container(
                                      width: 130,
                                      height: 130,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: Colors.white.withOpacity(0.10),
                                      ),
                                    ),
                                  ),
                                  Row(
                                    children: <Widget>[
                                      Container(
                                        width: 64,
                                        height: 64,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white.withOpacity(0.18),
                                          border: Border.all(
                                            color: Colors.white.withOpacity(0.24),
                                          ),
                                        ),
                                        child: Icon(
                                          widget.game.icon,
                                          color: Colors.white,
                                          size: 34,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              widget.game.name,
                                              style: const TextStyle(
                                                fontSize: 28,
                                                fontWeight: FontWeight.w900,
                                                color: Colors.white,
                                                letterSpacing: -0.6,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Text(
                                              widget.game.description,
                                              style: TextStyle(
                                                color: Colors.white
                                                    .withOpacity(0.92),
                                                fontSize: 13,
                                                height: 1.25,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 92),
                                    child: Wrap(
                                      spacing: 10,
                                      runSpacing: 10,
                                      children: <Widget>[
                                        _pill(
                                          label: '${widget.game.minPlayers}-${widget.game.maxPlayers} players',
                                          icon: Icons.people_alt_rounded,
                                        ),
                                        _pill(
                                          label: fixedPlayers
                                              ? 'Fixed setup'
                                              : 'Custom setup',
                                          icon: Icons.tune_rounded,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.74),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: _accent.withOpacity(0.12),
                                ),
                                boxShadow: const <BoxShadow>[
                                  BoxShadow(
                                    color: Color(0x14000000),
                                    blurRadius: 18,
                                    offset: Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Icon(
                                        Icons.groups_rounded,
                                        color: _accent,
                                      ),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'Number of Players',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  if (fixedPlayers)
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: <Color>[
                                            _accent.withOpacity(0.12),
                                            _palette.last.withOpacity(0.12),
                                          ],
                                        ),
                                        borderRadius:
                                            BorderRadius.circular(18),
                                      ),
                                      child: Text(
                                        '$players players (fixed)',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    )
                                  else
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 10,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3F8F8),
                                        borderRadius:
                                            BorderRadius.circular(20),
                                        border: Border.all(
                                          color: const Color(0xFFDFE9E9),
                                        ),
                                      ),
                                      child: Row(
                                        children: <Widget>[
                                          Container(
                                            decoration: BoxDecoration(
                                              color: _accent.withOpacity(0.12),
                                              shape: BoxShape.circle,
                                            ),
                                            child: IconButton(
                                              onPressed:
                                                  players > widget.game.minPlayers
                                                      ? () => setState(
                                                          () => players--,
                                                        )
                                                      : null,
                                              icon: Icon(
                                                Icons.remove_rounded,
                                                color: _accent,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: Column(
                                              children: <Widget>[
                                                Text(
                                                  '$players',
                                                  style: const TextStyle(
                                                    fontSize: 34,
                                                    fontWeight: FontWeight.w900,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  'Range ${widget.game.minPlayers}-${widget.game.maxPlayers}',
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: Color(0xFF5A7677),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            decoration: BoxDecoration(
                                              color: _accent.withOpacity(0.12),
                                              shape: BoxShape.circle,
                                            ),
                                            child: IconButton(
                                              onPressed:
                                                  players < widget.game.maxPlayers
                                                      ? () => setState(
                                                          () => players++,
                                                        )
                                                      : null,
                                              icon: Icon(
                                                Icons.add_rounded,
                                                color: _accent,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  const SizedBox(height: 14),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: widget.game.maxPlayers ==
                                              widget.game.minPlayers
                                          ? 1
                                          : (players - widget.game.minPlayers) /
                                              max(
                                                1,
                                                widget.game.maxPlayers -
                                                    widget.game.minPlayers,
                                              ),
                                      minHeight: 8,
                                      backgroundColor: const Color(0xFFE3ECEC),
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        _accent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.56),
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.7),
                                ),
                              ),
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.auto_awesome_rounded,
                                    color: _accent,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'Set the players, then launch straight into the match.',
                                      style: const TextStyle(
                                        color: Color(0xFF36585A),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: _accent,
                                  foregroundColor: Colors.white,
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 18),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => widget.game.builder(
                                        players,
                                        widget.records,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: const Text(
                                  'Start Game',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TicTacToePage extends StatefulWidget {
  const TicTacToePage({super.key, required this.records});

  final GameRecords records;

  @override
  State<TicTacToePage> createState() => _TicTacToePageState();
}

class _TicTacToePageState extends State<TicTacToePage> {
  static const String gameId = 'tic_tac_toe';

  final List<int?> board = List<int?>.filled(9, null);
  final List<int> wins = <int>[0, 0];

  int turn = 0;
  bool roundOver = false;
  String status = 'Player 1 (X) to move';

  void onTapCell(int index) {
    if (roundOver || board[index] != null) return;

    setState(() {
      board[index] = turn;
      final int? winner = checkWinner();

      if (winner != null) {
        wins[winner]++;
        roundOver = true;
        status = 'Player ${winner + 1} wins this round!';
        widget.records.registerWin(
          gameId,
          'Player ${winner + 1}',
          score: wins[winner],
        );
        return;
      }

      if (board.every((int? item) => item != null)) {
        roundOver = true;
        status = 'Draw round!';
        widget.records.registerPlay(gameId);
        return;
      }

      turn = 1 - turn;
      status = 'Player ${turn + 1} (${turn == 0 ? 'X' : 'O'}) to move';
    });
  }

  int? checkWinner() {
    const List<List<int>> lines = <List<int>>[
      <int>[0, 1, 2],
      <int>[3, 4, 5],
      <int>[6, 7, 8],
      <int>[0, 3, 6],
      <int>[1, 4, 7],
      <int>[2, 5, 8],
      <int>[0, 4, 8],
      <int>[2, 4, 6],
    ];

    for (final List<int> line in lines) {
      final int? a = board[line[0]];
      final int? b = board[line[1]];
      final int? c = board[line[2]];
      if (a != null && a == b && b == c) return a;
    }
    return null;
  }

  void newRound() {
    setState(() {
      for (int i = 0; i < board.length; i++) {
        board[i] = null;
      }
      roundOver = false;
      turn = (turn + 1) % 2;
      status = 'Player ${turn + 1} (${turn == 0 ? 'X' : 'O'}) to move';
    });
  }

  void resetMatch() {
    setState(() {
      for (int i = 0; i < board.length; i++) {
        board[i] = null;
      }
      wins[0] = 0;
      wins[1] = 0;
      turn = 0;
      roundOver = false;
      status = 'Player 1 (X) to move';
    });
  }

  @override
  Widget build(BuildContext context) {
    final GameRecord record = widget.records.of(gameId);

    return Scaffold(
      appBar: AppBar(title: const Text('Tic Tac Toe')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            Text(
              status,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Score  P1: ${wins[0]}  |  P2: ${wins[1]}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              'Record: ${record.topWinnerLabel()} | Best ${record.bestScore}',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 9,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                ),
                itemBuilder: (BuildContext context, int i) {
                  final int? value = board[i];
                  return GestureDetector(
                    onTap: () => onTapCell(i),
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black87),
                        color: Colors.white,
                      ),
                      child: Center(
                        child: Text(
                          value == null ? '' : (value == 0 ? 'X' : 'O'),
                          style: TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.w700,
                            color: value == 0
                                ? const Color(0xFF0B6E4F)
                                : const Color(0xFF9C2B2E),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const Spacer(),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: newRound,
                    child: const Text('Next Round'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: resetMatch,
                    child: const Text('Reset Match'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class MinesweeperPage extends StatefulWidget {
  const MinesweeperPage({super.key, required this.records});

  final GameRecords records;

  @override
  State<MinesweeperPage> createState() => _MinesweeperPageState();
}

class MineCell {
  bool mine = false;
  bool revealed = false;
  bool flagged = false;
  int adjacent = 0;
}

class _MinesweeperPageState extends State<MinesweeperPage> {
  static const String gameId = 'minesweeper';

  final int rows = 8;
  final int cols = 8;
  final int mines = 10;
  final Random random = Random();

  late List<List<MineCell>> board;
  bool firstTap = true;
  bool gameOver = false;
  bool win = false;
  int revealedSafe = 0;
  String status = 'Tap a tile to begin';

  @override
  void initState() {
    super.initState();
    resetBoard(notify: false);
  }

  void resetBoard({bool notify = true}) {
    board = List<List<MineCell>>.generate(
      rows,
      (_) => List<MineCell>.generate(cols, (_) => MineCell()),
    );
    firstTap = true;
    gameOver = false;
    win = false;
    revealedSafe = 0;
    status = 'Tap a tile to begin';
    if (notify) {
      setState(() {});
    }
  }

  void placeMines(Position safe) {
    int placed = 0;
    while (placed < mines) {
      final int r = random.nextInt(rows);
      final int c = random.nextInt(cols);
      if ((r == safe.row && c == safe.col) || board[r][c].mine) continue;
      board[r][c].mine = true;
      placed++;
    }

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (board[r][c].mine) continue;
        int count = 0;
        for (int dr = -1; dr <= 1; dr++) {
          for (int dc = -1; dc <= 1; dc++) {
            if (dr == 0 && dc == 0) continue;
            final int nr = r + dr;
            final int nc = c + dc;
            if (inside(nr, nc) && board[nr][nc].mine) {
              count++;
            }
          }
        }
        board[r][c].adjacent = count;
      }
    }
  }

  bool inside(int r, int c) => r >= 0 && r < rows && c >= 0 && c < cols;

  void reveal(int r, int c) {
    final MineCell cell = board[r][c];
    if (cell.revealed || cell.flagged) return;

    cell.revealed = true;
    if (cell.mine) {
      gameOver = true;
      win = false;
      status = 'Boom! You hit a mine.';
      widget.records.registerPlay(gameId);
      widget.records.registerScore(gameId, revealedSafe * 5, 'Player 1');
      for (int rr = 0; rr < rows; rr++) {
        for (int cc = 0; cc < cols; cc++) {
          if (board[rr][cc].mine) board[rr][cc].revealed = true;
        }
      }
      return;
    }

    revealedSafe++;

    if (cell.adjacent == 0) {
      for (int dr = -1; dr <= 1; dr++) {
        for (int dc = -1; dc <= 1; dc++) {
          if (dr == 0 && dc == 0) continue;
          final int nr = r + dr;
          final int nc = c + dc;
          if (inside(nr, nc)) reveal(nr, nc);
        }
      }
    }

    final int totalSafe = rows * cols - mines;
    if (!gameOver && revealedSafe == totalSafe) {
      gameOver = true;
      win = true;
      final int score = revealedSafe * 5 + 100;
      status = 'You cleared the field!';
      widget.records.registerWin(gameId, 'Player 1', score: score);
    } else if (!gameOver) {
      status = 'Safe cells opened: $revealedSafe';
    }
  }

  void onTapCell(int r, int c) {
    if (gameOver || board[r][c].flagged) return;

    setState(() {
      if (firstTap) {
        placeMines(Position(r, c));
        firstTap = false;
      }
      reveal(r, c);
    });
  }

  void onLongPressCell(int r, int c) {
    if (gameOver || board[r][c].revealed) return;
    setState(() {
      board[r][c].flagged = !board[r][c].flagged;
    });
  }

  Color numberColor(int n) {
    switch (n) {
      case 1:
        return Colors.blue;
      case 2:
        return Colors.green;
      case 3:
        return Colors.red;
      case 4:
        return Colors.indigo;
      case 5:
        return Colors.brown;
      default:
        return Colors.teal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final GameRecord record = widget.records.of(gameId);

    return Scaffold(
      appBar: AppBar(title: const Text('Mine Field')),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: <Widget>[
            Text(
              status,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              'Score: ${revealedSafe * 5}${win ? ' + 100 bonus' : ''}',
              style: const TextStyle(fontSize: 14),
            ),
            Text(
              'Record: ${record.bestScore} by ${record.bestBy}',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: rows * cols,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 8,
                  ),
                  itemBuilder: (BuildContext context, int i) {
                    final int r = i ~/ cols;
                    final int c = i % cols;
                    final MineCell cell = board[r][c];
                    final bool revealed = cell.revealed;

                    return GestureDetector(
                      onTap: () => onTapCell(r, c),
                      onLongPress: () => onLongPressCell(r, c),
                      child: Container(
                        margin: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                          color: revealed
                              ? const Color(0xFFF5F5F5)
                              : const Color(0xFFB0BEC5),
                          border: Border.all(color: Colors.black26),
                        ),
                        child: Center(
                          child: Builder(
                            builder: (_) {
                              if (!revealed) {
                                return cell.flagged
                                    ? const Icon(Icons.flag, color: Colors.red)
                                    : const SizedBox.shrink();
                              }
                              if (cell.mine) {
                                return const Icon(Icons.adjust, color: Colors.black);
                              }
                              if (cell.adjacent == 0) {
                                return const SizedBox.shrink();
                              }
                              return Text(
                                '${cell.adjacent}',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: numberColor(cell.adjacent),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => resetBoard(),
                child: const Text('New Board'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum DuelPhase { idle, waiting, fire, roundOver }

class QuickDrawPage extends StatefulWidget {
  const QuickDrawPage({super.key, required this.records});

  final GameRecords records;

  @override
  State<QuickDrawPage> createState() => _QuickDrawPageState();
}

class _QuickDrawPageState extends State<QuickDrawPage> {
  static const String gameId = 'quick_draw';

  final Random random = Random();
  final List<int> score = <int>[0, 0];

  DuelPhase phase = DuelPhase.idle;
  Timer? timer;
  DateTime? fireAt;
  String status = 'Press Start Round to begin';

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void startRound() {
    if (phase == DuelPhase.waiting || phase == DuelPhase.fire) return;

    setState(() {
      phase = DuelPhase.waiting;
      status = 'Wait for FIRE... early shot loses.';
    });

    timer?.cancel();
    timer = Timer(
      Duration(milliseconds: 2000 + random.nextInt(2500)),
      () {
        if (!mounted) return;
        setState(() {
          phase = DuelPhase.fire;
          fireAt = DateTime.now();
          status = 'FIRE! Shoot now!';
        });
      },
    );
  }

  void shoot(int player) {
    if (phase == DuelPhase.idle || phase == DuelPhase.roundOver) return;

    if (phase == DuelPhase.waiting) {
      final int winner = 1 - player;
      endRound(
        winner,
        'Player ${player + 1} false started. Player ${winner + 1} wins!',
      );
      return;
    }

    final int reaction = fireAt == null
        ? 0
        : DateTime.now().difference(fireAt!).inMilliseconds;
    endRound(player, 'Player ${player + 1} hit first! Reaction: ${reaction}ms');
  }

  void endRound(int winner, String message) {
    timer?.cancel();
    setState(() {
      phase = DuelPhase.roundOver;
      score[winner]++;
      status = message;
      widget.records.registerWin(
        gameId,
        'Player ${winner + 1}',
        score: score[winner],
      );
    });
  }

  void resetMatch() {
    timer?.cancel();
    setState(() {
      score[0] = 0;
      score[1] = 0;
      phase = DuelPhase.idle;
      status = 'Press Start Round to begin';
    });
  }

  @override
  Widget build(BuildContext context) {
    final GameRecord record = widget.records.of(gameId);

    return Scaffold(
      appBar: AppBar(title: const Text('Quick Draw Duel')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            Text(
              status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              'Score  P1: ${score[0]}  |  P2: ${score[1]}',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 4),
            Text(
              'Record: ${record.topWinnerLabel()} | Best ${record.bestScore}',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1B5E20),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => shoot(0),
                      child: const Text('Player 1\nSHOOT', textAlign: TextAlign.center),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFB71C1C),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => shoot(1),
                      child: const Text('Player 2\nSHOOT', textAlign: TextAlign.center),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: startRound,
                    child: const Text('Start Round'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: resetMatch,
                    child: const Text('Reset Match'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SnakesAndLaddersPage extends StatefulWidget {
  const SnakesAndLaddersPage({
    super.key,
    required this.players,
    required this.records,
  });

  final int players;
  final GameRecords records;

  @override
  State<SnakesAndLaddersPage> createState() => _SnakesAndLaddersPageState();
}

class _SnakesAndLaddersPageState extends State<SnakesAndLaddersPage> {
  static const String gameId = 'snakes_ladders';

  final Random random = Random();

  late List<int> positions;
  late List<int> wins;
  int turn = 0;
  int dice = 1;
  int? winner;
  bool isAnimating = false;
  String status = 'Roll dice to start';

  final Map<int, int> ladders = <int, int>{
    4: 14,
    9: 31,
    21: 42,
    28: 84,
    51: 67,
    72: 91,
    80: 99,
  };

  final Map<int, int> snakes = <int, int>{
    17: 7,
    54: 34,
    62: 19,
    64: 60,
    87: 24,
    93: 73,
    95: 75,
    98: 79,
  };

  final List<Color> playerColors = <Color>[
    Colors.red,
    Colors.blue,
    Colors.green,
    Colors.orange,
  ];

  @override
  void initState() {
    super.initState();
    positions = List<int>.filled(widget.players, 1);
    wins = List<int>.filled(widget.players, 0);
  }

  Future<void> _animateTokenPath({
    required int player,
    required int from,
    required int to,
    required int stepDelayMs,
  }) async {
    if (from == to) return;
    final int direction = to > from ? 1 : -1;
    int current = from;

    while (current != to) {
      await Future<void>.delayed(Duration(milliseconds: stepDelayMs));
      if (!mounted) return;
      current += direction;
      setState(() {
        positions[player] = current;
      });
    }
  }

  Future<void> rollDice() async {
    if (winner != null || isAnimating) return;

    final int player = turn;
    final int rolled = random.nextInt(6) + 1;

    setState(() {
      dice = rolled;
      isAnimating = true;
      status = 'Player ${player + 1} rolled $rolled';
    });

    int target = positions[player] + rolled;
    if (target > 100) {
      setState(() {
        status =
            'Player ${player + 1} rolled $rolled, needs exact roll for 100.';
        if (rolled != 6) {
          turn = (turn + 1) % widget.players;
        }
        isAnimating = false;
      });
      return;
    }

    final int startPos = positions[player];
    await _animateTokenPath(
      player: player,
      from: startPos,
      to: target,
      stepDelayMs: 120,
    );
    if (!mounted) return;

    String event = '';
    if (ladders.containsKey(target)) {
      final int ladderTo = ladders[target]!;
      event = 'Ladder: $target -> $ladderTo';
      setState(() {
        status = 'Player ${player + 1} found a ladder!';
      });
      await _animateTokenPath(
        player: player,
        from: target,
        to: ladderTo,
        stepDelayMs: 20,
      );
      if (!mounted) return;
      target = ladderTo;
    } else if (snakes.containsKey(target)) {
      final int snakeTo = snakes[target]!;
      event = 'Snake: $target -> $snakeTo';
      setState(() {
        status = 'Player ${player + 1} got bitten by a snake!';
      });
      await _animateTokenPath(
        player: player,
        from: target,
        to: snakeTo,
        stepDelayMs: 20,
      );
      if (!mounted) return;
      target = snakeTo;
    }

    if (target == 100) {
      setState(() {
        winner = player;
        wins[player]++;
        status = 'Player ${player + 1} wins the race!';
        isAnimating = false;
      });
      widget.records.registerWin(
        gameId,
        'Player ${player + 1}',
        score: wins[player],
      );
      return;
    }

    setState(() {
      status = event.isEmpty
          ? 'Player ${player + 1} rolled $rolled and reached $target'
          : 'Player ${player + 1} rolled $rolled. $event';
      if (rolled != 6) {
        turn = (turn + 1) % widget.players;
      }
      isAnimating = false;
    });
  }

  void newRace() {
    if (isAnimating) return;
    setState(() {
      positions = List<int>.filled(widget.players, 1);
      winner = null;
      turn = 0;
      dice = 1;
      isAnimating = false;
      status = 'Roll dice to start';
    });
  }

  int numberForIndex(int index) {
    final int rowFromTop = index ~/ 10;
    final int col = index % 10;
    final int boardRow = 9 - rowFromTop;
    if (boardRow.isEven) {
      return boardRow * 10 + col + 1;
    }
    return boardRow * 10 + (10 - col);
  }

  @override
  Widget build(BuildContext context) {
    final GameRecord record = widget.records.of(gameId);

    return Scaffold(
      appBar: AppBar(title: const Text('Snakes & Ladders')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: <Widget>[
            Text(
              status,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              'Current Turn: Player ${turn + 1}  |  Dice: $dice${isAnimating ? '  |  Moving...' : ''}',
            ),
            Text(
              'Record: ${record.topWinnerLabel()} | Best ${record.bestScore}',
              style: const TextStyle(fontSize: 12),
            ),
            if (isAnimating) ...<Widget>[
              const SizedBox(height: 6),
              const LinearProgressIndicator(minHeight: 3),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: List<Widget>.generate(widget.players, (int i) {
                return Chip(
                  label: Text('P${i + 1}: ${positions[i]}  (Wins ${wins[i]})'),
                  backgroundColor: playerColors[i].withOpacity(0.2),
                  side: BorderSide(
                    color: i == turn ? playerColors[i] : Colors.transparent,
                    width: i == turn ? 1.2 : 0,
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 100,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 10,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    final int number = numberForIndex(index);
                    final List<int> here = <int>[];
                    for (int p = 0; p < positions.length; p++) {
                      if (positions[p] == number) here.add(p);
                    }

                    final bool ladderStart = ladders.containsKey(number);
                    final bool snakeHead = snakes.containsKey(number);

                    return Container(
                      margin: const EdgeInsets.all(0.5),
                      decoration: BoxDecoration(
                        color: number.isEven
                            ? const Color(0xFFF1F8E9)
                            : const Color(0xFFFFFDE7),
                        border: Border.all(color: Colors.black26),
                      ),
                      child: Stack(
                        children: <Widget>[
                          Positioned(
                            top: 2,
                            left: 2,
                            child: Text(
                              '$number',
                              style: const TextStyle(fontSize: 9),
                            ),
                          ),
                          if (ladderStart)
                            const Positioned(
                              right: 1,
                              top: 1,
                              child: Icon(
                                Icons.north,
                                size: 10,
                                color: Colors.green,
                              ),
                            ),
                          if (snakeHead)
                            const Positioned(
                              right: 1,
                              bottom: 1,
                              child: Icon(
                                Icons.south,
                                size: 10,
                                color: Colors.red,
                              ),
                            ),
                          Center(
                            child: Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 2,
                              runSpacing: 2,
                              children: here.map((int p) {
                                return AnimatedScale(
                                  duration: const Duration(milliseconds: 140),
                                  scale: isAnimating && p == turn ? 1.2 : 1.0,
                                  child: CircleAvatar(
                                    radius: 7,
                                    backgroundColor: playerColors[p],
                                    child: Text(
                                      '${p + 1}',
                                      style: const TextStyle(
                                        fontSize: 8,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: isAnimating ? null : newRace,
                    child: const Text('New Race'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: isAnimating ? null : rollDice,
                    child: Text(isAnimating ? 'Rolling...' : 'Roll Dice'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class LudoLitePage extends StatefulWidget {
  const LudoLitePage({
    super.key,
    required this.players,
    required this.records,
  });

  final int players;
  final GameRecords records;

  @override
  State<LudoLitePage> createState() => _LudoLitePageState();
}

class _LudoLitePageState extends State<LudoLitePage> {
  static const String gameId = 'ludo_lite';

  static const int boardCells = 11;
  static const int outerTrackLength = 40;
  static const int homeLaneLength = 4;
  static const int trackEnd = outerTrackLength + homeLaneLength;
  static const List<int> startOffsets = <int>[0, 30, 10, 20];

  static const List<Position> ringPath = <Position>[
    Position(4, 0),
    Position(4, 1),
    Position(4, 2),
    Position(4, 3),
    Position(4, 4),
    Position(3, 4),
    Position(2, 4),
    Position(1, 4),
    Position(0, 4),
    Position(0, 5),
    Position(0, 6),
    Position(1, 6),
    Position(2, 6),
    Position(3, 6),
    Position(4, 6),
    Position(4, 7),
    Position(4, 8),
    Position(4, 9),
    Position(4, 10),
    Position(5, 10),
    Position(6, 10),
    Position(6, 9),
    Position(6, 8),
    Position(6, 7),
    Position(6, 6),
    Position(7, 6),
    Position(8, 6),
    Position(9, 6),
    Position(10, 6),
    Position(10, 5),
    Position(10, 4),
    Position(9, 4),
    Position(8, 4),
    Position(7, 4),
    Position(6, 4),
    Position(6, 3),
    Position(6, 2),
    Position(6, 1),
    Position(6, 0),
    Position(5, 0),
  ];

  static const List<Position> homeSpots = <Position>[
    Position(2, 2),
    Position(8, 2),
    Position(2, 8),
    Position(8, 8),
  ];

  static const List<Position> finishSpots = <Position>[
    Position(5, 5),
    Position(5, 5),
    Position(5, 5),
    Position(5, 5),
  ];

  static const List<List<Position>> homeLanes = <List<Position>>[
    <Position>[
      Position(5, 1),
      Position(5, 2),
      Position(5, 3),
      Position(5, 4),
    ],
    <Position>[
      Position(9, 5),
      Position(8, 5),
      Position(7, 5),
      Position(6, 5),
    ],
    <Position>[
      Position(1, 5),
      Position(2, 5),
      Position(3, 5),
      Position(4, 5),
    ],
    <Position>[
      Position(5, 9),
      Position(5, 8),
      Position(5, 7),
      Position(5, 6),
    ],
  ];

  final Random random = Random();

  late List<int> tokenPos;
  late List<int> wins;
  int turn = 0;
  int dice = 1;
  int? winner;
  bool isAnimating = false;
  int? animatingPlayer;
  String status = 'Roll a 6 to leave home';

  final List<Color> colors = <Color>[
    const Color(0xFFD32F2F),
    const Color(0xFF1E88E5),
    const Color(0xFF1B8F3A),
    const Color(0xFFF9A825),
  ];

  @override
  void initState() {
    super.initState();
    tokenPos = List<int>.filled(widget.players, -1);
    wins = List<int>.filled(widget.players, 0);
  }

  int absoluteTrackIndex(int player, int progress) {
    return (startOffsets[player] + progress) % ringPath.length;
  }

  Position tokenGridPosition(int player) {
    final int progress = tokenPos[player];
    if (progress < 0) return homeSpots[player];
    if (progress < outerTrackLength) {
      return ringPath[absoluteTrackIndex(player, progress)];
    }
    if (progress < trackEnd) {
      return homeLanes[player][progress - outerTrackLength];
    }
    return finishSpots[player];
  }

  Future<void> animateSteps(int player, int steps) async {
    for (int i = 0; i < steps; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 145));
      if (!mounted) return;
      setState(() {
        tokenPos[player] = tokenPos[player] + 1;
      });
    }
  }

  Future<void> roll() async {
    if (winner != null || isAnimating) return;

    final int player = turn;
    final int rolled = random.nextInt(6) + 1;

    setState(() {
      dice = rolled;
      isAnimating = true;
      animatingPlayer = player;
      status = 'Player ${player + 1} rolled $rolled';
    });

    bool moved = false;
    bool captured = false;
    int? capturedPlayer;

    if (tokenPos[player] == -1) {
      if (rolled == 6) {
        moved = true;
        await Future<void>.delayed(const Duration(milliseconds: 150));
        if (!mounted) return;
        setState(() {
          tokenPos[player] = 0;
          status = 'Player ${player + 1} entered the board';
        });
      } else {
        setState(() {
          status = 'Player ${player + 1} needs 6 to leave home';
        });
      }
    } else {
      if (tokenPos[player] + rolled <= trackEnd) {
        moved = true;
        await animateSteps(player, rolled);
        if (!mounted) return;
      } else {
        setState(() {
          status = 'Player ${player + 1} cannot move with $rolled';
        });
      }
    }

    if (moved && tokenPos[player] >= 0 && tokenPos[player] < outerTrackLength) {
      final int myAbs = absoluteTrackIndex(player, tokenPos[player]);
      for (int i = 0; i < widget.players; i++) {
        if (i == player) continue;
        if (tokenPos[i] < 0 || tokenPos[i] >= outerTrackLength) continue;
        if (absoluteTrackIndex(i, tokenPos[i]) == myAbs) {
          captured = true;
          capturedPlayer = i;
          setState(() {
            tokenPos[i] = -1;
          });
          await Future<void>.delayed(const Duration(milliseconds: 180));
          if (!mounted) return;
          break;
        }
      }
    }

    if (moved && tokenPos[player] == trackEnd) {
      setState(() {
        winner = player;
        wins[player]++;
        status = 'Player ${player + 1} wins this race!';
        isAnimating = false;
        animatingPlayer = null;
      });
      widget.records.registerWin(
        gameId,
        'Player ${player + 1}',
        score: wins[player],
      );
      return;
    }

    setState(() {
      if (captured && capturedPlayer != null) {
        status = 'Player ${player + 1} captured Player ${capturedPlayer! + 1}';
      } else if (moved) {
        final int p = tokenPos[player];
        status = 'Player ${player + 1} moved to ${p < 0 ? 'Home' : p}';
      }

      if (rolled != 6) {
        turn = (turn + 1) % widget.players;
      }
      isAnimating = false;
      animatingPlayer = null;
    });
  }

  void newRace() {
    if (isAnimating) return;
    setState(() {
      tokenPos = List<int>.filled(widget.players, -1);
      winner = null;
      turn = 0;
      dice = 1;
      animatingPlayer = null;
      status = 'Roll a 6 to leave home';
    });
  }

  Widget buildHomeZone({
    required Alignment alignment,
    required int playerIndex,
    required double side,
  }) {
    final Color color = colors[playerIndex];
    final bool inMatch = playerIndex < widget.players;
    final bool tokenAtHome = inMatch && tokenPos[playerIndex] < 0;
    final double zone = side * 0.36;
    final double inner = zone * 0.65;

    return Align(
      alignment: alignment,
      child: Container(
        width: zone,
        height: zone,
        padding: EdgeInsets.all(zone * 0.12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Container(
            width: inner,
            height: inner,
            padding: EdgeInsets.all(inner * 0.11),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.black26),
            ),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: inner * 0.1,
              runSpacing: inner * 0.1,
              children: List<Widget>.generate(4, (int i) {
                final bool active = tokenAtHome && i == 0;
                return Container(
                  width: inner * 0.24,
                  height: inner * 0.24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active ? color : color.withOpacity(inMatch ? 0.5 : 0.25),
                    border: Border.all(
                      color: active ? Colors.black54 : Colors.black26,
                    ),
                  ),
                  child: null,
                );
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildBoard() {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double side = min(constraints.maxWidth, constraints.maxHeight);
          final double cell = side / boardCells;
          final double tokenSize = cell * 0.82;
          const List<int> safeIndices = <int>[0, 10, 20, 30];

          return Container(
            width: side,
            height: side,
            decoration: BoxDecoration(
              color: const Color(0xFFF7F7F7),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black26),
            ),
            child: Stack(
              children: <Widget>[
                buildHomeZone(
                  alignment: Alignment.topLeft,
                  playerIndex: 0,
                  side: side,
                ),
                buildHomeZone(
                  alignment: Alignment.bottomLeft,
                  playerIndex: 1,
                  side: side,
                ),
                buildHomeZone(
                  alignment: Alignment.topRight,
                  playerIndex: 2,
                  side: side,
                ),
                buildHomeZone(
                  alignment: Alignment.bottomRight,
                  playerIndex: 3,
                  side: side,
                ),
                ...List<Widget>.generate(ringPath.length, (int idx) {
                  final Position p = ringPath[idx];
                  final bool safe = safeIndices.contains(idx);
                  return Positioned(
                    left: p.col * cell,
                    top: p.row * cell,
                    width: cell,
                    height: cell,
                    child: Container(
                      margin: const EdgeInsets.all(0.5),
                      decoration: BoxDecoration(
                        color: safe ? const Color(0xFFEFF7FF) : Colors.white,
                        border: Border.all(
                          color: safe ? Colors.black45 : Colors.black26,
                        ),
                      ),
                      child: safe
                          ? const Center(
                              child: Icon(
                                Icons.star_border,
                                size: 11,
                                color: Colors.black54,
                              ),
                            )
                          : null,
                    ),
                  );
                }),
                ...List<Widget>.generate(4, (int player) {
                  final Color laneColor = colors[player];
                  return Stack(
                    children: homeLanes[player].map((Position p) {
                      return Positioned(
                        left: p.col * cell,
                        top: p.row * cell,
                        width: cell,
                        height: cell,
                        child: Container(
                          margin: const EdgeInsets.all(0.5),
                          decoration: BoxDecoration(
                            color: laneColor.withOpacity(0.45),
                            border: Border.all(color: Colors.black26),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }),
                Positioned(
                  left: cell * 5,
                  top: cell * 5,
                  width: cell,
                  height: cell,
                  child: Container(
                    margin: const EdgeInsets.all(0.5),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          Color(0xFFD32F2F),
                          Color(0xFF1B8F3A),
                          Color(0xFFF9A825),
                          Color(0xFF1E88E5),
                        ],
                      ),
                      border: Border.all(color: Colors.black45),
                    ),
                  ),
                ),
                ...List<Widget>.generate(widget.players, (int player) {
                  final Position pos = tokenGridPosition(player);
                  final bool activeTurn =
                      animatingPlayer == player && winner == null;
                  return AnimatedPositioned(
                    duration: const Duration(milliseconds: 145),
                    curve: Curves.easeInOut,
                    left: (pos.col * cell) + (cell - tokenSize) / 2,
                    top: (pos.row * cell) + (cell - tokenSize) / 2,
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 145),
                      scale: activeTurn ? 1.08 : 1.0,
                      child: Container(
                        width: tokenSize,
                        height: tokenSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: <Color>[
                              colors[player],
                              colors[player].withOpacity(0.75),
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.85),
                            width: 1.2,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: colors[player].withOpacity(0.35),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Container(
                            width: tokenSize * 0.34,
                            height: tokenSize * 0.34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withOpacity(0.75),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final GameRecord record = widget.records.of(gameId);

    return Scaffold(
      appBar: AppBar(title: const Text('Ludo Lite')),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              status,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              'Current Turn: Player ${turn + 1}  |  Dice: $dice${isAnimating ? '  |  Moving...' : ''}',
            ),
            Text(
              'Record: ${record.topWinnerLabel()} | Best ${record.bestScore}',
              style: const TextStyle(fontSize: 12),
            ),
            if (isAnimating) ...<Widget>[
              const SizedBox(height: 6),
              const LinearProgressIndicator(minHeight: 3),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: List<Widget>.generate(widget.players, (int i) {
                final String posText = tokenPos[i] < 0
                    ? 'Home'
                    : tokenPos[i] >= trackEnd
                        ? 'Finish'
                        : '${tokenPos[i]}';
                return Chip(
                  label: Text('P${i + 1}: $posText  (Wins ${wins[i]})'),
                  backgroundColor: colors[i].withOpacity(0.2),
                  side: BorderSide(
                    color: i == turn ? colors[i] : Colors.transparent,
                    width: i == turn ? 1.2 : 0,
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Center(child: buildBoard()),
            ),
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: isAnimating ? null : newRace,
                    child: const Text('New Race'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: isAnimating ? null : roll,
                    child: Text(isAnimating ? 'Rolling...' : 'Roll Dice'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class CheckersGamePage extends StatefulWidget {
  const CheckersGamePage({super.key, required this.records});

  final GameRecords records;

  @override
  State<CheckersGamePage> createState() => _CheckersGamePageState();
}

class CheckersMove {
  const CheckersMove({
    required this.from,
    required this.to,
    this.capture,
  });

  final Position from;
  final Position to;
  final Position? capture;
}

class _CheckersGamePageState extends State<CheckersGamePage> {
  static const String gameId = 'checkers';

  late List<List<int>> board;
  bool whiteTurn = true;
  Position? selected;
  List<CheckersMove> selectedMoves = <CheckersMove>[];

  int whiteWins = 0;
  int blackWins = 0;
  bool gameOver = false;
  String status = 'White to move';

  @override
  void initState() {
    super.initState();
    resetBoard(notify: false);
  }

  void resetBoard({bool notify = true}) {
    board = List<List<int>>.generate(8, (_) => List<int>.filled(8, 0));

    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        if ((r + c).isEven) continue;
        if (r < 3) board[r][c] = -1;
        if (r > 4) board[r][c] = 1;
      }
    }

    whiteTurn = true;
    selected = null;
    selectedMoves = <CheckersMove>[];
    gameOver = false;
    status = 'White to move';
    if (notify) {
      setState(() {});
    }
  }

  bool inside(int r, int c) => r >= 0 && r < 8 && c >= 0 && c < 8;

  bool isWhitePiece(int piece) => piece > 0;
  bool isBlackPiece(int piece) => piece < 0;
  bool isKing(int piece) => piece.abs() == 2;

  List<CheckersMove> movesFrom(Position from) {
    final int piece = board[from.row][from.col];
    if (piece == 0) return <CheckersMove>[];

    final bool isWhite = isWhitePiece(piece);
    if (whiteTurn != isWhite) return <CheckersMove>[];

    final List<List<int>> dirs = <List<int>>[];
    if (isKing(piece) || isWhite) {
      dirs.addAll(const <List<int>>[
        <int>[-1, -1],
        <int>[-1, 1],
      ]);
    }
    if (isKing(piece) || !isWhite) {
      dirs.addAll(const <List<int>>[
        <int>[1, -1],
        <int>[1, 1],
      ]);
    }

    final List<CheckersMove> moves = <CheckersMove>[];

    for (final List<int> d in dirs) {
      final int r1 = from.row + d[0];
      final int c1 = from.col + d[1];
      if (!inside(r1, c1)) continue;

      if (board[r1][c1] == 0) {
        moves.add(CheckersMove(from: from, to: Position(r1, c1)));
        continue;
      }

      final bool enemy =
          isWhite ? isBlackPiece(board[r1][c1]) : isWhitePiece(board[r1][c1]);
      if (!enemy) continue;

      final int r2 = r1 + d[0];
      final int c2 = c1 + d[1];
      if (!inside(r2, c2) || board[r2][c2] != 0) continue;

      moves.add(
        CheckersMove(
          from: from,
          to: Position(r2, c2),
          capture: Position(r1, c1),
        ),
      );
    }

    return moves;
  }

  bool hasAnyMove(bool whiteSide) {
    final bool prevTurn = whiteTurn;
    whiteTurn = whiteSide;
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final int piece = board[r][c];
        if (piece == 0) continue;
        if (whiteSide && !isWhitePiece(piece)) continue;
        if (!whiteSide && !isBlackPiece(piece)) continue;
        if (movesFrom(Position(r, c)).isNotEmpty) {
          whiteTurn = prevTurn;
          return true;
        }
      }
    }
    whiteTurn = prevTurn;
    return false;
  }

  void checkVictory() {
    int whiteCount = 0;
    int blackCount = 0;
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        final int piece = board[r][c];
        if (piece > 0) whiteCount++;
        if (piece < 0) blackCount++;
      }
    }

    if (whiteCount == 0 || !hasAnyMove(true)) {
      gameOver = true;
      blackWins++;
      status = 'Black wins!';
      widget.records.registerWin(gameId, 'Black', score: blackWins);
      return;
    }

    if (blackCount == 0 || !hasAnyMove(false)) {
      gameOver = true;
      whiteWins++;
      status = 'White wins!';
      widget.records.registerWin(gameId, 'White', score: whiteWins);
      return;
    }

    gameOver = false;
    status = whiteTurn ? 'White to move' : 'Black to move';
  }

  void onTapSquare(Position p) {
    if (gameOver) return;

    final int piece = board[p.row][p.col];

    if (selected == null) {
      if (piece == 0) return;
      if (whiteTurn && !isWhitePiece(piece)) return;
      if (!whiteTurn && !isBlackPiece(piece)) return;
      setState(() {
        selected = p;
        selectedMoves = movesFrom(p);
      });
      return;
    }

    if (selected == p) {
      setState(() {
        selected = null;
        selectedMoves = <CheckersMove>[];
      });
      return;
    }

    CheckersMove? chosen;
    for (final CheckersMove m in selectedMoves) {
      if (m.to == p) {
        chosen = m;
        break;
      }
    }

    if (chosen == null) {
      if (piece != 0) {
        if (whiteTurn && isWhitePiece(piece) || !whiteTurn && isBlackPiece(piece)) {
          setState(() {
            selected = p;
            selectedMoves = movesFrom(p);
          });
        }
      }
      return;
    }

    final CheckersMove move = chosen;
    setState(() {
      final int moving = board[move.from.row][move.from.col];
      board[move.from.row][move.from.col] = 0;
      board[move.to.row][move.to.col] = moving;
      if (move.capture != null) {
        board[move.capture!.row][move.capture!.col] = 0;
      }

      if (moving == 1 && move.to.row == 0) board[move.to.row][move.to.col] = 2;
      if (moving == -1 && move.to.row == 7) board[move.to.row][move.to.col] = -2;

      whiteTurn = !whiteTurn;
      selected = null;
      selectedMoves = <CheckersMove>[];
      checkVictory();
    });
  }

  Color squareColor(int r, int c) {
    final Position p = Position(r, c);
    if (selected == p) return const Color(0xFFF6F669);

    for (final CheckersMove m in selectedMoves) {
      if (m.to == p) {
        return m.capture == null
            ? const Color(0xFFC8E6C9)
            : const Color(0xFFFFCDD2);
      }
    }

    return (r + c).isEven ? const Color(0xFFF0D9B5) : const Color(0xFFB58863);
  }

  @override
  Widget build(BuildContext context) {
    final GameRecord record = widget.records.of(gameId);

    return Scaffold(
      appBar: AppBar(title: const Text('Checkers')),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: <Widget>[
            Text(
              status,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text('Score  White: $whiteWins  |  Black: $blackWins'),
            Text(
              'Record: ${record.topWinnerLabel()} | Best ${record.bestScore}',
              style: const TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 64,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 8,
                  ),
                  itemBuilder: (BuildContext context, int i) {
                    final int r = i ~/ 8;
                    final int c = i % 8;
                    final int piece = board[r][c];

                    return GestureDetector(
                      onTap: () => onTapSquare(Position(r, c)),
                      child: Container(
                        color: squareColor(r, c),
                        child: Center(
                          child: piece == 0
                              ? const SizedBox.shrink()
                              : Container(
                                  width: 34,
                                  height: 34,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: piece > 0 ? Colors.white : Colors.black87,
                                    border: Border.all(
                                      color: Colors.black54,
                                      width: 1,
                                    ),
                                  ),
                                  child: isKing(piece)
                                      ? Center(
                                          child: Text(
                                            'K',
                                            style: TextStyle(
                                              color: piece > 0
                                                  ? Colors.black
                                                  : Colors.white,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        )
                                      : null,
                                ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => resetBoard(),
                child: const Text('New Board'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChessGamePage extends StatefulWidget {
  const ChessGamePage({super.key, required this.records});

  final GameRecords records;

  @override
  State<ChessGamePage> createState() => _ChessGamePageState();
}

class _ChessGamePageState extends State<ChessGamePage> {
  static const String gameId = 'chess';

  late ChessGame game;
  int whiteWins = 0;
  int blackWins = 0;
  int draws = 0;
  bool resultReported = false;

  @override
  void initState() {
    super.initState();
    game = ChessGame();
  }

  void onTap(Position pos) {
    setState(() {
      game.tapSquare(pos);
      reportResultIfNeeded();
    });
  }

  void reportResultIfNeeded() {
    if (!game.gameOver || resultReported) return;

    if (game.isDraw) {
      draws++;
      widget.records.registerPlay(gameId);
    } else if (game.winner == PieceColor.white) {
      whiteWins++;
      widget.records.registerWin(gameId, 'White', score: whiteWins);
    } else if (game.winner == PieceColor.black) {
      blackWins++;
      widget.records.registerWin(gameId, 'Black', score: blackWins);
    }

    resultReported = true;
  }

  void newGame() {
    setState(() {
      game.reset();
      resultReported = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final GameRecord record = widget.records.of(gameId);

    return Scaffold(
      appBar: AppBar(title: const Text('Chess')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: <Widget>[
              Text(
                game.statusMessage,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text('Score  White: $whiteWins  |  Black: $blackWins  |  Draw: $draws'),
              Text(
                'Record: ${record.topWinnerLabel()} | Best ${record.bestScore}',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black87, width: 2),
                      ),
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: 64,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 8,
                        ),
                        itemBuilder: (BuildContext context, int index) {
                          final int row = index ~/ 8;
                          final int col = index % 8;
                          return buildSquare(row, col);
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              capturedRow('Captured by White', game.capturedByWhite),
              const SizedBox(height: 6),
              capturedRow('Captured by Black', game.capturedByBlack),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: newGame,
                  child: const Text('New Game'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget capturedRow(String title, List<ChessPiece> pieces) {
    return SizedBox(
      height: 22,
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 130,
            child: Text(
              '$title:',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Text(
                pieces.map(pieceSymbol).join(' '),
                style: const TextStyle(fontSize: 16),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSquare(int row, int col) {
    final Position pos = Position(row, col);
    final ChessPiece? piece = game.board[row][col];

    final bool isSelected = game.selected == pos;

    ChessMove? targetMove;
    for (final ChessMove move in game.selectedMoves) {
      if (move.to == pos) {
        targetMove = move;
        break;
      }
    }

    final bool isLegalTarget = targetMove != null;
    final bool isCaptureTarget = targetMove != null &&
        (targetMove.isEnPassant || game.board[row][col] != null);

    Color squareColor = (row + col).isEven
        ? const Color(0xFFF0D9B5)
        : const Color(0xFFB58863);

    if (isSelected) {
      squareColor = const Color(0xFFF6F669);
    } else if (isLegalTarget) {
      squareColor =
          isCaptureTarget ? const Color(0xFFF2A8A8) : const Color(0xFFC9E4CA);
    }

    return GestureDetector(
      onTap: () => onTap(pos),
      child: Container(
        color: squareColor,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            if (isLegalTarget && piece == null)
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            if (piece != null)
              Text(
                pieceSymbol(piece),
                style: TextStyle(
                  fontSize: 36,
                  color: piece.color == PieceColor.white
                      ? Colors.white
                      : Colors.black87,
                  shadows: const <Shadow>[
                    Shadow(color: Colors.black54, blurRadius: 1),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

enum PieceType { king, queen, rook, bishop, knight, pawn }

enum PieceColor { white, black }

PieceColor oppositeColor(PieceColor color) {
  return color == PieceColor.white ? PieceColor.black : PieceColor.white;
}

class ChessPiece {
  const ChessPiece({
    required this.type,
    required this.color,
    this.hasMoved = false,
  });

  final PieceType type;
  final PieceColor color;
  final bool hasMoved;

  ChessPiece copyWith({
    PieceType? type,
    PieceColor? color,
    bool? hasMoved,
  }) {
    return ChessPiece(
      type: type ?? this.type,
      color: color ?? this.color,
      hasMoved: hasMoved ?? this.hasMoved,
    );
  }
}

class ChessMove {
  const ChessMove({
    required this.from,
    required this.to,
    this.isEnPassant = false,
    this.isCastling = false,
    this.promotion,
  });

  final Position from;
  final Position to;
  final bool isEnPassant;
  final bool isCastling;
  final PieceType? promotion;
}

class ChessGame {
  late List<List<ChessPiece?>> board;
  PieceColor turn = PieceColor.white;
  Position? selected;
  List<ChessMove> selectedMoves = <ChessMove>[];
  Position? enPassantTarget;
  bool gameOver = false;
  bool isDraw = false;
  PieceColor? winner;
  String statusMessage = 'White to move';
  final List<ChessPiece> capturedByWhite = <ChessPiece>[];
  final List<ChessPiece> capturedByBlack = <ChessPiece>[];

  ChessGame() {
    reset();
  }

  void reset() {
    board = List<List<ChessPiece?>>.generate(
      8,
      (_) => List<ChessPiece?>.filled(8, null),
    );

    for (int col = 0; col < 8; col++) {
      board[1][col] = const ChessPiece(
        type: PieceType.pawn,
        color: PieceColor.black,
      );
      board[6][col] = const ChessPiece(
        type: PieceType.pawn,
        color: PieceColor.white,
      );
    }

    const List<PieceType> backRank = <PieceType>[
      PieceType.rook,
      PieceType.knight,
      PieceType.bishop,
      PieceType.queen,
      PieceType.king,
      PieceType.bishop,
      PieceType.knight,
      PieceType.rook,
    ];

    for (int col = 0; col < 8; col++) {
      board[0][col] = ChessPiece(type: backRank[col], color: PieceColor.black);
      board[7][col] = ChessPiece(type: backRank[col], color: PieceColor.white);
    }

    turn = PieceColor.white;
    selected = null;
    selectedMoves = <ChessMove>[];
    enPassantTarget = null;
    gameOver = false;
    isDraw = false;
    winner = null;
    capturedByWhite.clear();
    capturedByBlack.clear();
    statusMessage = 'White to move';
  }

  void tapSquare(Position pos) {
    if (gameOver) return;

    final ChessPiece? tappedPiece = board[pos.row][pos.col];

    if (selected == null) {
      if (tappedPiece != null && tappedPiece.color == turn) {
        selected = pos;
        selectedMoves = legalMovesFrom(pos);
      }
      return;
    }

    if (selected == pos) {
      clearSelection();
      return;
    }

    if (tappedPiece != null && tappedPiece.color == turn) {
      selected = pos;
      selectedMoves = legalMovesFrom(pos);
      return;
    }

    ChessMove? chosenMove;
    for (final ChessMove move in selectedMoves) {
      if (move.to == pos) {
        chosenMove = move;
        break;
      }
    }

    if (chosenMove == null) return;
    makeMove(chosenMove);
    clearSelection();
  }

  void clearSelection() {
    selected = null;
    selectedMoves = <ChessMove>[];
  }

  List<ChessMove> legalMovesFrom(Position from) {
    final ChessPiece? piece = board[from.row][from.col];
    if (piece == null || piece.color != turn) return <ChessMove>[];
    return legalMovesForPiece(from, board, enPassantTarget);
  }

  List<ChessMove> legalMovesForPiece(
    Position from,
    List<List<ChessPiece?>> sourceBoard,
    Position? epTarget,
  ) {
    final ChessPiece? piece = sourceBoard[from.row][from.col];
    if (piece == null) return <ChessMove>[];

    final List<ChessMove> candidateMoves = generatePseudoMoves(
      from,
      piece,
      sourceBoard,
      epTarget,
      includeCastling: true,
    );

    final List<ChessMove> legalMoves = <ChessMove>[];
    for (final ChessMove move in candidateMoves) {
      final List<List<ChessPiece?>> boardCopy = cloneBoard(sourceBoard);
      applyMoveToBoard(boardCopy, move);
      if (!isKingInCheck(piece.color, boardCopy)) {
        legalMoves.add(move);
      }
    }
    return legalMoves;
  }

  void makeMove(ChessMove move) {
    final ChessPiece piece = board[move.from.row][move.from.col]!;

    ChessPiece? captured;
    if (move.isEnPassant) {
      captured = board[move.from.row][move.to.col];
      board[move.from.row][move.to.col] = null;
    } else {
      captured = board[move.to.row][move.to.col];
    }

    if (captured != null) {
      if (piece.color == PieceColor.white) {
        capturedByWhite.add(captured);
      } else {
        capturedByBlack.add(captured);
      }
    }

    board[move.from.row][move.from.col] = null;

    ChessPiece movedPiece = piece.copyWith(hasMoved: true);
    if (move.promotion != null) {
      movedPiece = ChessPiece(
        type: move.promotion!,
        color: piece.color,
        hasMoved: true,
      );
    }
    board[move.to.row][move.to.col] = movedPiece;

    if (move.isCastling) {
      final int row = move.from.row;
      if (move.to.col == 6) {
        final ChessPiece? rook = board[row][7];
        board[row][7] = null;
        if (rook != null) {
          board[row][5] = rook.copyWith(hasMoved: true);
        }
      } else if (move.to.col == 2) {
        final ChessPiece? rook = board[row][0];
        board[row][0] = null;
        if (rook != null) {
          board[row][3] = rook.copyWith(hasMoved: true);
        }
      }
    }

    enPassantTarget = null;
    if (piece.type == PieceType.pawn && (move.from.row - move.to.row).abs() == 2) {
      final int dir = piece.color == PieceColor.white ? -1 : 1;
      enPassantTarget = Position(move.from.row + dir, move.from.col);
    }

    turn = oppositeColor(turn);
    updateStatus();
  }

  void updateStatus() {
    final bool inCheck = isKingInCheck(turn, board);
    final bool hasMove = hasAnyLegalMove(turn);

    if (inCheck && !hasMove) {
      gameOver = true;
      isDraw = false;
      winner = oppositeColor(turn);
      statusMessage = 'Checkmate! ${colorName(winner!)} wins.';
      return;
    }

    if (!inCheck && !hasMove) {
      gameOver = true;
      isDraw = true;
      winner = null;
      statusMessage = 'Stalemate! Draw.';
      return;
    }

    gameOver = false;
    isDraw = false;
    winner = null;
    if (inCheck) {
      statusMessage = 'Check! ${colorName(turn)} to move.';
    } else {
      statusMessage = '${colorName(turn)} to move';
    }
  }

  bool hasAnyLegalMove(PieceColor color) {
    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        final ChessPiece? piece = board[row][col];
        if (piece == null || piece.color != color) continue;
        final List<ChessMove> moves =
            legalMovesForPiece(Position(row, col), board, enPassantTarget);
        if (moves.isNotEmpty) return true;
      }
    }
    return false;
  }

  bool isKingInCheck(PieceColor color, List<List<ChessPiece?>> sourceBoard) {
    Position? kingPos;
    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        final ChessPiece? piece = sourceBoard[row][col];
        if (piece != null && piece.type == PieceType.king && piece.color == color) {
          kingPos = Position(row, col);
          break;
        }
      }
    }

    if (kingPos == null) return true;
    return isSquareAttacked(kingPos, oppositeColor(color), sourceBoard);
  }

  bool isSquareAttacked(
    Position target,
    PieceColor byColor,
    List<List<ChessPiece?>> sourceBoard,
  ) {
    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 8; col++) {
        final ChessPiece? piece = sourceBoard[row][col];
        if (piece == null || piece.color != byColor) continue;
        if (pieceAttacksSquare(
          from: Position(row, col),
          piece: piece,
          target: target,
          sourceBoard: sourceBoard,
        )) {
          return true;
        }
      }
    }
    return false;
  }

  bool pieceAttacksSquare({
    required Position from,
    required ChessPiece piece,
    required Position target,
    required List<List<ChessPiece?>> sourceBoard,
  }) {
    switch (piece.type) {
      case PieceType.pawn:
        final int dir = piece.color == PieceColor.white ? -1 : 1;
        return target.row == from.row + dir &&
            (target.col == from.col - 1 || target.col == from.col + 1);
      case PieceType.knight:
        final int dr = (target.row - from.row).abs();
        final int dc = (target.col - from.col).abs();
        return (dr == 2 && dc == 1) || (dr == 1 && dc == 2);
      case PieceType.bishop:
        return attacksBySliding(
          from,
          target,
          sourceBoard,
          const <List<int>>[
            <int>[1, 1],
            <int>[1, -1],
            <int>[-1, 1],
            <int>[-1, -1],
          ],
        );
      case PieceType.rook:
        return attacksBySliding(
          from,
          target,
          sourceBoard,
          const <List<int>>[
            <int>[1, 0],
            <int>[-1, 0],
            <int>[0, 1],
            <int>[0, -1],
          ],
        );
      case PieceType.queen:
        return attacksBySliding(
          from,
          target,
          sourceBoard,
          const <List<int>>[
            <int>[1, 1],
            <int>[1, -1],
            <int>[-1, 1],
            <int>[-1, -1],
            <int>[1, 0],
            <int>[-1, 0],
            <int>[0, 1],
            <int>[0, -1],
          ],
        );
      case PieceType.king:
        return (target.row - from.row).abs() <= 1 &&
            (target.col - from.col).abs() <= 1;
    }
  }

  bool attacksBySliding(
    Position from,
    Position target,
    List<List<ChessPiece?>> sourceBoard,
    List<List<int>> directions,
  ) {
    for (final List<int> dir in directions) {
      int row = from.row + dir[0];
      int col = from.col + dir[1];
      while (insideBoard(row, col)) {
        if (row == target.row && col == target.col) return true;
        if (sourceBoard[row][col] != null) break;
        row += dir[0];
        col += dir[1];
      }
    }
    return false;
  }

  List<ChessMove> generatePseudoMoves(
    Position from,
    ChessPiece piece,
    List<List<ChessPiece?>> sourceBoard,
    Position? epTarget, {
    required bool includeCastling,
  }) {
    switch (piece.type) {
      case PieceType.pawn:
        return pawnMoves(from, piece, sourceBoard, epTarget);
      case PieceType.knight:
        return knightMoves(from, piece, sourceBoard);
      case PieceType.bishop:
        return slidingMoves(
          from,
          piece,
          sourceBoard,
          const <List<int>>[
            <int>[1, 1],
            <int>[1, -1],
            <int>[-1, 1],
            <int>[-1, -1],
          ],
        );
      case PieceType.rook:
        return slidingMoves(
          from,
          piece,
          sourceBoard,
          const <List<int>>[
            <int>[1, 0],
            <int>[-1, 0],
            <int>[0, 1],
            <int>[0, -1],
          ],
        );
      case PieceType.queen:
        return slidingMoves(
          from,
          piece,
          sourceBoard,
          const <List<int>>[
            <int>[1, 1],
            <int>[1, -1],
            <int>[-1, 1],
            <int>[-1, -1],
            <int>[1, 0],
            <int>[-1, 0],
            <int>[0, 1],
            <int>[0, -1],
          ],
        );
      case PieceType.king:
        return kingMoves(
          from,
          piece,
          sourceBoard,
          includeCastling: includeCastling,
        );
    }
  }

  List<ChessMove> pawnMoves(
    Position from,
    ChessPiece piece,
    List<List<ChessPiece?>> sourceBoard,
    Position? epTarget,
  ) {
    final List<ChessMove> moves = <ChessMove>[];
    final int dir = piece.color == PieceColor.white ? -1 : 1;
    final int startRow = piece.color == PieceColor.white ? 6 : 1;
    final int promotionRow = piece.color == PieceColor.white ? 0 : 7;

    final int oneStepRow = from.row + dir;
    if (insideBoard(oneStepRow, from.col) && sourceBoard[oneStepRow][from.col] == null) {
      moves.add(
        ChessMove(
          from: from,
          to: Position(oneStepRow, from.col),
          promotion: oneStepRow == promotionRow ? PieceType.queen : null,
        ),
      );

      final int twoStepRow = from.row + (2 * dir);
      if (from.row == startRow && sourceBoard[twoStepRow][from.col] == null) {
        moves.add(ChessMove(from: from, to: Position(twoStepRow, from.col)));
      }
    }

    for (final int dc in const <int>[-1, 1]) {
      final int captureRow = from.row + dir;
      final int captureCol = from.col + dc;
      if (!insideBoard(captureRow, captureCol)) continue;

      final ChessPiece? targetPiece = sourceBoard[captureRow][captureCol];
      if (targetPiece != null && targetPiece.color != piece.color) {
        moves.add(
          ChessMove(
            from: from,
            to: Position(captureRow, captureCol),
            promotion: captureRow == promotionRow ? PieceType.queen : null,
          ),
        );
      }

      if (epTarget != null && epTarget == Position(captureRow, captureCol)) {
        final ChessPiece? adjacent = sourceBoard[from.row][captureCol];
        if (adjacent != null &&
            adjacent.type == PieceType.pawn &&
            adjacent.color != piece.color) {
          moves.add(
            ChessMove(
              from: from,
              to: Position(captureRow, captureCol),
              isEnPassant: true,
            ),
          );
        }
      }
    }

    return moves;
  }

  List<ChessMove> knightMoves(
    Position from,
    ChessPiece piece,
    List<List<ChessPiece?>> sourceBoard,
  ) {
    final List<ChessMove> moves = <ChessMove>[];
    const List<List<int>> jumps = <List<int>>[
      <int>[2, 1],
      <int>[2, -1],
      <int>[-2, 1],
      <int>[-2, -1],
      <int>[1, 2],
      <int>[1, -2],
      <int>[-1, 2],
      <int>[-1, -2],
    ];

    for (final List<int> jump in jumps) {
      final int row = from.row + jump[0];
      final int col = from.col + jump[1];
      if (!insideBoard(row, col)) continue;

      final ChessPiece? target = sourceBoard[row][col];
      if (target == null || target.color != piece.color) {
        moves.add(ChessMove(from: from, to: Position(row, col)));
      }
    }

    return moves;
  }

  List<ChessMove> slidingMoves(
    Position from,
    ChessPiece piece,
    List<List<ChessPiece?>> sourceBoard,
    List<List<int>> directions,
  ) {
    final List<ChessMove> moves = <ChessMove>[];
    for (final List<int> dir in directions) {
      int row = from.row + dir[0];
      int col = from.col + dir[1];
      while (insideBoard(row, col)) {
        final ChessPiece? target = sourceBoard[row][col];
        if (target == null) {
          moves.add(ChessMove(from: from, to: Position(row, col)));
        } else {
          if (target.color != piece.color) {
            moves.add(ChessMove(from: from, to: Position(row, col)));
          }
          break;
        }
        row += dir[0];
        col += dir[1];
      }
    }
    return moves;
  }

  List<ChessMove> kingMoves(
    Position from,
    ChessPiece piece,
    List<List<ChessPiece?>> sourceBoard, {
    required bool includeCastling,
  }) {
    final List<ChessMove> moves = <ChessMove>[];
    for (int dr = -1; dr <= 1; dr++) {
      for (int dc = -1; dc <= 1; dc++) {
        if (dr == 0 && dc == 0) continue;
        final int row = from.row + dr;
        final int col = from.col + dc;
        if (!insideBoard(row, col)) continue;

        final ChessPiece? target = sourceBoard[row][col];
        if (target == null || target.color != piece.color) {
          moves.add(ChessMove(from: from, to: Position(row, col)));
        }
      }
    }

    if (!includeCastling || piece.hasMoved) return moves;
    if (isKingInCheck(piece.color, sourceBoard)) return moves;

    if (canCastle(from, piece, sourceBoard, kingSide: true)) {
      moves.add(ChessMove(from: from, to: Position(from.row, 6), isCastling: true));
    }

    if (canCastle(from, piece, sourceBoard, kingSide: false)) {
      moves.add(ChessMove(from: from, to: Position(from.row, 2), isCastling: true));
    }

    return moves;
  }

  bool canCastle(
    Position kingPos,
    ChessPiece king,
    List<List<ChessPiece?>> sourceBoard, {
    required bool kingSide,
  }) {
    final int row = kingPos.row;
    final int rookCol = kingSide ? 7 : 0;
    final ChessPiece? rook = sourceBoard[row][rookCol];

    if (rook == null ||
        rook.type != PieceType.rook ||
        rook.color != king.color ||
        rook.hasMoved) {
      return false;
    }

    final List<int> emptyCols = kingSide ? <int>[5, 6] : <int>[1, 2, 3];
    for (final int col in emptyCols) {
      if (sourceBoard[row][col] != null) return false;
    }

    final List<int> safeCols = kingSide ? <int>[5, 6] : <int>[3, 2];
    for (final int col in safeCols) {
      if (isSquareAttacked(Position(row, col), oppositeColor(king.color), sourceBoard)) {
        return false;
      }
    }

    return true;
  }

  void applyMoveToBoard(List<List<ChessPiece?>> targetBoard, ChessMove move) {
    final ChessPiece piece = targetBoard[move.from.row][move.from.col]!;

    if (move.isEnPassant) {
      targetBoard[move.from.row][move.to.col] = null;
    }

    targetBoard[move.from.row][move.from.col] = null;

    ChessPiece movedPiece = piece.copyWith(hasMoved: true);
    if (move.promotion != null) {
      movedPiece = ChessPiece(
        type: move.promotion!,
        color: piece.color,
        hasMoved: true,
      );
    }
    targetBoard[move.to.row][move.to.col] = movedPiece;

    if (move.isCastling) {
      final int row = move.from.row;
      if (move.to.col == 6) {
        final ChessPiece? rook = targetBoard[row][7];
        targetBoard[row][7] = null;
        if (rook != null) {
          targetBoard[row][5] = rook.copyWith(hasMoved: true);
        }
      } else if (move.to.col == 2) {
        final ChessPiece? rook = targetBoard[row][0];
        targetBoard[row][0] = null;
        if (rook != null) {
          targetBoard[row][3] = rook.copyWith(hasMoved: true);
        }
      }
    }
  }

  List<List<ChessPiece?>> cloneBoard(List<List<ChessPiece?>> sourceBoard) {
    return List<List<ChessPiece?>>.generate(
      8,
      (int row) => List<ChessPiece?>.generate(8, (int col) {
        final ChessPiece? piece = sourceBoard[row][col];
        return piece == null ? null : piece.copyWith();
      }),
    );
  }

  bool insideBoard(int row, int col) {
    return row >= 0 && row < 8 && col >= 0 && col < 8;
  }

  String colorName(PieceColor color) {
    return color == PieceColor.white ? 'White' : 'Black';
  }
}

String pieceSymbol(ChessPiece piece) {
  if (piece.color == PieceColor.white) {
    switch (piece.type) {
      case PieceType.king:
        return '\u2654';
      case PieceType.queen:
        return '\u2655';
      case PieceType.rook:
        return '\u2656';
      case PieceType.bishop:
        return '\u2657';
      case PieceType.knight:
        return '\u2658';
      case PieceType.pawn:
        return '\u2659';
    }
  } else {
    switch (piece.type) {
      case PieceType.king:
        return '\u265A';
      case PieceType.queen:
        return '\u265B';
      case PieceType.rook:
        return '\u265C';
      case PieceType.bishop:
        return '\u265D';
      case PieceType.knight:
        return '\u265E';
      case PieceType.pawn:
        return '\u265F';
    }
  }
}

