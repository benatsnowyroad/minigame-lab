import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:collection';

void main() => runApp(const SlideApp());

class SlideApp extends StatelessWidget {
  const SlideApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Slide', debugShowCheckedModeBanner: false,
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF1a1a2e)),
    home: const SlideGame(),
  );
}

enum CellType { empty, wall, block, target }

class Pos {
  final int x, y;
  const Pos(this.x, this.y);
  Pos operator +(Pos o) => Pos(x + o.x, y + o.y);
  @override bool operator ==(Object o) => o is Pos && o.x == x && o.y == y;
  @override int get hashCode => x * 100 + y;
}

class Level {
  final int size;
  late List<List<CellType>> grid;
  late Pos target, goal;
  late List<Pos> blocks;
  int optimalMoves = 0;

  Level(this.size);

  static Level generate(int levelNum) {
    final rng = Random(levelNum * 42);
    final size = levelNum < 5 ? 5 : 6;
    final level = Level(size);
    level.grid = List.generate(size, (_) => List.filled(size, CellType.empty));

    // Place walls (more walls at higher levels)
    final wallCount = min(3 + levelNum ~/ 2, 8);
    for (int i = 0; i < wallCount; i++) {
      int x, y;
      do { x = rng.nextInt(size); y = rng.nextInt(size); }
      while (level.grid[y][x] != CellType.empty || (x == 0 && y == 0) || (x == size-1 && y == size-1));
      level.grid[y][x] = CellType.wall;
    }

    // Place goal on edge (except corners)
    final edges = <Pos>[];
    for (int i = 1; i < size - 1; i++) {
      edges.addAll([Pos(i, 0), Pos(i, size-1), Pos(0, i), Pos(size-1, i)]);
    }
    edges.removeWhere((p) => level.grid[p.y][p.x] == CellType.wall);
    level.goal = edges[rng.nextInt(edges.length)];

    // Place target block away from goal
    Pos? targetPos;
    for (int tries = 0; tries < 50; tries++) {
      final x = rng.nextInt(size), y = rng.nextInt(size);
      if (level.grid[y][x] == CellType.empty && Pos(x, y) != level.goal) {
        final dist = (x - level.goal.x).abs() + (y - level.goal.y).abs();
        if (dist >= 2) { targetPos = Pos(x, y); break; }
      }
    }
    level.target = targetPos ?? const Pos(1, 1);
    level.grid[level.target.y][level.target.x] = CellType.target;

    // Place some regular blocks
    level.blocks = [];
    final blockCount = min(1 + levelNum ~/ 3, 4);
    for (int i = 0; i < blockCount; i++) {
      for (int tries = 0; tries < 20; tries++) {
        final x = rng.nextInt(size), y = rng.nextInt(size);
        if (level.grid[y][x] == CellType.empty && Pos(x, y) != level.goal) {
          level.grid[y][x] = CellType.block;
          level.blocks.add(Pos(x, y));
          break;
        }
      }
    }

    // Calculate optimal solution via BFS
    level.optimalMoves = level._findOptimal();
    if (level.optimalMoves == 0) return Level.generate(levelNum + 100); // Regenerate if unsolvable
    return level;
  }

  int _findOptimal() {
    final dirs = [const Pos(0, -1), const Pos(0, 1), const Pos(-1, 0), const Pos(1, 0)];
    final start = _encodeState(target, blocks);
    final queue = Queue<(String, int)>()..add((start, 0));
    final visited = <String>{start};

    while (queue.isNotEmpty) {
      final (state, moves) = queue.removeFirst();
      final (tPos, bList) = _decodeState(state);
      if (tPos == goal) return moves;
      if (moves > 30) continue;

      for (final dir in dirs) {
        final (newTarget, newBlocks) = _simulateSlide(tPos, bList, dir);
        final newState = _encodeState(newTarget, newBlocks);
        if (!visited.contains(newState)) {
          visited.add(newState);
          queue.add((newState, moves + 1));
        }
      }
    }
    return 0;
  }

  String _encodeState(Pos t, List<Pos> b) => '${t.x},${t.y}|${b.map((p) => '${p.x},${p.y}').join(';')}';

  (Pos, List<Pos>) _decodeState(String s) {
    final parts = s.split('|');
    final tp = parts[0].split(',');
    final target = Pos(int.parse(tp[0]), int.parse(tp[1]));
    final blocks = parts[1].isEmpty ? <Pos>[] : parts[1].split(';').map((p) {
      final c = p.split(',');
      return Pos(int.parse(c[0]), int.parse(c[1]));
    }).toList();
    return (target, blocks);
  }

  (Pos, List<Pos>) _simulateSlide(Pos tPos, List<Pos> bList, Pos dir) {
    final allBlocks = [tPos, ...bList];
    final walls = <Pos>{};
    for (int y = 0; y < size; y++) {
      for (int x = 0; x < size; x++) {
        if (grid[y][x] == CellType.wall) walls.add(Pos(x, y));
      }
    }

    bool moved;
    do {
      moved = false;
      for (int i = 0; i < allBlocks.length; i++) {
        final next = allBlocks[i] + dir;
        if (next.x >= 0 && next.x < size && next.y >= 0 && next.y < size &&
            !walls.contains(next) && !allBlocks.contains(next)) {
          allBlocks[i] = next;
          moved = true;
        }
      }
    } while (moved);

    return (allBlocks[0], allBlocks.sublist(1));
  }
}

class SlideGame extends StatefulWidget {
  const SlideGame({super.key});
  @override State<SlideGame> createState() => _SlideGameState();
}

class _SlideGameState extends State<SlideGame> with TickerProviderStateMixin {
  int levelNum = 1, moves = 0;
  late Level level;
  late Pos targetPos;
  late List<Pos> blockPositions;
  bool animating = false, won = false;

  @override
  void initState() {
    super.initState();
    _loadLevel();
  }

  void _loadLevel() {
    level = Level.generate(levelNum);
    targetPos = level.target;
    blockPositions = List.from(level.blocks);
    moves = 0;
    won = false;
  }

  void _slide(Pos dir) {
    if (animating || won) return;
    setState(() => animating = true);

    final allBlocks = [targetPos, ...blockPositions];
    final walls = <Pos>{};
    for (int y = 0; y < level.size; y++) {
      for (int x = 0; x < level.size; x++) {
        if (level.grid[y][x] == CellType.wall) walls.add(Pos(x, y));
      }
    }

    bool moved;
    do {
      moved = false;
      for (int i = 0; i < allBlocks.length; i++) {
        final next = allBlocks[i] + dir;
        if (next.x >= 0 && next.x < level.size && next.y >= 0 && next.y < level.size &&
            !walls.contains(next) && !allBlocks.contains(next)) {
          allBlocks[i] = next;
          moved = true;
        }
      }
    } while (moved);

    final oldTarget = targetPos;
    targetPos = allBlocks[0];
    blockPositions = allBlocks.sublist(1);

    final didMove = oldTarget != targetPos || level.blocks.any((b) => !blockPositions.contains(b));
    if (didMove) moves++;

    Future.delayed(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      setState(() {
        animating = false;
        if (targetPos == level.goal) won = true;
      });
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final gridSize = min(screenSize.width * 0.9, screenSize.height * 0.6);
    final cellSize = gridSize / level.size;

    return Scaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanEnd: (d) {
          final v = d.velocity.pixelsPerSecond;
          if (v.dx.abs() > v.dy.abs()) {
            _slide(Pos(v.dx > 0 ? 1 : -1, 0));
          } else if (v.dy.abs() > 50) {
            _slide(Pos(0, v.dy > 0 ? 1 : -1));
          }
        },
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Text('LEVEL $levelNum', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white70)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Moves: $moves', style: const TextStyle(fontSize: 18, color: Colors.white54)),
                  const SizedBox(width: 20),
                  Text('Optimal: ${level.optimalMoves}', style: const TextStyle(fontSize: 18, color: Colors.greenAccent)),
                ],
              ),
              const Spacer(),
              Center(
                child: Container(
                  width: gridSize, height: gridSize,
                  decoration: BoxDecoration(
                    color: const Color(0xFF252547),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white24, width: 2),
                  ),
                  child: Stack(
                    children: [
                      // Grid lines
                      ...List.generate(level.size - 1, (i) => Positioned(
                        left: cellSize * (i + 1), top: 0, bottom: 0,
                        child: Container(width: 1, color: Colors.white10),
                      )),
                      ...List.generate(level.size - 1, (i) => Positioned(
                        top: cellSize * (i + 1), left: 0, right: 0,
                        child: Container(height: 1, color: Colors.white10),
                      )),
                      // Goal
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 200),
                        left: level.goal.x * cellSize + 4,
                        top: level.goal.y * cellSize + 4,
                        child: Container(
                          width: cellSize - 8, height: cellSize - 8,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.amber.withAlpha(180), width: 3),
                            boxShadow: [BoxShadow(color: Colors.amber.withAlpha(100), blurRadius: 12, spreadRadius: 2)],
                          ),
                        ),
                      ),
                      // Walls
                      ...List.generate(level.size, (y) => List.generate(level.size, (x) {
                        if (level.grid[y][x] != CellType.wall) return const SizedBox.shrink();
                        return Positioned(
                          left: x * cellSize + 3, top: y * cellSize + 3,
                          child: Container(
                            width: cellSize - 6, height: cellSize - 6,
                            decoration: BoxDecoration(
                              color: const Color(0xFF3a3a5c),
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        );
                      })).expand((e) => e),
                      // Regular blocks
                      ...blockPositions.map((pos) => AnimatedPositioned(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        left: pos.x * cellSize + 5, top: pos.y * cellSize + 5,
                        child: Container(
                          width: cellSize - 10, height: cellSize - 10,
                          decoration: BoxDecoration(
                            color: const Color(0xFF5a5a8a),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 4, offset: const Offset(2, 2))],
                          ),
                        ),
                      )),
                      // Target block
                      AnimatedPositioned(
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                        left: targetPos.x * cellSize + 5, top: targetPos.y * cellSize + 5,
                        child: Container(
                          width: cellSize - 10, height: cellSize - 10,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFFFFD700), Color(0xFFFF8C00)],
                              begin: Alignment.topLeft, end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(color: Colors.amber.withAlpha(150), blurRadius: 8, spreadRadius: 1),
                              BoxShadow(color: Colors.black38, blurRadius: 4, offset: const Offset(2, 2)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (won) ...[
                Text(
                  moves == level.optimalMoves ? '⭐ PERFECT! ⭐' : 'LEVEL COMPLETE!',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: moves == level.optimalMoves ? Colors.amber : Colors.greenAccent),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4a4a7a),
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  ),
                  onPressed: () => setState(() { levelNum++; _loadLevel(); }),
                  child: const Text('NEXT LEVEL', style: TextStyle(fontSize: 18)),
                ),
              ],
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => setState(_loadLevel),
                child: const Text('RESTART', style: TextStyle(color: Colors.white38)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
