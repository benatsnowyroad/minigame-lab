import 'package:flutter/material.dart';

enum TileType { empty, wall, player, target }

class Level {
  final List<List<int>> grid;
  final (int, int) playerStart;
  final (int, int) targetPos;

  const Level({required this.grid, required this.playerStart, required this.targetPos});
}

// 0 = empty, 1 = wall
final levels = [
  // Level 1: Tutorial - one move right to win (wall behind you)
  Level(
    grid: [
      [1, 1, 1, 1, 1, 1, 1, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 1, 1, 1, 1, 1, 1, 1],
    ],
    playerStart: (1, 4),  // Against left wall
    targetPos: (2, 4),    // Just one step right - trivially solvable
  ),
  // Level 2: Learn to use corners - push down, then right
  Level(
    grid: [
      [1, 1, 1, 1, 1, 1, 1, 1],
      [1, 0, 1, 0, 0, 0, 0, 1],
      [1, 0, 1, 0, 0, 0, 0, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 1, 1, 1, 1, 1, 1, 1],
    ],
    playerStart: (1, 1),  // Next to top-left corner
    targetPos: (6, 6),
  ),
  // Level 3: Stepping stones - use pillars
  Level(
    grid: [
      [1, 1, 1, 1, 1, 1, 1, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 0, 1, 0, 1, 0, 0, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 0, 1, 0, 1, 0, 0, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 1, 1, 1, 1, 1, 1, 1],
    ],
    playerStart: (1, 1),
    targetPos: (6, 6),
  ),
  // Level 4: Corridor navigation
  Level(
    grid: [
      [1, 1, 1, 1, 1, 1, 1, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 1, 1, 1, 1, 1, 0, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 0, 1, 1, 1, 1, 1, 1],
      [1, 0, 0, 0, 0, 0, 0, 1],
      [1, 1, 1, 1, 1, 1, 0, 1],
      [1, 1, 1, 1, 1, 1, 1, 1],
    ],
    playerStart: (1, 1),
    targetPos: (6, 5),
  ),
  // Level 5: The gauntlet
  Level(
    grid: [
      [1, 1, 1, 1, 1, 1, 1, 1],
      [1, 0, 0, 1, 0, 0, 0, 1],
      [1, 1, 0, 1, 0, 1, 0, 1],
      [1, 0, 0, 0, 0, 1, 0, 1],
      [1, 0, 1, 1, 0, 0, 0, 1],
      [1, 0, 1, 0, 0, 1, 0, 1],
      [1, 0, 0, 0, 0, 1, 0, 1],
      [1, 1, 1, 1, 1, 1, 1, 1],
    ],
    playerStart: (1, 1),
    targetPos: (6, 6),
  ),
];

class PushGameScreen extends StatefulWidget {
  const PushGameScreen({super.key});

  @override
  State<PushGameScreen> createState() => _PushGameScreenState();
}

class _PushGameScreenState extends State<PushGameScreen> with SingleTickerProviderStateMixin {
  int currentLevel = 0;
  late int playerX, playerY;
  bool hasWon = false;
  late AnimationController _animController;
  late Animation<double> _bounceAnim;

  static const bgColor = Color(0xFF1A1A2E);
  static const wallColor = Color(0xFF3D3D5C);
  static const playerColor = Color(0xFF4ECDC4);
  static const targetColor = Color(0xFFFFE66D);
  static const floorColor = Color(0xFF16213E);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _bounceAnim = Tween<double>(begin: 1.0, end: 0.85).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeInOut),
    );
    _loadLevel();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _loadLevel() {
    final level = levels[currentLevel];
    playerX = level.playerStart.$1;
    playerY = level.playerStart.$2;
    hasWon = false;
  }

  bool _isWall(int x, int y) {
    final grid = levels[currentLevel].grid;
    if (x < 0 || x >= 8 || y < 0 || y >= 8) return true;
    return grid[y][x] == 1;
  }

  void _tryMove(int dx, int dy) {
    if (hasWon) return;

    final behindX = playerX - dx;
    final behindY = playerY - dy;

    if (!_isWall(behindX, behindY)) {
      _animController.forward().then((_) => _animController.reverse());
      return;
    }

    final newX = playerX + dx;
    final newY = playerY + dy;

    if (_isWall(newX, newY)) return;

    setState(() {
      playerX = newX;
      playerY = newY;

      final target = levels[currentLevel].targetPos;
      if (playerX == target.$1 && playerY == target.$2) {
        hasWon = true;
      }
    });
  }

  void _restart() {
    setState(_loadLevel);
  }

  void _nextLevel() {
    if (currentLevel < levels.length - 1) {
      setState(() {
        currentLevel++;
        _loadLevel();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildGrid()),
            if (hasWon) _buildWinOverlay(),
            _buildControls(),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'LEVEL ${currentLevel + 1}/${levels.length}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          IconButton(
            onPressed: _restart,
            icon: const Icon(Icons.refresh, color: Colors.white70, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildGrid() {
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: floorColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(8),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8,
              crossAxisSpacing: 2,
              mainAxisSpacing: 2,
            ),
            itemCount: 64,
            itemBuilder: (context, index) {
              final x = index % 8;
              final y = index ~/ 8;
              return _buildTile(x, y);
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTile(int x, int y) {
    final grid = levels[currentLevel].grid;
    final target = levels[currentLevel].targetPos;
    final isPlayer = x == playerX && y == playerY;
    final isTarget = x == target.$1 && y == target.$2;
    final isWall = grid[y][x] == 1;

    Color tileColor = floorColor;
    Widget? child;

    if (isWall) {
      tileColor = wallColor;
    } else if (isTarget && !isPlayer) {
      tileColor = floorColor;
      child = Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          border: Border.all(color: targetColor, width: 3),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Center(
          child: Icon(Icons.star, color: targetColor.withValues(alpha: 0.7), size: 16),
        ),
      );
    }

    if (isPlayer) {
      child = AnimatedBuilder(
        animation: _bounceAnim,
        builder: (context, _) => Transform.scale(
          scale: _bounceAnim.value,
          child: Container(
            margin: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: hasWon ? targetColor : playerColor,
              borderRadius: BorderRadius.circular(6),
              boxShadow: [
                BoxShadow(
                  color: (hasWon ? targetColor : playerColor).withValues(alpha: 0.5),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: tileColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: child,
    );
  }

  Widget _buildWinOverlay() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          const Text(
            'LEVEL COMPLETE!',
            style: TextStyle(
              color: targetColor,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 12),
          if (currentLevel < levels.length - 1)
            ElevatedButton(
              onPressed: _nextLevel,
              style: ElevatedButton.styleFrom(
                backgroundColor: targetColor,
                foregroundColor: bgColor,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text(
                'NEXT LEVEL',
                style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
              ),
            )
          else
            const Text(
              'YOU BEAT ALL LEVELS!',
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildArrowButton(Icons.keyboard_arrow_up, () => _tryMove(0, -1)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildArrowButton(Icons.keyboard_arrow_left, () => _tryMove(-1, 0)),
              const SizedBox(width: 60),
              _buildArrowButton(Icons.keyboard_arrow_right, () => _tryMove(1, 0)),
            ],
          ),
          const SizedBox(height: 8),
          _buildArrowButton(Icons.keyboard_arrow_down, () => _tryMove(0, 1)),
        ],
      ),
    );
  }

  Widget _buildArrowButton(IconData icon, VoidCallback onPressed) {
    return Material(
      color: wallColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          child: Icon(icon, color: Colors.white70, size: 36),
        ),
      ),
    );
  }
}

class AnimatedBuilder extends AnimatedWidget {
  final Widget Function(BuildContext, Widget?) builder;

  const AnimatedBuilder({
    super.key,
    required Animation<double> animation,
    required this.builder,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) => builder(context, null);
}
