import 'package:flutter/material.dart';

void main() => runApp(const ShatterApp());

class ShatterApp extends StatelessWidget {
  const ShatterApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Shatter',
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF1A1A2E)),
    home: const ShatterGame(),
  );
}

class ShatterGame extends StatefulWidget {
  const ShatterGame({super.key});
  @override
  State<ShatterGame> createState() => _ShatterGameState();
}

class _ShatterGameState extends State<ShatterGame> {
  List<List<Offset>> pieces = [];
  List<Offset> currentCut = [];
  int targetPieces = 3;
  int level = 1;
  int cuts = 0;
  int maxCuts = 2;
  bool won = false;

  @override
  void initState() {
    super.initState();
    _initLevel();
  }

  void _initLevel() {
    pieces = [_generateShape()];
    targetPieces = level + 2;
    maxCuts = level + 1;
    cuts = 0;
    won = false;
    currentCut = [];
  }

  List<Offset> _generateShape() {
    final shapes = [
      [Offset(0.2, 0.3), Offset(0.8, 0.3), Offset(0.8, 0.7), Offset(0.2, 0.7)],
      [Offset(0.5, 0.2), Offset(0.8, 0.5), Offset(0.5, 0.8), Offset(0.2, 0.5)],
      [Offset(0.3, 0.25), Offset(0.7, 0.25), Offset(0.85, 0.5), Offset(0.7, 0.75), Offset(0.3, 0.75), Offset(0.15, 0.5)],
    ];
    return shapes[level % shapes.length];
  }

  void _onPanStart(DragStartDetails d, Size size) {
    if (won || cuts >= maxCuts) return;
    currentCut = [_normalize(d.localPosition, size)];
  }

  void _onPanUpdate(DragUpdateDetails d, Size size) {
    if (won || cuts >= maxCuts || currentCut.isEmpty) return;
    setState(() => currentCut.add(_normalize(d.localPosition, size)));
  }

  void _onPanEnd(DragEndDetails d, Size size) {
    if (currentCut.length < 2 || won) return;
    setState(() {
      _applyCut();
      cuts++;
      currentCut = [];
      if (pieces.length >= targetPieces) won = true;
    });
  }

  Offset _normalize(Offset p, Size s) => Offset(p.dx / s.width, p.dy / s.height);

  void _applyCut() {
    if (currentCut.length < 2) return;
    final cutStart = currentCut.first;
    final cutEnd = currentCut.last;
    List<List<Offset>> newPieces = [];
    
    for (var piece in pieces) {
      var splits = _splitPolygon(piece, cutStart, cutEnd);
      newPieces.addAll(splits);
    }
    pieces = newPieces;
  }

  List<List<Offset>> _splitPolygon(List<Offset> poly, Offset a, Offset b) {
    List<Offset> intersections = [];
    List<int> indices = [];
    
    for (int i = 0; i < poly.length; i++) {
      final p1 = poly[i];
      final p2 = poly[(i + 1) % poly.length];
      final inter = _lineIntersection(a, b, p1, p2);
      if (inter != null) {
        intersections.add(inter);
        indices.add(i);
      }
    }
    
    if (intersections.length < 2) return [poly];
    
    List<Offset> piece1 = [];
    List<Offset> piece2 = [];
    bool side = true;
    
    for (int i = 0; i < poly.length; i++) {
      if (side) {
        piece1.add(poly[i]);
      } else {
        piece2.add(poly[i]);
      }
      if (indices.contains(i)) {
        final idx = indices.indexOf(i);
        if (idx < intersections.length) {
          piece1.add(intersections[idx]);
          piece2.add(intersections[idx]);
          side = !side;
        }
      }
    }
    
    if (piece1.length >= 3 && piece2.length >= 3) {
      return [piece1, piece2];
    }
    return [poly];
  }

  Offset? _lineIntersection(Offset a1, Offset a2, Offset b1, Offset b2) {
    final d1 = a2 - a1;
    final d2 = b2 - b1;
    final cross = d1.dx * d2.dy - d1.dy * d2.dx;
    if (cross.abs() < 0.0001) return null;
    
    final d = b1 - a1;
    final t = (d.dx * d2.dy - d.dy * d2.dx) / cross;
    final u = (d.dx * d1.dy - d.dy * d1.dx) / cross;
    
    if (u >= 0 && u <= 1) {
      return Offset(a1.dx + t * d1.dx, a1.dy + t * d1.dy);
    }
    return null;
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
                  Text('Level $level', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Target: $targetPieces pieces', style: const TextStyle(color: Colors.cyan)),
                      Text('Cuts: $cuts/$maxCuts', style: TextStyle(color: cuts >= maxCuts ? Colors.red : Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(constraints.maxWidth, constraints.maxHeight);
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onPanStart: (d) => _onPanStart(d, size),
                    onPanUpdate: (d) => _onPanUpdate(d, size),
                    onPanEnd: (d) => _onPanEnd(d, size),
                    child: CustomPaint(
                      size: size,
                      painter: ShatterPainter(pieces, currentCut, won),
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
                  Text('Pieces: ${pieces.length}', style: TextStyle(fontSize: 20, color: pieces.length >= targetPieces ? Colors.green : Colors.white)),
                  const SizedBox(width: 24),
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

class ShatterPainter extends CustomPainter {
  final List<List<Offset>> pieces;
  final List<Offset> currentCut;
  final bool won;
  
  ShatterPainter(this.pieces, this.currentCut, this.won);
  
  final colors = const [Color(0xFF6C63FF), Color(0xFFFF6B6B), Color(0xFF4ECDC4), Color(0xFFFFE66D), Color(0xFF95E1D3), Color(0xFFF38181)];
  
  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < pieces.length; i++) {
      final path = Path();
      final piece = pieces[i];
      if (piece.isEmpty) continue;
      
      path.moveTo(piece[0].dx * size.width, piece[0].dy * size.height);
      for (var p in piece.skip(1)) {
        path.lineTo(p.dx * size.width, p.dy * size.height);
      }
      path.close();
      
      canvas.drawPath(path, Paint()..color = colors[i % colors.length].withAlpha(180)..style = PaintingStyle.fill);
      canvas.drawPath(path, Paint()..color = Colors.white..style = PaintingStyle.stroke..strokeWidth = 2);
    }
    
    if (currentCut.length > 1) {
      final cutPath = Path();
      cutPath.moveTo(currentCut[0].dx * size.width, currentCut[0].dy * size.height);
      for (var p in currentCut.skip(1)) {
        cutPath.lineTo(p.dx * size.width, p.dy * size.height);
      }
      canvas.drawPath(cutPath, Paint()..color = Colors.red..style = PaintingStyle.stroke..strokeWidth = 3..strokeCap = StrokeCap.round);
    }
    
    if (won) {
      final textPainter = TextPainter(
        text: const TextSpan(text: '✓ SHATTERED!', style: TextStyle(fontSize: 32, color: Colors.green, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset((size.width - textPainter.width) / 2, size.height * 0.1));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
