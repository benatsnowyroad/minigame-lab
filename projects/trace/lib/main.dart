import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const TraceApp());

class TraceApp extends StatelessWidget {
  const TraceApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Trace', debugShowCheckedModeBanner: false,
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF0D0D0D)),
    home: const GameScreen(),
  );
}

class Cell {
  final int row, col;
  bool isWall;
  bool visited;
  Cell(this.row, this.col, {this.isWall = false, this.visited = false});
}

class Grid {
  final int rows, cols;
  final List<List<Cell>> cells;
  final List<Cell> path = [];
  int? startRow, startCol;
  
  Grid(this.rows, this.cols) : cells = List.generate(
    rows, (r) => List.generate(cols, (c) => Cell(r, c)));
  
  Cell at(int r, int c) => cells[r][c];
  
  bool isValid(int r, int c) => r >= 0 && r < rows && c >= 0 && c < cols;
  
  bool isAdjacent(Cell a, Cell b) {
    final dr = (a.row - b.row).abs();
    final dc = (a.col - b.col).abs();
    return (dr == 1 && dc == 0) || (dr == 0 && dc == 1);
  }
  
  int totalCells() => rows * cols - cells.expand((r) => r).where((c) => c.isWall).length;
  
  bool isComplete() => path.length == totalCells();
  
  void addToPath(Cell cell) {
    if (!cell.isWall && !cell.visited) {
      if (path.isEmpty || isAdjacent(path.last, cell)) {
        cell.visited = true;
        path.add(cell);
      }
    }
  }
  
  void clearPath() {
    for (final row in cells) {
      for (final cell in row) {
        cell.visited = false;
      }
    }
    path.clear();
  }
  
  static Grid generate(int level) {
    final rng = Random(level * 37);
    final size = 4 + (level ~/ 3).clamp(0, 2);
    final grid = Grid(size, size);
    
    // Add some walls for variety (ensure solvable)
    final numWalls = (level ~/ 2).clamp(0, 3);
    for (int i = 0; i < numWalls; i++) {
      int r, c;
      do {
        r = rng.nextInt(size);
        c = rng.nextInt(size);
      } while (grid.at(r, c).isWall || (r == 0 && c == 0));
      grid.at(r, c).isWall = true;
    }
    
    return grid;
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int level = 1;
  late Grid grid;
  bool levelComplete = false;
  bool isDragging = false;
  
  @override
  void initState() {
    super.initState();
    _initLevel();
  }
  
  void _initLevel() {
    grid = Grid.generate(level);
    levelComplete = false;
  }
  
  void _handleCellTap(int row, int col) {
    if (levelComplete) return;
    final cell = grid.at(row, col);
    
    if (grid.path.isEmpty) {
      grid.addToPath(cell);
    } else if (grid.path.length > 1 && cell == grid.path[grid.path.length - 2]) {
      // Backtrack
      grid.path.last.visited = false;
      grid.path.removeLast();
    } else {
      grid.addToPath(cell);
    }
    
    if (grid.isComplete()) {
      levelComplete = true;
    }
    setState(() {});
  }
  
  void _handleDrag(Offset localPos, Size cellSize, Offset gridOffset) {
    if (levelComplete) return;
    
    final col = ((localPos.dx - gridOffset.dx) / cellSize.width).floor();
    final row = ((localPos.dy - gridOffset.dy) / cellSize.height).floor();
    
    if (grid.isValid(row, col)) {
      final cell = grid.at(row, col);
      if (!cell.visited && !cell.isWall) {
        if (grid.path.isEmpty || grid.isAdjacent(grid.path.last, cell)) {
          grid.addToPath(cell);
          if (grid.isComplete()) levelComplete = true;
          setState(() {});
        }
      }
    }
  }
  
  void _reset() {
    grid.clearPath();
    levelComplete = false;
    setState(() {});
  }
  
  void _nextLevel() {
    level++;
    _initLevel();
    setState(() {});
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(child: _buildGrid()),
            _buildControls(),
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
          Text('LEVEL $level', style: const TextStyle(
            color: Colors.white70, fontSize: 18, fontWeight: FontWeight.bold)),
          Text('${grid.path.length} / ${grid.totalCells()}', style: TextStyle(
            color: levelComplete ? Colors.green : Colors.white54, fontSize: 18)),
        ],
      ),
    );
  }
  
  Widget _buildGrid() {
    return LayoutBuilder(builder: (context, constraints) {
      final gridSize = min(constraints.maxWidth, constraints.maxHeight) - 32;
      final cellSize = gridSize / grid.cols;
      
      return Center(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onPanStart: (d) => isDragging = true,
          onPanUpdate: (d) {
            if (isDragging) {
              final gridOffset = Offset(
                (constraints.maxWidth - gridSize) / 2,
                (constraints.maxHeight - gridSize) / 2,
              );
              _handleDrag(d.localPosition, Size(cellSize, cellSize), gridOffset);
            }
          },
          onPanEnd: (_) => isDragging = false,
          child: Container(
            width: gridSize,
            height: gridSize,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white24, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomPaint(
              painter: GridPainter(grid: grid, cellSize: cellSize),
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: grid.cols,
                ),
                itemCount: grid.rows * grid.cols,
                itemBuilder: (context, index) {
                  final row = index ~/ grid.cols;
                  final col = index % grid.cols;
                  return GestureDetector(
                    onTap: () => _handleCellTap(row, col),
                    child: Container(color: Colors.transparent),
                  );
                },
              ),
            ),
          ),
        ),
      );
    });
  }
  
  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildButton('RESET', Colors.orange, _reset),
          if (levelComplete) 
            _buildButton('NEXT', Colors.green, _nextLevel),
        ],
      ),
    );
  }
  
  Widget _buildButton(String text, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: color, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  final Grid grid;
  final double cellSize;
  
  GridPainter({required this.grid, required this.cellSize});
  
  @override
  void paint(Canvas canvas, Size size) {
    final cellPaint = Paint();
    final linePaint = Paint()
      ..color = Colors.cyan
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    
    // Draw cells
    for (int r = 0; r < grid.rows; r++) {
      for (int c = 0; c < grid.cols; c++) {
        final cell = grid.at(r, c);
        final rect = Rect.fromLTWH(c * cellSize, r * cellSize, cellSize, cellSize);
        
        if (cell.isWall) {
          cellPaint.color = const Color(0xFF1A1A1A);
          canvas.drawRect(rect.deflate(2), cellPaint);
        } else if (cell.visited) {
          cellPaint.color = Colors.cyan.withAlpha(40);
          canvas.drawRect(rect.deflate(2), cellPaint);
        }
        
        // Grid lines
        canvas.drawRect(rect, Paint()
          ..color = Colors.white12
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1);
      }
    }
    
    // Draw path
    if (grid.path.length > 1) {
      final path = Path();
      final first = grid.path.first;
      path.moveTo((first.col + 0.5) * cellSize, (first.row + 0.5) * cellSize);
      
      for (int i = 1; i < grid.path.length; i++) {
        final cell = grid.path[i];
        path.lineTo((cell.col + 0.5) * cellSize, (cell.row + 0.5) * cellSize);
      }
      
      canvas.drawPath(path, linePaint);
    }
    
    // Draw dots at path points
    for (int i = 0; i < grid.path.length; i++) {
      final cell = grid.path[i];
      final center = Offset((cell.col + 0.5) * cellSize, (cell.row + 0.5) * cellSize);
      
      // Start dot is larger and green
      if (i == 0) {
        canvas.drawCircle(center, 8, Paint()..color = Colors.green);
      } else if (i == grid.path.length - 1) {
        canvas.drawCircle(center, 8, Paint()..color = Colors.cyan);
        canvas.drawCircle(center, 12, Paint()
          ..color = Colors.cyan.withAlpha(100)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
      }
    }
  }
  
  @override
  bool shouldRepaint(covariant GridPainter old) => true;
}
