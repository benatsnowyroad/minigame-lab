import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const ReflexApp());

class ReflexApp extends StatelessWidget {
  const ReflexApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    home: const ReflexGame(),
  );
}

enum GameState { intro, playing, gameOver }

class ReflexGame extends StatefulWidget {
  const ReflexGame({super.key});
  @override
  State<ReflexGame> createState() => _ReflexGameState();
}

class _ReflexGameState extends State<ReflexGame> with TickerProviderStateMixin {
  static const _bgColor = Color(0xFF1a1a2e);
  static const _ringColor = Color(0xFF16213e);
  static const _indicatorColor = Color(0xFF00d9ff);
  static const _targetColor = Color(0xFFe94560);

  late AnimationController _rotationController;
  late AnimationController _pulseController;

  GameState _state = GameState.intro;
  int _score = 0;
  int _lives = 3;
  double _speed = 1.0;
  List<double> _targets = [];
  bool _direction = true;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(vsync: this, duration: const Duration(seconds: 2))
      ..addListener(() => setState(() {}));
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _generateTargets();
  }

  void _generateTargets() {
    final rng = Random();
    _targets = List.generate(3, (_) => rng.nextDouble() * 2 * pi);
    _targets.sort();
    // Ensure minimum spacing
    for (int i = 0; i < _targets.length - 1; i++) {
      if (_targets[i + 1] - _targets[i] < 0.5) _targets[i + 1] += 0.5;
    }
  }

  void _startGame() {
    setState(() {
      _state = GameState.playing;
      _score = 0;
      _lives = 3;
      _speed = 1.0;
      _direction = true;
      _generateTargets();
    });
    _rotationController.duration = Duration(milliseconds: (2000 / _speed).round());
    _rotationController.repeat();
  }

  void _handleTap() {
    if (_state == GameState.intro) { _startGame(); return; }
    if (_state == GameState.gameOver) { _startGame(); return; }

    final angle = _direction
        ? _rotationController.value * 2 * pi
        : (1 - _rotationController.value) * 2 * pi;
    bool hit = false;

    for (final target in _targets) {
      final diff = (angle - target).abs();
      final normalizedDiff = min(diff, 2 * pi - diff);
      if (normalizedDiff < 0.3) { hit = true; break; }
    }

    setState(() {
      if (hit) {
        _score++;
        _speed += 0.05;
        _rotationController.duration = Duration(milliseconds: (2000 / _speed).round());
        _direction = Random().nextBool();
        _generateTargets();
      } else {
        _lives--;
        if (_lives <= 0) {
          _state = GameState.gameOver;
          _rotationController.stop();
        }
      }
    });
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleTap,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              Text('SCORE: $_score', style: const TextStyle(
                color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 4)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(Icons.favorite, size: 24,
                    color: i < _lives ? _targetColor : _ringColor),
                )),
              ),
              Expanded(
                child: Center(
                  child: AnimatedBuilder(
                    animation: _pulseController,
                    builder: (context, child) => CustomPaint(
                      size: const Size(300, 300),
                      painter: _RingPainter(
                        angle: _direction
                            ? _rotationController.value * 2 * pi
                            : (1 - _rotationController.value) * 2 * pi,
                        targets: _targets,
                        pulse: _pulseController.value,
                        ringColor: _ringColor,
                        indicatorColor: _indicatorColor,
                        targetColor: _targetColor,
                      ),
                    ),
                  ),
                ),
              ),
              if (_state == GameState.intro)
                const Text('TAP TO START', style: TextStyle(
                  color: Colors.white70, fontSize: 24, letterSpacing: 2)),
              if (_state == GameState.gameOver)
                Column(children: [
                  const Text('GAME OVER', style: TextStyle(
                    color: _targetColor, fontSize: 36, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Final Score: $_score', style: const TextStyle(
                    color: Colors.white70, fontSize: 20)),
                  const SizedBox(height: 8),
                  const Text('Tap to Retry', style: TextStyle(
                    color: Colors.white54, fontSize: 16)),
                ]),
              const SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double angle;
  final List<double> targets;
  final double pulse;
  final Color ringColor, indicatorColor, targetColor;

  _RingPainter({
    required this.angle, required this.targets, required this.pulse,
    required this.ringColor, required this.indicatorColor, required this.targetColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;

    // Draw ring
    canvas.drawCircle(center, radius, Paint()
      ..color = ringColor..style = PaintingStyle.stroke..strokeWidth = 20);

    // Draw targets with pulse
    for (final t in targets) {
      final arcPaint = Paint()
        ..color = targetColor.withValues(alpha: 0.4 + pulse * 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20 + pulse * 4;
      canvas.drawArc(Rect.fromCircle(center: center, radius: radius),
        t - 0.15 - pi / 2, 0.3, false, arcPaint);
    }

    // Draw indicator
    final indicatorPos = Offset(
      center.dx + radius * cos(angle - pi / 2),
      center.dy + radius * sin(angle - pi / 2),
    );
    canvas.drawCircle(indicatorPos, 16, Paint()..color = indicatorColor);
    canvas.drawCircle(indicatorPos, 12, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => true;
}
