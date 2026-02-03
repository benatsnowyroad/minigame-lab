import 'package:flutter/material.dart';

void main() => runApp(const TiltApp());

class TiltApp extends StatelessWidget {
  const TiltApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Tilt',
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF1B1B2F)),
    home: const TiltGame(),
  );
}

class TiltGame extends StatefulWidget {
  const TiltGame({super.key});
  @override
  State<TiltGame> createState() => _TiltGameState();
}

class _TiltGameState extends State<TiltGame> {
  static const int gridSize = 6;
  List<List<int>> grid = [];
  List<(int, int, int)> blocks = []; // (row, col, colorIdx)
  List<(int, int, int)> goals = [];
  int level = 1;
  int moves = 0;
  bool won = false;

  final colors = const [Color(0xFFFF6B6B), Color(0xFF4ECDC4), Color(0xFFFFE66D), Color(0xFF95E1D3)];

  @override
  void initState() {
    super.initState();
    _initLevel();
  }

  void _initLevel() {
    grid = List.generate(gridSize, (_) => List.filled(gridSize, 0));
    blocks = [];
    goals = [];
    moves = 0;
    won = false;

    // Generate level-specific puzzles
    switch (level % 5) {
      case 1:
        blocks = [(1, 1, 0), (1, 4, 1)];
        goals = [(4, 4, 0), (4, 1, 1)];
        _addWalls([(2, 2), (2, 3), (3, 2)]);
        break;
      case 2:
        blocks = [(0, 0, 0), (0, 5, 1), (5, 0, 2)];
        goals = [(5, 5, 0), (5, 2, 1), (0, 3, 2)];
        _addWalls([(2, 2), (3, 3), (2, 4)]);
        break;
      case 3:
        blocks = [(1, 1, 0), (1, 4, 1), (4, 1, 2), (4, 4, 3)];
        goals = [(4, 4, 0), (4, 1, 1), (1, 4, 2), (1, 1, 3)];
        _addWalls([(2, 2), (2, 3), (3, 2), (3, 3)]);
        break;
      case 4:
        blocks = [(0, 2, 0), (2, 0, 1), (2, 5, 2)];
        goals = [(5, 2, 0), (2, 5, 1), (2, 0, 2)];
        _addWalls([(1, 1), (1, 4), (4, 1), (4, 4)]);
        break;
      default:
        blocks = [(0, 0, 0), (0, 5, 1)];
        goals = [(5, 5, 0), (5, 0, 1)];
        _addWalls([(2, 2), (3, 3)]);
    }

    _updateGrid();
  }

  void _addWalls(List<(int, int)> positions) {
    for (var (r, c) in positions) {
      if (r >= 0 && r < gridSize && c >= 0 && c < gridSize) {
        grid[r][c] = -1;
      }
    }
  }

  void _updateGrid() {
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (grid[r][c] != -1) {
          grid[r][c] = 0;
        }
      }
    }
    for (int i = 0; i < blocks.length; i++) {
      var (r, c, _) = blocks[i];
      grid[r][c] = i + 1;
    }
  }

  void _tilt(int dr, int dc) {
    if (won) return;
    bool moved = false;

    // Sort blocks to process in correct order
    List<int> order = List.generate(blocks.length, (i) => i);
    if (dr > 0) {
      order.sort((a, b) => blocks[b].$1.compareTo(blocks[a].$1));
    } else if (dr < 0) {
      order.sort((a, b) => blocks[a].$1.compareTo(blocks[b].$1));
    } else if (dc > 0) {
      order.sort((a, b) => blocks[b].$2.compareTo(blocks[a].$2));
    } else if (dc < 0) {
      order.sort((a, b) => blocks[a].$2.compareTo(blocks[b].$2));
    }

    for (int idx in order) {
      var (r, c, colorIdx) = blocks[idx];
      int newR = r, newC = c;

      while (true) {
        int nextR = newR + dr;
        int nextC = newC + dc;
        if (nextR < 0 || nextR >= gridSize || nextC < 0 || nextC >= gridSize) break;
        if (grid[nextR][nextC] != 0) break;
        newR = nextR;
        newC = nextC;
      }

      if (newR != r || newC != c) {
        grid[r][c] = 0;
        grid[newR][newC] = idx + 1;
        blocks[idx] = (newR, newC, colorIdx);
        moved = true;
      }
    }

    if (moved) {
      setState(() {
        moves++;
        _checkWin();
      });
    }
  }

  void _checkWin() {
    for (var (gr, gc, gColor) in goals) {
      bool found = false;
      for (var (br, bc, bColor) in blocks) {
        if (br == gr && bc == gc && bColor == gColor) {
          found = true;
          break;
        }
      }
      if (!found) return;
    }
    won = true;
  }

  void _nextLevel() {
    setState(() {
      level++;
      _initLevel();
    });
  }

  void _reset() => setState(_initLevel);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Level $level', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  Text('Moves: $moves', style: const TextStyle(fontSize: 18, color: Colors.grey)),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Swipe to slide blocks to matching goals', style: TextStyle(color: Colors.grey)),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragEnd: (d) {
                  if (d.velocity.pixelsPerSecond.dx.abs() > 100) {
                    _tilt(0, d.velocity.pixelsPerSecond.dx > 0 ? 1 : -1);
                  }
                },
                onVerticalDragEnd: (d) {
                  if (d.velocity.pixelsPerSecond.dy.abs() > 100) {
                    _tilt(d.velocity.pixelsPerSecond.dy > 0 ? 1 : -1, 0);
                  }
                },
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: CustomPaint(
                      painter: TiltPainter(grid, blocks, goals, colors, won),
                      size: Size.infinite,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (won)
                    ElevatedButton(
                      onPressed: _nextLevel,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      child: const Text('Next Level'),
                    )
                  else
                    ElevatedButton(
                      onPressed: _reset,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[800]),
                      child: const Text('Reset'),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TiltPainter extends CustomPainter {
  final List<List<int>> grid;
  final List<(int, int, int)> blocks;
  final List<(int, int, int)> goals;
  final List<Color> colors;
  final bool won;

  TiltPainter(this.grid, this.blocks, this.goals, this.colors, this.won);

  @override
  void paint(Canvas canvas, Size size) {
    final cellSize = size.width / grid.length;
    final padding = cellSize * 0.08;

    // Draw grid background
    for (int r = 0; r < grid.length; r++) {
      for (int c = 0; c < grid.length; c++) {
        final rect = Rect.fromLTWH(c * cellSize + padding, r * cellSize + padding, cellSize - padding * 2, cellSize - padding * 2);
        if (grid[r][c] == -1) {
          canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)), Paint()..color = const Color(0xFF2D2D44));
        } else {
          canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(4)), Paint()..color = const Color(0xFF252538));
        }
      }
    }

    // Draw goals
    for (var (r, c, colorIdx) in goals) {
      final rect = Rect.fromLTWH(c * cellSize + padding * 2, r * cellSize + padding * 2, cellSize - padding * 4, cellSize - padding * 4);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(8)),
        Paint()..color = colors[colorIdx].withAlpha(60)..style = PaintingStyle.stroke..strokeWidth = 3,
      );
    }

    // Draw blocks
    for (var (r, c, colorIdx) in blocks) {
      final rect = Rect.fromLTWH(c * cellSize + padding * 2, r * cellSize + padding * 2, cellSize - padding * 4, cellSize - padding * 4);
      canvas.drawRRect(RRect.fromRectAndRadius(rect, const Radius.circular(8)), Paint()..color = colors[colorIdx]);
    }

    if (won) {
      final textPainter = TextPainter(
        text: const TextSpan(text: '✓ SOLVED!', style: TextStyle(fontSize: 32, color: Colors.green, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset((size.width - textPainter.width) / 2, size.height * 0.4));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
