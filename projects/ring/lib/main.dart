import 'package:flutter/material.dart';
import 'dart:math';

void main() => runApp(const RingApp());

class RingApp extends StatelessWidget {
  const RingApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Ring',
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF0D1117)),
    home: const RingGame(),
  );
}

class RingGame extends StatefulWidget {
  const RingGame({super.key});
  @override
  State<RingGame> createState() => _RingGameState();
}

class _RingGameState extends State<RingGame> with SingleTickerProviderStateMixin {
  static const int ringCount = 4;
  static const int segmentsPerRing = 8;
  List<int> ringRotations = List.filled(ringCount, 0);
  List<List<int>> ringColors = [];
  int level = 1;
  bool won = false;
  int? selectedRing;
  late AnimationController _controller;

  final colors = const [Color(0xFF6366F1), Color(0xFFF472B6), Color(0xFF34D399), Color(0xFFFBBF24)];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 200));
    _initLevel();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _initLevel() {
    final rand = Random(level);
    ringColors = List.generate(ringCount, (r) => List.generate(segmentsPerRing, (s) => s % colors.length));
    ringRotations = List.generate(ringCount, (_) => rand.nextInt(segmentsPerRing));
    won = false;
    selectedRing = null;
    _checkWin();
  }

  void _rotateRing(int ring, int direction) {
    if (won) return;
    setState(() {
      ringRotations[ring] = (ringRotations[ring] + direction + segmentsPerRing) % segmentsPerRing;
      _checkWin();
    });
  }

  void _checkWin() {
    bool allAligned = true;
    for (int r = 0; r < ringCount && allAligned; r++) {
      if (ringRotations[r] != 0) {
        allAligned = false;
      }
    }
    if (allAligned) {
      won = true;
    }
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
                  const Text('Align all rings', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = constraints.maxWidth;
                      return GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapDown: (d) => _handleTap(d.localPosition, size),
                        onHorizontalDragEnd: (d) => _handleSwipe(d.velocity.pixelsPerSecond.dx),
                        child: CustomPaint(
                          size: Size(size, size),
                          painter: RingPainter(ringRotations, ringColors, colors, selectedRing, won),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (selectedRing != null) ...[
                    IconButton(
                      icon: const Icon(Icons.rotate_left, size: 32),
                      onPressed: () => _rotateRing(selectedRing!, -1),
                    ),
                    Text('Ring ${selectedRing! + 1}', style: const TextStyle(fontSize: 18)),
                    IconButton(
                      icon: const Icon(Icons.rotate_right, size: 32),
                      onPressed: () => _rotateRing(selectedRing!, 1),
                    ),
                  ] else
                    const Text('Tap a ring to select', style: TextStyle(color: Colors.grey)),
                  const SizedBox(width: 24),
                  if (won)
                    ElevatedButton(
                      onPressed: _nextLevel,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                      child: const Text('Next'),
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

  void _handleTap(Offset pos, double size) {
    final center = Offset(size / 2, size / 2);
    final dist = (pos - center).distance;
    final maxR = size / 2 * 0.9;
    final ringWidth = maxR / ringCount;
    
    for (int r = ringCount - 1; r >= 0; r--) {
      final innerR = (r + 0.2) * ringWidth;
      final outerR = (r + 1) * ringWidth;
      if (dist >= innerR && dist <= outerR) {
        setState(() => selectedRing = r);
        return;
      }
    }
  }

  void _handleSwipe(double velocity) {
    if (selectedRing != null && velocity.abs() > 100) {
      _rotateRing(selectedRing!, velocity > 0 ? 1 : -1);
    }
  }
}

class RingPainter extends CustomPainter {
  final List<int> rotations;
  final List<List<int>> ringColors;
  final List<Color> colors;
  final int? selected;
  final bool won;

  RingPainter(this.rotations, this.ringColors, this.colors, this.selected, this.won);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxR = size.width / 2 * 0.9;
    final ringWidth = maxR / rotations.length;
    final segAngle = 2 * pi / 8;

    for (int r = 0; r < rotations.length; r++) {
      final innerR = (r + 0.2) * ringWidth;
      final outerR = (r + 1) * ringWidth;
      final rotation = rotations[r] * segAngle;

      for (int s = 0; s < 8; s++) {
        final startAngle = s * segAngle + rotation - pi / 2;
        final colorIdx = ringColors.isNotEmpty && r < ringColors.length ? ringColors[r][s] : s % colors.length;
        
        final path = Path()
          ..moveTo(center.dx + innerR * cos(startAngle), center.dy + innerR * sin(startAngle))
          ..lineTo(center.dx + outerR * cos(startAngle), center.dy + outerR * sin(startAngle))
          ..arcTo(Rect.fromCircle(center: center, radius: outerR), startAngle, segAngle, false)
          ..lineTo(center.dx + innerR * cos(startAngle + segAngle), center.dy + innerR * sin(startAngle + segAngle))
          ..arcTo(Rect.fromCircle(center: center, radius: innerR), startAngle + segAngle, -segAngle, false)
          ..close();

        canvas.drawPath(path, Paint()..color = colors[colorIdx].withAlpha(selected == r ? 255 : 180));
        canvas.drawPath(path, Paint()..color = const Color(0xFF0D1117)..style = PaintingStyle.stroke..strokeWidth = 2);
      }

      if (selected == r) {
        canvas.drawCircle(center, (innerR + outerR) / 2, Paint()..color = Colors.white.withAlpha(50)..style = PaintingStyle.stroke..strokeWidth = ringWidth * 0.8);
      }
    }

    // Draw alignment marker
    canvas.drawLine(
      Offset(center.dx, center.dy - maxR - 10),
      Offset(center.dx, center.dy - maxR * 0.15),
      Paint()..color = won ? Colors.green : Colors.white..strokeWidth = 3..strokeCap = StrokeCap.round,
    );

    if (won) {
      final textPainter = TextPainter(
        text: const TextSpan(text: '✓ ALIGNED!', style: TextStyle(fontSize: 28, color: Colors.green, fontWeight: FontWeight.bold)),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset(center.dx - textPainter.width / 2, center.dy - 20));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
