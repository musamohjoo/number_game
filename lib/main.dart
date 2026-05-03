import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const NumberMazeApp());
}

class NumberMazeApp extends StatelessWidget {
  const NumberMazeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Number Maze',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF101318),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFFCF5A),
          brightness: Brightness.dark,
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(fontWeight: FontWeight.w900),
          titleLarge: TextStyle(fontWeight: FontWeight.w800),
          bodyMedium: TextStyle(height: 1.35),
        ),
      ),
      home: const NumberMazeScreen(),
    );
  }
}

class NumberMazeScreen extends StatefulWidget {
  const NumberMazeScreen({super.key});

  @override
  State<NumberMazeScreen> createState() => _NumberMazeScreenState();
}

class _NumberMazeScreenState extends State<NumberMazeScreen> {
  static const List<String> _maze = [
    '...........',
    '.#####.###.',
    '...#...#...',
    '##.#.###.#.',
    '...#.....#.',
    '.#######.#.',
    '.#.....#.#.',
    '.#.###.#.#.',
    '.#...#...#.',
    '.###.#####.',
    '.........G.',
  ];

  static const Map<MoveDirection, Offset> _steps = {
    MoveDirection.up: Offset(0, -1),
    MoveDirection.down: Offset(0, 1),
    MoveDirection.left: Offset(-1, 0),
    MoveDirection.right: Offset(1, 0),
  };

  final FocusNode _focusNode = FocusNode();
  MazePosition _player = const MazePosition(row: 0, col: 0);
  MazePosition? _blockedCell;
  int _number = 1;
  int _score = 0;
  int _moves = 0;
  bool _won = false;
  String _message = 'Move the number through the maze to the green goal.';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _move(MoveDirection direction) {
    if (_won) {
      return;
    }

    final step = _steps[direction]!;
    final next = MazePosition(
      row: _player.row + step.dy.toInt(),
      col: _player.col + step.dx.toInt(),
    );
    final tile = _tileAt(next);

    if (tile == null || tile == '#') {
      setState(() {
        _blockedCell = next;
        _message = 'That wall is locked. Try another route.';
      });
      return;
    }

    setState(() {
      _player = next;
      _blockedCell = null;
      _moves += 1;
      _number += 1;
      _score += _number;
      _won = tile == 'G';
      _message = _won
          ? 'You reached the goal with $_score points.'
          : 'Every valid step grows your number and score.';
    });
  }

  String? _tileAt(MazePosition position) {
    if (position.row < 0 ||
        position.row >= _maze.length ||
        position.col < 0 ||
        position.col >= _maze[position.row].length) {
      return null;
    }
    return _maze[position.row][position.col];
  }

  void _reset() {
    setState(() {
      _player = const MazePosition(row: 0, col: 0);
      _blockedCell = null;
      _number = 1;
      _score = 0;
      _moves = 0;
      _won = false;
      _message = 'Move the number through the maze to the green goal.';
    });
    _focusNode.requestFocus();
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    final direction = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp || LogicalKeyboardKey.keyW => MoveDirection.up,
      LogicalKeyboardKey.arrowDown ||
      LogicalKeyboardKey.keyS => MoveDirection.down,
      LogicalKeyboardKey.arrowLeft ||
      LogicalKeyboardKey.keyA => MoveDirection.left,
      LogicalKeyboardKey.arrowRight ||
      LogicalKeyboardKey.keyD => MoveDirection.right,
      _ => null,
    };

    if (direction == null) {
      return KeyEventResult.ignored;
    }

    _move(direction);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      onKeyEvent: _handleKey,
      autofocus: true,
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 860;
              final boardSize = isWide
                  ? (constraints.maxHeight - 64).clamp(420.0, 660.0)
                  : constraints.maxWidth.clamp(280.0, 620.0);

              return DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF101318),
                      Color(0xFF17201D),
                      Color(0xFF151923),
                    ],
                  ),
                ),
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(18),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1120),
                      child: isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: _SidePanel(
                                    score: _score,
                                    number: _number,
                                    moves: _moves,
                                    message: _message,
                                    reset: _reset,
                                  ),
                                ),
                                const SizedBox(width: 24),
                                _GameBoard(
                                  maze: _maze,
                                  player: _player,
                                  blockedCell: _blockedCell,
                                  number: _number,
                                  size: boardSize,
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                _SidePanel(
                                  score: _score,
                                  number: _number,
                                  moves: _moves,
                                  message: _message,
                                  reset: _reset,
                                ),
                                const SizedBox(height: 18),
                                _GameBoard(
                                  maze: _maze,
                                  player: _player,
                                  blockedCell: _blockedCell,
                                  number: _number,
                                  size: boardSize,
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: _MoveControls(onMove: _move),
        ),
      ),
    );
  }
}

class _SidePanel extends StatelessWidget {
  const _SidePanel({
    required this.score,
    required this.number,
    required this.moves,
    required this.message,
    required this.reset,
  });

  final int score;
  final int number;
  final int moves;
  final String message;
  final VoidCallback reset;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Number Maze', style: Theme.of(context).textTheme.headlineLarge),
        const SizedBox(height: 8),
        Text(
          message,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _StatTile(label: 'Score', value: score.toString()),
            _StatTile(label: 'Number', value: number.toString()),
            _StatTile(label: 'Moves', value: moves.toString()),
          ],
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: reset,
          icon: const Icon(Icons.refresh),
          label: const Text('Reset Game'),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 118,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF202835),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.58),
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _GameBoard extends StatelessWidget {
  const _GameBoard({
    required this.maze,
    required this.player,
    required this.blockedCell,
    required this.number,
    required this.size,
  });

  final List<String> maze;
  final MazePosition player;
  final MazePosition? blockedCell;
  final int number;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF191F28),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 40,
            offset: Offset(0, 20),
          ),
        ],
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: maze.first.length,
          crossAxisSpacing: 4,
          mainAxisSpacing: 4,
        ),
        itemCount: maze.length * maze.first.length,
        itemBuilder: (context, index) {
          final row = index ~/ maze.first.length;
          final col = index % maze.first.length;
          final position = MazePosition(row: row, col: col);
          final tile = maze[row][col];
          final isPlayer = player == position;
          final isBlocked = blockedCell == position;

          return _MazeTile(
            tile: tile,
            position: position,
            isPlayer: isPlayer,
            isBlocked: isBlocked,
            playerNumber: number,
          );
        },
      ),
    );
  }
}

class _MazeTile extends StatelessWidget {
  const _MazeTile({
    required this.tile,
    required this.position,
    required this.isPlayer,
    required this.isBlocked,
    required this.playerNumber,
  });

  final String tile;
  final MazePosition position;
  final bool isPlayer;
  final bool isBlocked;
  final int playerNumber;

  @override
  Widget build(BuildContext context) {
    final background = switch ((tile, isPlayer, isBlocked)) {
      (_, true, _) => const Color(0xFFFFCF5A),
      (_, _, true) => const Color(0xFFF26D6D),
      ('#', _, _) => const Color(0xFF384457),
      ('G', _, _) => const Color(0xFF59D98E),
      _ => const Color(0xFFEFF3EA),
    };
    final foreground = tile == '#' ? Colors.white38 : const Color(0xFF151923);
    final text = switch ((tile, isPlayer)) {
      (_, true) => playerNumber.toString(),
      ('#', _) => '',
      ('G', _) => '★',
      _ => (((position.row + position.col) % 9) + 1).toString(),
    };

    return AnimatedScale(
      scale: isPlayer ? 1.08 : (isBlocked ? 0.88 : 1),
      duration: const Duration(milliseconds: 130),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(6),
          boxShadow: isPlayer
              ? const [
                  BoxShadow(
                    color: Color(0x55FFCF5A),
                    blurRadius: 18,
                    offset: Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Text(
              text,
              style: TextStyle(
                color: foreground,
                fontWeight: FontWeight.w900,
                fontSize: 22,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MoveControls extends StatelessWidget {
  const _MoveControls({required this.onMove});

  final ValueChanged<MoveDirection> onMove;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF111720),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _MoveButton(
              icon: Icons.keyboard_arrow_left,
              label: 'Move left',
              onPressed: () => onMove(MoveDirection.left),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MoveButton(
                  icon: Icons.keyboard_arrow_up,
                  label: 'Move up',
                  onPressed: () => onMove(MoveDirection.up),
                ),
                const SizedBox(height: 8),
                _MoveButton(
                  icon: Icons.keyboard_arrow_down,
                  label: 'Move down',
                  onPressed: () => onMove(MoveDirection.down),
                ),
              ],
            ),
            _MoveButton(
              icon: Icons.keyboard_arrow_right,
              label: 'Move right',
              onPressed: () => onMove(MoveDirection.right),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoveButton extends StatelessWidget {
  const _MoveButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Tooltip(
        message: label,
        child: SizedBox.square(
          dimension: 58,
          child: FilledButton.tonal(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              padding: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Icon(icon, size: 34),
          ),
        ),
      ),
    );
  }
}

enum MoveDirection { up, down, left, right }

@immutable
class MazePosition {
  const MazePosition({required this.row, required this.col});

  final int row;
  final int col;

  @override
  bool operator ==(Object other) {
    return other is MazePosition && row == other.row && col == other.col;
  }

  @override
  int get hashCode => Object.hash(row, col);
}
