import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const OrbitApp());

class OrbitApp extends StatelessWidget {
  const OrbitApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Orbit', debugShowCheckedModeBanner: false,
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF0D0D0D)),
    home: const GameScreen(),
  );
}

class Planet {
  Offset pos;
  double radius;
  Color color;
  bool isTarget;
  Planet(this.pos, this.radius, this.color, {this.isTarget = false});
}

class Satellite {
  Offset pos;
  Offset velocity;
  Planet? orbiting;
  Planet? justReleased; // immunity from immediate recapture
  double orbitAngle = 0;
  double orbitSpeed = 1.5; // Slower orbit for easier timing
  List<Offset> trail = [];
  bool captured = false;
  double releaseCooldown = 0;
  
  Satellite(this.pos, this.velocity);
  
  void updateOrbit(double dt) {
    if (orbiting != null) {
      orbitAngle += orbitSpeed * dt;
      final dist = (orbiting!.radius + 15);
      pos = orbiting!.pos + Offset(cos(orbitAngle), sin(orbitAngle)) * dist;
      velocity = Offset(-sin(orbitAngle), cos(orbitAngle)) * orbitSpeed * dist;
    }
  }
  
  void release() {
    justReleased = orbiting;
    releaseCooldown = 0.5; // immunity period
    // Strong boost to actually escape the gravity well
    velocity = velocity * 4.0;
    orbiting = null;
  }
  
  void updatePhysics(List<Planet> planets, double dt) {
    if (orbiting != null) return;
    
    // Decrease release cooldown
    if (releaseCooldown > 0) {
      releaseCooldown -= dt;
      if (releaseCooldown <= 0) {
        justReleased = null;
      }
    }
    
    const g = 8000.0;
    Offset accel = Offset.zero;
    
    for (final p in planets) {
      // Skip gravity from planet we just released (makes escape easier)
      if (p == justReleased) continue;
      
      final dir = p.pos - pos;
      final dist = dir.distance.clamp(40.0, 1000.0);
      accel += dir / dist * (g * p.radius / (dist * dist));
      
      // Check capture (skip if we just released from this planet)
      // Larger capture zone and higher velocity threshold = easier to catch
      if (dist < p.radius + 50 && velocity.distance < 500 && p != justReleased) {
        orbiting = p;
        orbitAngle = atan2(pos.dy - p.pos.dy, pos.dx - p.pos.dx);
        captured = true;
        return;
      }
    }
    
    velocity += accel * dt;
    pos += velocity * dt;
    
    trail.add(pos);
    if (trail.length > 50) trail.removeAt(0);
  }
}

class Level {
  final List<Planet> planets;
  final int startPlanetIdx;
  final int targetPlanetIdx;
  final int par;
  
  Level(this.planets, this.startPlanetIdx, this.targetPlanetIdx, this.par);
  
  static Level generate(int levelNum, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    
    // Level 1: Tutorial - HUGE target, can't miss
    if (levelNum == 1) {
      return Level([
        Planet(Offset(cx, cy + 60), 25, Colors.blue),
        Planet(Offset(cx, cy - 80), 60, Colors.purple, isTarget: true), // BIG target!
      ], 0, 1, 3);
    }
    
    // Level 2: Slight offset - need to aim
    if (levelNum == 2) {
      return Level([
        Planet(Offset(cx - 50, cy + 100), 28, Colors.blue),
        Planet(Offset(cx + 80, cy - 120), 32, Colors.orange, isTarget: true),
      ], 0, 1, 2);
    }
    
    // Level 3+: Random generation
    final rng = Random(levelNum * 42);
    final numPlanets = 2 + ((levelNum - 2) ~/ 2).clamp(0, 3);
    final planets = <Planet>[];
    final colors = [Colors.blue, Colors.purple, Colors.orange, Colors.cyan, Colors.pink];
    
    for (int i = 0; i < numPlanets; i++) {
      Offset pos;
      int attempts = 0;
      do {
        pos = Offset(
          80 + rng.nextDouble() * (size.width - 160),
          120 + rng.nextDouble() * (size.height - 240),
        );
        attempts++;
      } while (attempts < 20 && planets.any((p) => (p.pos - pos).distance < 150));
      
      planets.add(Planet(pos, 25 + rng.nextDouble() * 15, colors[i % colors.length]));
    }
    
    final targetIdx = numPlanets - 1;
    planets[targetIdx].isTarget = true;
    
    return Level(planets, 0, targetIdx, numPlanets + 1);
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
  int moves = 0;
  late Level level;
  late Satellite satellite;
  bool gameOver = false;
  bool levelComplete = false;
  Size? screenSize;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(days: 1))
      ..addListener(_update)
      ..repeat();
  }
  
  void _initLevel() {
    if (screenSize == null) return;
    level = Level.generate(levelNum, screenSize!);
    final startPlanet = level.planets[level.startPlanetIdx];
    satellite = Satellite(startPlanet.pos + const Offset(40, 0), Offset.zero);
    satellite.orbiting = startPlanet;
    moves = 0;
    gameOver = false;
    levelComplete = false;
  }
  
  double lastTime = 0;
  void _update() {
    if (screenSize == null || levelComplete || gameOver) return;
    
    final now = DateTime.now().millisecondsSinceEpoch / 1000.0;
    final dt = lastTime == 0 ? 0.016 : (now - lastTime).clamp(0.001, 0.05);
    lastTime = now;
    
    if (satellite.orbiting != null) {
      satellite.updateOrbit(dt);
    } else {
      satellite.updatePhysics(level.planets, dt);
      
      // Check bounds
      if (satellite.pos.dx < -50 || satellite.pos.dx > screenSize!.width + 50 ||
          satellite.pos.dy < -50 || satellite.pos.dy > screenSize!.height + 50) {
        setState(() => gameOver = true);
      }
      
      // Check win
      if (satellite.captured && satellite.orbiting == level.planets[level.targetPlanetIdx]) {
        setState(() => levelComplete = true);
      }
    }
    
    setState(() {});
  }
  
  void _onTap() {
    if (levelComplete) {
      levelNum++;
      _initLevel();
      return;
    }
    if (gameOver) {
      _initLevel();
      return;
    }
    if (satellite.orbiting != null) {
      satellite.release();
      moves++;
    }
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final size = Size(constraints.maxWidth, constraints.maxHeight);
      if (screenSize != size) {
        screenSize = size;
        WidgetsBinding.instance.addPostFrameCallback((_) => _initLevel());
      }
      
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _onTap(),
        child: CustomPaint(
          painter: GamePainter(
            level: screenSize != null ? level : null,
            satellite: screenSize != null ? satellite : null,
            moves: moves,
            levelNum: levelNum,
            gameOver: gameOver,
            levelComplete: levelComplete,
          ),
          size: size,
        ),
      );
    });
  }
}

class GamePainter extends CustomPainter {
  final Level? level;
  final Satellite? satellite;
  final int moves;
  final int levelNum;
  final bool gameOver;
  final bool levelComplete;
  
  GamePainter({this.level, this.satellite, this.moves = 0, this.levelNum = 1, 
               this.gameOver = false, this.levelComplete = false});
  
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF0D0D0D));
    
    if (level == null || satellite == null) return;
    
    // Draw orbit paths
    for (final p in level!.planets) {
      canvas.drawCircle(p.pos, p.radius + 15, Paint()
        ..color = Colors.white.withAlpha(30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1);
    }
    
    // Draw planets
    for (final p in level!.planets) {
      // Glow
      final glowColor = p.isTarget ? Colors.green : p.color;
      for (int i = 3; i > 0; i--) {
        canvas.drawCircle(p.pos, p.radius + i * 4, Paint()
          ..color = glowColor.withAlpha(20 * i)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
      }
      canvas.drawCircle(p.pos, p.radius, Paint()..color = p.color);
      
      if (p.isTarget) {
        canvas.drawCircle(p.pos, p.radius + 8, Paint()
          ..color = Colors.green.withAlpha(150)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2);
      }
    }
    
    // Draw trail
    if (satellite!.trail.length > 1) {
      final path = Path()..moveTo(satellite!.trail.first.dx, satellite!.trail.first.dy);
      for (final pt in satellite!.trail.skip(1)) {
        path.lineTo(pt.dx, pt.dy);
      }
      canvas.drawPath(path, Paint()
        ..color = Colors.white.withAlpha(80)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2);
    }
    
    // Draw satellite
    canvas.drawCircle(satellite!.pos, 8, Paint()..color = Colors.white);
    canvas.drawCircle(satellite!.pos, 12, Paint()
      ..color = Colors.white.withAlpha(60)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    
    // Draw trajectory preview arrow when orbiting
    if (satellite!.orbiting != null && satellite!.velocity.distance > 0) {
      final velLen = satellite!.velocity.distance;
      final velNorm = satellite!.velocity / velLen;
      final arrowEnd = satellite!.pos + velNorm * 80; // Arrow length
      
      // Arrow line
      canvas.drawLine(satellite!.pos, arrowEnd, Paint()
        ..color = Colors.yellow.withAlpha(150)
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round);
      
      // Arrow head
      final perpDir = Offset(-velNorm.dy, velNorm.dx);
      final arrowSize = 12.0;
      final headBase = arrowEnd - velNorm * arrowSize;
      final headPath = Path()
        ..moveTo(arrowEnd.dx, arrowEnd.dy)
        ..lineTo((headBase + perpDir * arrowSize / 2).dx, (headBase + perpDir * arrowSize / 2).dy)
        ..lineTo((headBase - perpDir * arrowSize / 2).dx, (headBase - perpDir * arrowSize / 2).dy)
        ..close();
      canvas.drawPath(headPath, Paint()..color = Colors.yellow.withAlpha(150));
    }
    
    // UI
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    
    textPainter.text = TextSpan(text: 'LEVEL $levelNum', 
      style: const TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.bold));
    textPainter.layout();
    textPainter.paint(canvas, const Offset(20, 20));
    
    textPainter.text = TextSpan(text: 'MOVES: $moves / ${level!.par}',
      style: TextStyle(color: moves <= level!.par ? Colors.green : Colors.orange, fontSize: 16));
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.width - textPainter.width - 20, 20));
    
    if (levelComplete) {
      _drawCenterText(canvas, size, 'LEVEL COMPLETE!', 'Tap to continue', Colors.green);
    } else if (gameOver) {
      _drawCenterText(canvas, size, 'LOST IN SPACE', 'Tap to retry', Colors.red);
    } else if (satellite!.orbiting != null) {
      textPainter.text = const TextSpan(text: 'TAP TO LAUNCH',
        style: TextStyle(color: Colors.white38, fontSize: 14));
      textPainter.layout();
      textPainter.paint(canvas, Offset((size.width - textPainter.width) / 2, size.height - 60));
    }
  }
  
  void _drawCenterText(Canvas canvas, Size size, String title, String subtitle, Color color) {
    final tp = TextPainter(textDirection: TextDirection.ltr);
    tp.text = TextSpan(text: title, style: TextStyle(color: color, fontSize: 32, fontWeight: FontWeight.bold));
    tp.layout();
    tp.paint(canvas, Offset((size.width - tp.width) / 2, size.height / 2 - 30));
    
    tp.text = TextSpan(text: subtitle, style: const TextStyle(color: Colors.white54, fontSize: 18));
    tp.layout();
    tp.paint(canvas, Offset((size.width - tp.width) / 2, size.height / 2 + 20));
  }
  
  @override
  bool shouldRepaint(covariant GamePainter old) => true;
}
