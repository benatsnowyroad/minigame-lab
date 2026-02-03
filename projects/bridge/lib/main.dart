import 'package:flutter/material.dart';

void main() => runApp(const BridgeApp());

class BridgeApp extends StatelessWidget {
  const BridgeApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Bridge',
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF0F0E17)),
    home: const BridgeGame(),
  );
}

class BridgeGame extends StatefulWidget {
  const BridgeGame({super.key});
  @override
  State<BridgeGame> createState() => _BridgeGameState();
}

class _BridgeGameState extends State<BridgeGame> {
  List<Island> islands = [];
  List<Bridge> bridges = [];
  Island? selectedIsland;
  int level = 1;
  bool won = false;

  @override
  void initState() {
    super.initState();
    _initLevel();
  }

  void _initLevel() {
    bridges = [];
    selectedIsland = null;
    won = false;

    switch (level % 4) {
      case 1: // Simple 3 islands
        islands = [
          Island(0, 0.3, 0.3, 2),
          Island(1, 0.7, 0.3, 2),
          Island(2, 0.5, 0.7, 2),
        ];
        break;
      case 2: // 4 islands square
        islands = [
          Island(0, 0.25, 0.25, 2),
          Island(1, 0.75, 0.25, 2),
          Island(2, 0.25, 0.75, 2),
          Island(3, 0.75, 0.75, 2),
        ];
        break;
      case 3: // 5 islands cross
        islands = [
          Island(0, 0.5, 0.2, 2),
          Island(1, 0.2, 0.5, 3),
          Island(2, 0.5, 0.5, 4),
          Island(3, 0.8, 0.5, 3),
          Island(4, 0.5, 0.8, 2),
        ];
        break;
      default: // 6 islands
        islands = [
          Island(0, 0.2, 0.25, 2),
          Island(1, 0.5, 0.2, 3),
          Island(2, 0.8, 0.25, 2),
          Island(3, 0.2, 0.7, 2),
          Island(4, 0.5, 0.75, 3),
          Island(5, 0.8, 0.7, 2),
        ];
    }
  }

  void _onTapIsland(Island island) {
    if (won) return;
    
    setState(() {
      if (selectedIsland == null) {
        selectedIsland = island;
      } else if (selectedIsland!.id == island.id) {
        selectedIsland = null;
      } else {
        _toggleBridge(selectedIsland!, island);
        selectedIsland = null;
      }
    });
  }

  void _toggleBridge(Island a, Island b) {
    // Check if bridge already exists
    int existingIdx = bridges.indexWhere((br) => 
      (br.from == a.id && br.to == b.id) || (br.from == b.id && br.to == a.id));
    
    if (existingIdx >= 0) {
      var existing = bridges[existingIdx];
      if (existing.count < 2) {
        bridges[existingIdx] = Bridge(existing.from, existing.to, existing.count + 1);
      } else {
        bridges.removeAt(existingIdx);
      }
    } else {
      // Check if both islands can accept more bridges
      int aCount = _bridgeCount(a.id);
      int bCount = _bridgeCount(b.id);
      if (aCount < a.required && bCount < b.required) {
        // Check for crossing bridges
        if (!_wouldCross(a, b)) {
          bridges.add(Bridge(a.id, b.id, 1));
        }
      }
    }
    _checkWin();
  }

  int _bridgeCount(int islandId) {
    int count = 0;
    for (var br in bridges) {
      if (br.from == islandId || br.to == islandId) {
        count += br.count;
      }
    }
    return count;
  }

  bool _wouldCross(Island a, Island b) {
    for (var br in bridges) {
      Island fromI = islands.firstWhere((i) => i.id == br.from);
      Island toI = islands.firstWhere((i) => i.id == br.to);
      if (_linesIntersect(a.x, a.y, b.x, b.y, fromI.x, fromI.y, toI.x, toI.y)) {
        return true;
      }
    }
    return false;
  }

  bool _linesIntersect(double x1, double y1, double x2, double y2, double x3, double y3, double x4, double y4) {
    // Skip if they share an endpoint
    if ((x1 == x3 && y1 == y3) || (x1 == x4 && y1 == y4) || (x2 == x3 && y2 == y3) || (x2 == x4 && y2 == y4)) {
      return false;
    }
    
    double d = (x1 - x2) * (y3 - y4) - (y1 - y2) * (x3 - x4);
    if (d.abs() < 0.0001) return false;
    
    double t = ((x1 - x3) * (y3 - y4) - (y1 - y3) * (x3 - x4)) / d;
    double u = -((x1 - x2) * (y1 - y3) - (y1 - y2) * (x1 - x3)) / d;
    
    return t > 0.1 && t < 0.9 && u > 0.1 && u < 0.9;
  }

  void _checkWin() {
    for (var island in islands) {
      if (_bridgeCount(island.id) != island.required) {
        return;
      }
    }
    // Check connectivity
    if (_allConnected()) {
      won = true;
    }
  }

  bool _allConnected() {
    if (islands.isEmpty) return true;
    Set<int> visited = {islands.first.id};
    List<int> queue = [islands.first.id];
    
    while (queue.isNotEmpty) {
      int current = queue.removeAt(0);
      for (var br in bridges) {
        int? neighbor;
        if (br.from == current) {
          neighbor = br.to;
        } else if (br.to == current) {
          neighbor = br.from;
        }
        if (neighbor != null && !visited.contains(neighbor)) {
          visited.add(neighbor);
          queue.add(neighbor);
        }
      }
    }
    return visited.length == islands.length;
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
                  Text('Bridges: ${bridges.fold<int>(0, (sum, b) => sum + b.count)}', style: const TextStyle(color: Colors.grey, fontSize: 18)),
                ],
              ),
            ),
            const Text('Connect islands with the required bridges', style: TextStyle(color: Colors.grey)),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(constraints.maxWidth, constraints.maxHeight);
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (d) {
                      final pos = d.localPosition;
                      for (var island in islands) {
                        final ix = island.x * size.width;
                        final iy = island.y * size.height;
                        if ((pos.dx - ix).abs() < 40 && (pos.dy - iy).abs() < 40) {
                          _onTapIsland(island);
                          return;
                        }
                      }
                    },
                    child: CustomPaint(
                      size: size,
                      painter: BridgePainter(islands, bridges, selectedIsland, won),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (won)
                    ElevatedButton(onPressed: _nextLevel, style: ElevatedButton.styleFrom(backgroundColor: Colors.green), child: const Text('Next Level'))
                  else
                    ElevatedButton(onPressed: _reset, style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[800]), child: const Text('Reset')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Island {
  final int id;
  final double x, y;
  final int required;
  Island(this.id, this.x, this.y, this.required);
}

class Bridge {
  final int from, to, count;
  Bridge(this.from, this.to, this.count);
}

class BridgePainter extends CustomPainter {
  final List<Island> islands;
  final List<Bridge> bridges;
  final Island? selected;
  final bool won;

  BridgePainter(this.islands, this.bridges, this.selected, this.won);

  int _bridgeCount(int id) {
    int c = 0;
    for (var b in bridges) {
      if (b.from == id || b.to == id) c += b.count;
    }
    return c;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Draw bridges
    for (var br in bridges) {
      final fromI = islands.firstWhere((i) => i.id == br.from);
      final toI = islands.firstWhere((i) => i.id == br.to);
      final p1 = Offset(fromI.x * size.width, fromI.y * size.height);
      final p2 = Offset(toI.x * size.width, toI.y * size.height);
      
      final paint = Paint()..color = const Color(0xFF4ECDC4)..strokeWidth = 4..strokeCap = StrokeCap.round;
      
      if (br.count == 1) {
        canvas.drawLine(p1, p2, paint);
      } else {
        final dx = (p2.dy - p1.dy) / (p2 - p1).distance * 5;
        final dy = -(p2.dx - p1.dx) / (p2 - p1).distance * 5;
        canvas.drawLine(Offset(p1.dx + dx, p1.dy + dy), Offset(p2.dx + dx, p2.dy + dy), paint);
        canvas.drawLine(Offset(p1.dx - dx, p1.dy - dy), Offset(p2.dx - dx, p2.dy - dy), paint);
      }
    }

    // Draw islands
    for (var island in islands) {
      final center = Offset(island.x * size.width, island.y * size.height);
      final count = _bridgeCount(island.id);
      final isComplete = count == island.required;
      final isOver = count > island.required;
      
      Color circleColor = const Color(0xFF2D3748);
      if (selected?.id == island.id) {
        circleColor = const Color(0xFF6366F1);
      } else if (isComplete) {
        circleColor = const Color(0xFF10B981);
      } else if (isOver) {
        circleColor = const Color(0xFFEF4444);
      }
      
      canvas.drawCircle(center, 30, Paint()..color = circleColor);
      canvas.drawCircle(center, 30, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2);
      
      final textPainter = TextPainter(
        text: TextSpan(text: '${island.required}', style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, center - Offset(textPainter.width / 2, textPainter.height / 2));
    }

    if (won) {
      final textPainter = TextPainter(
        text: const TextSpan(text: '✓ CONNECTED!', style: TextStyle(fontSize: 32, color: Colors.green, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.drawRect(Rect.fromCenter(center: Offset(size.width / 2, size.height / 2), width: textPainter.width + 40, height: textPainter.height + 20), Paint()..color = Colors.black.withAlpha(200));
      textPainter.paint(canvas, Offset((size.width - textPainter.width) / 2, (size.height - textPainter.height) / 2));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
