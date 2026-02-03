import 'dart:async';
import 'package:flutter/material.dart';

const List<Color> blockColors = [
  Color(0xFFE63946), // Red
  Color(0xFF457B9D), // Blue
  Color(0xFF2A9D8F), // Green
  Color(0xFFF4A261), // Yellow
];

class CascadeGameScreen extends StatefulWidget {
  const CascadeGameScreen({super.key});

  @override
  State<CascadeGameScreen> createState() => _CascadeGameScreenState();
}

class _CascadeGameScreenState extends State<CascadeGameScreen> {
  static const int cols = 6;
  static const int rows = 8;
  
  late List<List<int?>> grid; // null = empty, 0-3 = color index
  int currentLevel = 0;
  int nextBlockColor = 0;
  bool isAnimating = false;
  bool levelComplete = false;

  // Levels: -1 = empty, 0-3 = colors
  final List<List<List<int>>> levels = [
    // Level 1: Simple - just need to match 3
    [
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1,  0,  0, -1, -1],
      [-1, -1, -1, -1, -1, -1],
    ],
    // Level 2: Chain reaction
    [
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1,  1, -1, -1, -1],
      [-1, -1,  0,  1, -1, -1],
      [-1,  0,  0,  1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
    ],
    // Level 3: Two groups
    [
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1,  2,  2, -1, -1, -1],
      [-1,  0,  0,  3,  3, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
    ],
    // Level 4: Stacked
    [
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1,  1, -1, -1, -1],
      [-1, -1,  0,  1, -1, -1],
      [-1,  0,  0,  2,  1, -1],
      [-1, -1,  2,  2, -1, -1],
      [-1, -1, -1, -1, -1, -1],
    ],
    // Level 5: Complex cascade
    [
      [-1, -1, -1, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
      [-1, -1,  3, -1, -1, -1],
      [-1, -1,  2,  3, -1, -1],
      [-1,  1,  1,  2,  3, -1],
      [-1,  0,  0,  2, -1, -1],
      [-1,  1,  0, -1, -1, -1],
      [-1, -1, -1, -1, -1, -1],
    ],
  ];

  @override
  void initState() {
    super.initState();
    _loadLevel(0);
  }

  void _loadLevel(int level) {
    setState(() {
      currentLevel = level;
      levelComplete = false;
      isAnimating = false;
      nextBlockColor = 0;
      grid = List.generate(rows, (r) => 
        List.generate(cols, (c) {
          final v = levels[level][r][c];
          return v == -1 ? null : v;
        })
      );
    });
  }

  void _placeBlock(int col) async {
    if (isAnimating || levelComplete) return;
    
    // Find lowest empty row in this column
    int targetRow = -1;
    for (int r = rows - 1; r >= 0; r--) {
      if (grid[r][col] == null) {
        targetRow = r;
        break;
      }
    }
    if (targetRow == -1) return; // Column full
    
    setState(() {
      grid[targetRow][col] = nextBlockColor;
      nextBlockColor = (nextBlockColor + 1) % 4;
      isAnimating = true;
    });
    
    await _processCascade();
    
    setState(() {
      isAnimating = false;
      levelComplete = _checkWin();
    });
  }

  Future<void> _processCascade() async {
    bool changed = true;
    while (changed) {
      changed = false;
      
      // Apply gravity
      if (await _applyGravity()) {
        changed = true;
        await Future.delayed(const Duration(milliseconds: 150));
      }
      
      // Find and remove matches
      if (_findAndRemoveMatches()) {
        changed = true;
        await Future.delayed(const Duration(milliseconds: 200));
      }
    }
  }

  Future<bool> _applyGravity() async {
    bool moved = false;
    for (int c = 0; c < cols; c++) {
      for (int r = rows - 2; r >= 0; r--) {
        if (grid[r][c] != null && grid[r + 1][c] == null) {
          // Find how far to fall
          int targetRow = r + 1;
          while (targetRow < rows - 1 && grid[targetRow + 1][c] == null) {
            targetRow++;
          }
          setState(() {
            grid[targetRow][c] = grid[r][c];
            grid[r][c] = null;
          });
          moved = true;
        }
      }
    }
    return moved;
  }

  bool _findAndRemoveMatches() {
    Set<String> toRemove = {};
    
    // Check horizontal matches
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols - 2; c++) {
        if (grid[r][c] != null) {
          int color = grid[r][c]!;
          int count = 1;
          while (c + count < cols && grid[r][c + count] == color) {
            count++;
          }
          if (count >= 3) {
            for (int i = 0; i < count; i++) {
              toRemove.add('$r,${c + i}');
            }
          }
        }
      }
    }
    
    // Check vertical matches
    for (int c = 0; c < cols; c++) {
      for (int r = 0; r < rows - 2; r++) {
        if (grid[r][c] != null) {
          int color = grid[r][c]!;
          int count = 1;
          while (r + count < rows && grid[r + count][c] == color) {
            count++;
          }
          if (count >= 3) {
            for (int i = 0; i < count; i++) {
              toRemove.add('${r + i},$c');
            }
          }
        }
      }
    }
    
    if (toRemove.isEmpty) return false;
    
    setState(() {
      for (String pos in toRemove) {
        final parts = pos.split(',');
        grid[int.parse(parts[0])][int.parse(parts[1])] = null;
      }
    });
    return true;
  }

  bool _checkWin() {
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        if (grid[r][c] != null) return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'LEVEL ${currentLevel + 1}/${levels.length}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  Row(
                    children: [
                      const Text('Next: ', style: TextStyle(color: Colors.white70)),
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: blockColors[nextBlockColor],
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: () => _loadLevel(currentLevel),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Game grid
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: cols / rows,
                  child: Container(
                    margin: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16213E),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Column(
                      children: List.generate(rows, (r) => Expanded(
                        child: Row(
                          children: List.generate(cols, (c) => Expanded(
                            child: GestureDetector(
                              onTap: () => _placeBlock(c),
                              child: Container(
                                margin: const EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: grid[r][c] != null 
                                    ? blockColors[grid[r][c]!]
                                    : Colors.white.withAlpha(10),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          )),
                        ),
                      )),
                    ),
                  ),
                ),
              ),
            ),
            
            // Win message or instructions
            Padding(
              padding: const EdgeInsets.all(24),
              child: levelComplete
                ? Column(
                    children: [
                      const Text(
                        '🎉 Clear!',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      if (currentLevel < levels.length - 1)
                        ElevatedButton(
                          onPressed: () => _loadLevel(currentLevel + 1),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 16
                            ),
                          ),
                          child: const Text('Next Level'),
                        )
                      else
                        const Text(
                          'All levels complete! 🏆',
                          style: TextStyle(color: Colors.white70),
                        ),
                    ],
                  )
                : Text(
                    'Tap a column to drop the next block',
                    style: TextStyle(color: Colors.white.withAlpha(150)),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
