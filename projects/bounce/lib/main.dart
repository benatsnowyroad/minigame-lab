import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const BounceApp());

class BounceApp extends StatelessWidget {
  const BounceApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Bounce', debugShowCheckedModeBanner: false,
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF0D0D0D)),
    home: const GameScreen(),
  );
}

enum CellType { empty, launcher, target, deflectorNE, deflectorNW }

class Cell {
  final int row, col;
  CellType type;
  bool hit = false;
  Cell(this.row, this.col, {this.type = CellType.empty});
}

class Ball {
  Offset pos;
  Offset dir;
  List<Offset> trail = [];
  bool active = false;
  
  Ball(this.pos, this.dir);
  
  void step(double speed) {
    trail.add(pos);
    if (trail.length > 200) trail.removeAt(0);
    pos += dir * speed;
  }
}

class Level {
  final int rows, cols;
  final List<List<Cell>> grid;
  Cell? launcher;
  final List<Cell> targets = [];
  int deflectorsAvailable;
  
  Level(this.rows, this.cols, this.deflectorsAvailable) 
    : grid = List.generate(rows, (r) => List.generate(cols, (c) => Cell(r, c)));
  
  Cell at(int r, int c) => grid[r][c];
  bool isValid(int r, int c) => r >= 0 && r < rows && c >= 0 && c < cols;
  
  bool allTargetsHit() => targets.every((t) => t.hit);
  
  static Level generate(int levelNum) {
    final rng = Random(levelNum * 53);
    final level = Level(8, 6, 2 + (levelNum ~/ 2).clamp(0, 4));
    
    // Place launcher on left edge
    final launcherRow = 1 + rng.nextInt(level.rows - 2);
    level.grid[launcherRow][0].type = CellType.launcher;
    level.launcher = level.grid[launcherRow][0];
    
    // Place targets
    final numTargets = 1 + (levelNum ~/ 3).clamp(0, 3);
    for (int i = 0; i < numTargets; i++) {
      int r, c;
      int attempts = 0;
      do {
        r = rng.nextInt(level.rows);
        c = 2 + rng.nextInt(level.cols - 2);
        attempts++;
      } while (attempts < 20 && level.grid[r][c].type != CellType.empty);
      
      if (level.grid[r][c].type == CellType.empty) {
        level.grid[r][c].type = CellType.target;
        level.targets.add(level.grid[r][c]);
      }
    }
    
    return level;
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int levelNum = 1;
  late Level level;
  Ball? ball;
  int deflectorsUsed = 0;
  bool levelComplete = false;
  bool levelFailed = false;
  Size? screenSize;
  double cellSize = 50;
  
  @override
  void initState() {
    super.initState();
    _initLevel();
    _controller = AnimationController(vsync: this, duration: const Duration(days: 1))
      ..addListener(_update)
      ..repeat();
  }
  
  void _initLevel() {
    level = Level.generate(levelNum);
    ball = null;
    deflectorsUsed = 0;
    levelComplete = false;
    levelFailed = false;
    for (final t in level.targets) t.hit = false;
  }
  
  Offset _cellCenter(int row, int col) {
    final gridWidth = level.cols * cellSize;
    final gridHeight = level.rows * cellSize;
    final offsetX = (screenSize!.width - gridWidth) / 2;
    final offsetY = (screenSize!.height - gridHeight) / 2;
    return Offset(offsetX + (col + 0.5) * cellSize, offsetY + (row + 0.5) * cellSize);
  }
  
  (int, int)? _posToCell(Offset pos) {
    final gridWidth = level.cols * cellSize;
    final gridHeight = level.rows * cellSize;
    final offsetX = (screenSize!.width - gridWidth) / 2;
    final offsetY = (screenSize!.height - gridHeight) / 2;
    
    final col = ((pos.dx - offsetX) / cellSize).floor();
    final row = ((pos.dy - offsetY) / cellSize).floor();
    
    if (level.isValid(row, col)) return (row, col);
    return null;
  }
  
  void _update() {
    if (ball == null || !ball!.active || screenSize == null) return;
    
    ball!.step(4.0);
    
    final gridWidth = level.cols * cellSize;
    final gridHeight = level.rows * cellSize;
    final offsetX = (screenSize!.width - gridWidth) / 2;
    final offsetY = (screenSize!.height - gridHeight) / 2;
    
    // Check bounds
    if (ball!.pos.dx < offsetX - 20 || ball!.pos.dx > offsetX + gridWidth + 20 ||
        ball!.pos.dy < offsetY - 20 || ball!.pos.dy > offsetY + gridHeight + 20) {
      ball!.active = false;
      if (!level.allTargetsHit()) {
        levelFailed = true;
      }
      setState(() {});
      return;
    }
    
    // Check cell interactions
    final cellPos = _posToCell(ball!.pos);
    if (cellPos != null) {
      final (row, col) = cellPos;
      final cell = level.at(row, col);
      final center = _cellCenter(row, col);
      final dist = (ball!.pos - center).distance;
      
      if (cell.type == CellType.target && dist < cellSize * 0.3 && !cell.hit) {
        cell.hit = true;
        if (level.allTargetsHit()) {
          levelComplete = true;
          ball!.active = false;
        }
      }
      
      // Deflector bounce (check if near center)
      if (dist < cellSize * 0.25) {
        if (cell.type == CellType.deflectorNE) {
          // NE deflector: swap and negate appropriately
          final newDir = Offset(ball!.dir.dy, ball!.dir.dx);
          if (newDir != ball!.dir) ball!.dir = newDir;
        } else if (cell.type == CellType.deflectorNW) {
          final newDir = Offset(-ball!.dir.dy, -ball!.dir.dx);
          if (newDir != ball!.dir) ball!.dir = newDir;
        }
      }
    }
    
    setState(() {});
  }
  
  void _launch() {
    if (ball != null && ball!.active) return;
    if (level.launcher == null) return;
    
    final startPos = _cellCenter(level.launcher!.row, level.launcher!.col);
    ball = Ball(startPos, const Offset(1, 0));
    ball!.active = true;
    levelFailed = false;
    
    // Reset targets
    for (final t in level.targets) t.hit = false;
    
    setState(() {});
  }
  
  void _onTapCell(int row, int col) {
    if (ball != null && ball!.active) return;
    if (levelComplete) return;
    
    final cell = level.at(row, col);
    if (cell.type == CellType.empty) {
      if (deflectorsUsed < level.deflectorsAvailable) {
        cell.type = CellType.deflectorNE;
        deflectorsUsed++;
      }
    } else if (cell.type == CellType.deflectorNE) {
      cell.type = CellType.deflectorNW;
    } else if (cell.type == CellType.deflectorNW) {
      cell.type = CellType.empty;
      deflectorsUsed--;
    }
    setState(() {});
  }
  
  void _reset() {
    for (final row in level.grid) {
      for (final cell in row) {
        if (cell.type == CellType.deflectorNE || cell.type == CellType.deflectorNW) {
          cell.type = CellType.empty;
        }
        cell.hit = false;
      }
    }
    ball = null;
    deflectorsUsed = 0;
    levelFailed = false;
    setState(() {});
  }
  
  void _nextLevel() {
    levelNum++;
    _initLevel();
    setState(() {});
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      screenSize = Size(constraints.maxWidth, constraints.maxHeight);
      cellSize = min(constraints.maxWidth / (level.cols + 1), constraints.maxHeight / (level.rows + 3));
      
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) {
          final pos = d.localPosition;
          
          // Check button taps
          if (pos.dy > screenSize!.height - 70) {
            if (levelComplete) {
              _nextLevel();
              return;
            }
            if (ball == null || !ball!.active) {
              if ((pos.dx - screenSize!.width / 2 + 80).abs() < 50) {
                _launch();
                return;
              }
              if ((pos.dx - screenSize!.width / 2 - 80).abs() < 50) {
                _reset();
                return;
              }
            }
          }
          
          final cellPos = _posToCell(pos);
          if (cellPos != null) _onTapCell(cellPos.$1, cellPos.$2);
        },
        child: CustomPaint(
          painter: GamePainter(
            level: level, ball: ball, cellSize: cellSize, screenSize: screenSize!,
            deflectorsUsed: deflectorsUsed, levelNum: levelNum,
            levelComplete: levelComplete, levelFailed: levelFailed,
          ),
          size: screenSize!,
        ),
      );
    });
  }
}

class GamePainter extends CustomPainter {
  final Level level;
  final Ball? ball;
  final double cellSize;
  final Size screenSize;
  final int deflectorsUsed;
  final int levelNum;
  final bool levelComplete;
  final bool levelFailed;
  
  GamePainter({required this.level, this.ball, required this.cellSize, 
    required this.screenSize, required this.deflectorsUsed, required this.levelNum,
    required this.levelComplete, required this.levelFailed});
  
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0D0D0D));
    
    final gridWidth = level.cols * cellSize;
    final gridHeight = level.rows * cellSize;
    final offsetX = (size.width - gridWidth) / 2;
    final offsetY = (size.height - gridHeight) / 2;
    
    // Draw grid
    for (int r = 0; r < level.rows; r++) {
      for (int c = 0; c < level.cols; c++) {
        final rect = Rect.fromLTWH(offsetX + c * cellSize, offsetY + r * cellSize, cellSize, cellSize);
        canvas.drawRect(rect, Paint()..color = Colors.white12..style = PaintingStyle.stroke);
        
        final cell = level.at(r, c);
        final center = rect.center;
        
        switch (cell.type) {
          case CellType.launcher:
            canvas.drawCircle(center, cellSize * 0.3, Paint()..color = Colors.blue);
            // Arrow
            final arrowTip = center + Offset(cellSize * 0.35, 0);
            canvas.drawLine(center, arrowTip, Paint()..color = Colors.white..strokeWidth = 3);
            break;
          case CellType.target:
            final color = cell.hit ? Colors.green : Colors.orange;
            canvas.drawCircle(center, cellSize * 0.25, Paint()..color = color);
            canvas.drawCircle(center, cellSize * 0.35, Paint()
              ..color = color.withAlpha(100)..style = PaintingStyle.stroke..strokeWidth = 2);
            break;
          case CellType.deflectorNE:
            _drawDeflector(canvas, center, true);
            break;
          case CellType.deflectorNW:
            _drawDeflector(canvas, center, false);
            break;
          case CellType.empty:
            break;
        }
      }
    }
    
    // Draw ball trail
    if (ball != null && ball!.trail.length > 1) {
      final path = Path()..moveTo(ball!.trail.first.dx, ball!.trail.first.dy);
      for (final pt in ball!.trail.skip(1)) {
        path.lineTo(pt.dx, pt.dy);
      }
      canvas.drawPath(path, Paint()..color = Colors.cyan.withAlpha(100)..style = PaintingStyle.stroke..strokeWidth = 2);
    }
    
    // Draw ball
    if (ball != null) {
      canvas.drawCircle(ball!.pos, 8, Paint()..color = Colors.white);
      canvas.drawCircle(ball!.pos, 12, Paint()..color = Colors.white.withAlpha(60)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    }
    
    // UI
    final tp = TextPainter(textDirection: TextDirection.ltr);
    
    tp.text = TextSpan(text: 'LEVEL $levelNum', 
      style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold));
    tp.layout(); tp.paint(canvas, const Offset(20, 20));
    
    tp.text = TextSpan(text: 'DEFLECTORS: ${level.deflectorsAvailable - deflectorsUsed}',
      style: const TextStyle(color: Colors.cyan, fontSize: 16));
    tp.layout(); tp.paint(canvas, Offset(size.width - tp.width - 20, 20));
    
    // Instructions / status
    String hint = '';
    if (levelComplete) {
      hint = 'LEVEL COMPLETE! Tap to continue';
    } else if (levelFailed) {
      hint = 'MISSED! Tap cells to adjust, LAUNCH to retry';
    } else if (ball == null || !ball!.active) {
      hint = 'Tap cells to place deflectors (/ or \\). LAUNCH when ready.';
    }
    
    if (hint.isNotEmpty) {
      tp.text = TextSpan(text: hint, style: const TextStyle(color: Colors.white54, fontSize: 14));
      tp.layout(); tp.paint(canvas, Offset((size.width - tp.width) / 2, size.height - 80));
    }
    
    // Buttons
    if (ball == null || !ball!.active) {
      _drawButton(canvas, Offset(size.width / 2 - 80, size.height - 50), 'LAUNCH', Colors.green);
      _drawButton(canvas, Offset(size.width / 2 + 80, size.height - 50), 'RESET', Colors.orange);
    }
    if (levelComplete) {
      _drawButton(canvas, Offset(size.width / 2, size.height - 50), 'NEXT', Colors.green);
    }
  }
  
  void _drawDeflector(Canvas canvas, Offset center, bool ne) {
    final half = cellSize * 0.3;
    final paint = Paint()..color = Colors.purple..strokeWidth = 4..strokeCap = StrokeCap.round;
    
    if (ne) {
      // Northeast: /
      canvas.drawLine(center + Offset(-half, half), center + Offset(half, -half), paint);
    } else {
      // Northwest: \
      canvas.drawLine(center + Offset(-half, -half), center + Offset(half, half), paint);
    }
  }
  
  void _drawButton(Canvas canvas, Offset center, String text, Color color) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: 80, height: 32), const Radius.circular(6));
    canvas.drawRRect(rect, Paint()..color = color.withAlpha(40));
    canvas.drawRRect(rect, Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 2);
    
    final tp = TextPainter(textDirection: TextDirection.ltr)
      ..text = TextSpan(text: text, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold))
      ..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }
  
  @override
  bool shouldRepaint(covariant GamePainter old) => true;
}
