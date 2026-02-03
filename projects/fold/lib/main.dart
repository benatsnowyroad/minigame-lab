import 'package:flutter/material.dart';

void main() => runApp(const FoldApp());

class FoldApp extends StatelessWidget {
  const FoldApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Fold',
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF16213E)),
    home: const FoldGame(),
  );
}

class FoldGame extends StatefulWidget {
  const FoldGame({super.key});
  @override
  State<FoldGame> createState() => _FoldGameState();
}

class _FoldGameState extends State<FoldGame> {
  static const int gridSize = 4;
  List<List<int>> grid = [];
  List<List<int>> target = [];
  int level = 1;
  int folds = 0;
  int maxFolds = 3;
  bool won = false;
  int? foldAxis;
  int? foldLine;

  final colors = const [
    Colors.transparent,
    Color(0xFF6C63FF),
    Color(0xFFFF6B6B),
    Color(0xFF4ECDC4),
    Color(0xFFFFE66D)
  ];

  @override
  void initState() {
    super.initState();
    _initLevel();
  }

  void _initLevel() {
    folds = 0;
    won = false;
    foldAxis = null;
    foldLine = null;
    maxFolds = 2 + (level ~/ 2);

    switch (level % 4) {
      case 1:
        grid = [[1, 0, 0, 1], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]];
        target = [[0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [1, 0, 0, 1]];
      case 2:
        grid = [[1, 2, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]];
        target = [[0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 2, 1], [0, 0, 0, 0]];
      case 3:
        grid = [[1, 0, 0, 2], [0, 0, 0, 0], [0, 0, 0, 0], [3, 0, 0, 4]];
        target = [[0, 0, 0, 0], [0, 4, 3, 0], [0, 2, 1, 0], [0, 0, 0, 0]];
      default:
        grid = [[1, 1, 0, 0], [1, 1, 0, 0], [0, 0, 0, 0], [0, 0, 0, 0]];
        target = [[0, 0, 0, 0], [0, 0, 0, 0], [0, 0, 1, 1], [0, 0, 1, 1]];
    }
  }

  void _selectFoldLine(int axis, int line) {
    if (won || folds >= maxFolds) return;
    setState(() {
      foldAxis = axis;
      foldLine = line;
    });
  }

  void _executeFold() {
    if (foldAxis == null || foldLine == null || won) return;
    
    List<List<int>> newGrid = List.generate(
      gridSize, 
      (r) => List.generate(gridSize, (c) => 0)
    );
    
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (grid[r][c] != 0) {
          int newR = r;
          int newC = c;
          
          if (foldAxis == 0) {
            if (r < foldLine!) {
              newR = foldLine! + (foldLine! - r);
            } else if (r > foldLine!) {
              newR = foldLine! - (r - foldLine!);
            }
          } else {
            if (c < foldLine!) {
              newC = foldLine! + (foldLine! - c);
            } else if (c > foldLine!) {
              newC = foldLine! - (c - foldLine!);
            }
          }
          
          if (newR >= 0 && newR < gridSize && newC >= 0 && newC < gridSize) {
            if (newGrid[newR][newC] == 0) {
              newGrid[newR][newC] = grid[r][c];
            }
          }
        }
      }
    }

    setState(() {
      grid = newGrid;
      folds++;
      foldAxis = null;
      foldLine = null;
      _checkWin();
    });
  }

  void _checkWin() {
    for (int r = 0; r < gridSize; r++) {
      for (int c = 0; c < gridSize; c++) {
        if (grid[r][c] != target[r][c]) return;
      }
    }
    won = true;
  }

  void _nextLevel() => setState(() { level++; _initLevel(); });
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
                  Text('Folds: $folds/$maxFolds', style: TextStyle(
                    color: folds >= maxFolds ? Colors.red : Colors.grey, 
                    fontSize: 18
                  )),
                ],
              ),
            ),
            const Text('Tap fold lines, then FOLD to match target', 
              style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 8),
            const Text('TARGET:', style: TextStyle(color: Colors.cyan, fontSize: 12)),
            _buildGrid(target, small: true),
            const SizedBox(height: 16),
            const Text('YOUR PAPER:', style: TextStyle(color: Colors.white, fontSize: 12)),
            Expanded(child: _buildInteractiveGrid()),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (foldAxis != null)
                    ElevatedButton(
                      onPressed: _executeFold,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                      child: const Text('FOLD'),
                    ),
                  const SizedBox(width: 16),
                  if (won)
                    ElevatedButton(
                      onPressed: _nextLevel, 
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green), 
                      child: const Text('Next')
                    )
                  else
                    ElevatedButton(
                      onPressed: _reset, 
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[800]), 
                      child: const Text('Reset')
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrid(List<List<int>> g, {bool small = false}) {
    final cellSize = small ? 30.0 : 50.0;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(gridSize, (r) => Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(gridSize, (c) => Container(
            width: cellSize, 
            height: cellSize,
            margin: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              color: g[r][c] == 0 ? Colors.grey[900] : colors[g[r][c]],
              borderRadius: BorderRadius.circular(4),
            ),
          )),
        )),
      ),
    );
  }

  Widget _buildInteractiveGrid() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(gridSize - 1, (i) => GestureDetector(
              onTap: () => _selectFoldLine(1, i + 1),
              child: Container(
                width: 50, 
                height: 20,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                color: (foldAxis == 1 && foldLine == i + 1) 
                  ? Colors.orange 
                  : Colors.transparent,
                child: Center(
                  child: Text('|', style: TextStyle(
                    color: (foldAxis == 1 && foldLine == i + 1) 
                      ? Colors.white 
                      : Colors.grey[600]
                  ))
                ),
              ),
            )),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(gridSize - 1, (i) => GestureDetector(
                  onTap: () => _selectFoldLine(0, i + 1),
                  child: Container(
                    width: 20, 
                    height: 50,
                    margin: const EdgeInsets.symmetric(vertical: 1),
                    color: (foldAxis == 0 && foldLine == i + 1) 
                      ? Colors.orange 
                      : Colors.transparent,
                    child: Center(
                      child: Text('—', style: TextStyle(
                        color: (foldAxis == 0 && foldLine == i + 1) 
                          ? Colors.white 
                          : Colors.grey[600]
                      ))
                    ),
                  ),
                )),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(gridSize, (r) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: List.generate(gridSize, (c) => Container(
                    width: 50, 
                    height: 50,
                    margin: const EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      color: grid[r][c] == 0 ? Colors.grey[850] : colors[grid[r][c]],
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.grey[700]!, width: 1),
                    ),
                  )),
                )),
              ),
            ],
          ),
          if (won)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: Text('✓ MATCHED!', 
                style: TextStyle(fontSize: 24, color: Colors.green, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}
