import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Game colors - visually distinct, colorblind-friendly choices
const List<Color> gameColors = [
  Color(0xFFE63946), // Red
  Color(0xFF457B9D), // Steel Blue  
  Color(0xFFF4A261), // Sandy Orange
  Color(0xFF2A9D8F), // Teal
  Color(0xFF9B5DE5), // Purple
  Color(0xFFF15BB5), // Pink
];

class FloodGameScreen extends StatefulWidget {
  const FloodGameScreen({super.key});

  @override
  State<FloodGameScreen> createState() => _FloodGameScreenState();
}

class _FloodGameScreenState extends State<FloodGameScreen> {
  static const int gridSize = 8;
  static const int numColors = 4;
  
  late List<List<int>> grid;
  late int moves;
  late int parMoves;
  late bool gameWon;
  final Random random = Random();

  @override
  void initState() {
    super.initState();
    _startNewGame();
  }

  void _startNewGame() {
    grid = List.generate(
      gridSize,
      (i) => List.generate(gridSize, (j) => random.nextInt(numColors)),
    );
    moves = 0;
    parMoves = _calculatePar();
    gameWon = false;
  }

  int _calculatePar() {
    // Simple heuristic: ~25 moves for 8x8 with 4 colors is reasonable
    return 25;
  }

  void _flood(int newColorIndex) {
    if (gameWon) return;

    final int oldColor = grid[0][0];
    if (oldColor == newColorIndex) return; // No change

    HapticFeedback.lightImpact();
    setState(() {
      _floodFill(0, 0, oldColor, newColorIndex);
      moves++;
      gameWon = _checkWin();
    });
  }

  void _floodFill(int x, int y, int oldColor, int newColor) {
    if (x < 0 || x >= gridSize || y < 0 || y >= gridSize) return;
    if (grid[y][x] != oldColor) return;
    
    grid[y][x] = newColor;
    _floodFill(x + 1, y, oldColor, newColor);
    _floodFill(x - 1, y, oldColor, newColor);
    _floodFill(x, y + 1, oldColor, newColor);
    _floodFill(x, y - 1, oldColor, newColor);
  }

  bool _checkWin() {
    final int targetColor = grid[0][0];
    for (var row in grid) {
      for (var cell in row) {
        if (cell != targetColor) return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'FLOOD',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 4,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Colors.white70),
                    onPressed: () => setState(() => _startNewGame()),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            // Move counter
            Text(
              'Moves: $moves / $parMoves',
              style: TextStyle(
                fontSize: 18,
                color: moves > parMoves ? Colors.redAccent : Colors.white70,
              ),
            ),
            const SizedBox(height: 20),
            // Game grid
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Container(
                    margin: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(128),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: gridSize,
                        ),
                        itemCount: gridSize * gridSize,
                        itemBuilder: (context, index) {
                          final x = index % gridSize;
                          final y = index ~/ gridSize;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              color: gameColors[grid[y][x]],
                              border: Border.all(
                                color: Colors.black.withAlpha(30),
                                width: 0.5,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // Color picker
            if (gameWon)
              _buildWinMessage()
            else
              _buildColorPicker(),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildColorPicker() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(numColors, (index) {
          final isCurrentColor = grid[0][0] == index;
          return GestureDetector(
            onTap: isCurrentColor ? null : () => _flood(index),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: isCurrentColor ? 40 : 50,
              height: isCurrentColor ? 40 : 50,
              decoration: BoxDecoration(
                color: isCurrentColor 
                    ? gameColors[index].withAlpha(100)
                    : gameColors[index],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withAlpha(isCurrentColor ? 50 : 150),
                  width: 2,
                ),
                boxShadow: isCurrentColor ? [] : [
                  BoxShadow(
                    color: gameColors[index].withAlpha(100),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildWinMessage() {
    final bool underPar = moves <= parMoves;
    return Column(
      children: [
        Text(
          underPar ? '🎉 Excellent!' : '✓ Complete!',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          underPar 
              ? 'Solved in $moves moves (par: $parMoves)'
              : 'Solved in $moves moves',
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () => setState(() => _startNewGame()),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          ),
          child: const Text('New Game', style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }
}
