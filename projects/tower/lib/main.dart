import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: TowerGame()));

enum GameState { ready, playing, gameOver }

class StackedBlock {
  final double x, width;
  final Color color;
  StackedBlock({required this.x, required this.width, required this.color});
}

class TowerGame extends StatefulWidget {
  const TowerGame({super.key});
  @override
  State<TowerGame> createState() => _TowerGameState();
}

class _TowerGameState extends State<TowerGame> with TickerProviderStateMixin {
  static const _bg = Color(0xFF1a1a2e), _blockH = 30.0, _areaW = 300.0, _initW = 100.0;
  static const _colors = [Color(0xFFe94560), Color(0xFF0f3460), Color(0xFF16213e), Color(0xFF533483), Color(0xFF4a0e4e), Color(0xFF2d4059)];

  late AnimationController _hCtrl, _dCtrl;
  late Animation<double> _dropAnim;
  GameState _state = GameState.ready;
  List<StackedBlock> _tower = [];
  double _blockX = 0, _blockW = _initW, _dropY = 0;
  bool _dropping = false, _right = true;
  int _colorIdx = 0;

  @override
  void initState() {
    super.initState();
    _hCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500))..addListener(_moveBlock);
    _dCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400))..addStatusListener((s) { if (s == AnimationStatus.completed) _land(); });
  }

  void _moveBlock() {
    if (_state != GameState.playing || _dropping) return;
    setState(() {
      _blockX += _right ? 3.0 : -3.0;
      if (_blockX + _blockW / 2 >= _areaW / 2) _right = false;
      if (_blockX - _blockW / 2 <= -_areaW / 2) _right = true;
    });
  }

  void _start() {
    setState(() { _state = GameState.playing; _tower = []; _blockW = _initW; _blockX = -_areaW / 2 + _blockW / 2; _right = true; _dropping = false; _colorIdx = 0; });
    _hCtrl.repeat();
  }

  void _drop() {
    if (_dropping) return;
    _dropping = true;
    _hCtrl.stop();
    final endY = MediaQuery.of(context).size.height - 100 - _tower.length * _blockH - _blockH;
    _dropAnim = Tween<double>(begin: 80.0, end: endY).animate(CurvedAnimation(parent: _dCtrl, curve: Curves.easeIn))..addListener(() => setState(() => _dropY = _dropAnim.value));
    _dCtrl.forward(from: 0);
  }

  void _land() {
    double newX = _blockX, newW = _blockW;
    if (_tower.isNotEmpty) {
      final top = _tower.last;
      final oL = (_blockX - _blockW / 2) < (top.x - top.width / 2) ? (top.x - top.width / 2) : (_blockX - _blockW / 2);
      final oR = (_blockX + _blockW / 2) > (top.x + top.width / 2) ? (top.x + top.width / 2) : (_blockX + _blockW / 2);
      if (oR - oL <= 0) { _end(); return; }
      newW = oR - oL; newX = oL + newW / 2;
    }
    if (newW < 10) { _end(); return; }
    setState(() {
      _tower.add(StackedBlock(x: newX, width: newW, color: _colors[_colorIdx % _colors.length]));
      _colorIdx++; _blockW = newW; _blockX = -_areaW / 2 + _blockW / 2; _right = true; _dropping = false; _dropY = 0;
    });
    _hCtrl.repeat();
  }

  void _end() { setState(() { _state = GameState.gameOver; _dropping = false; }); _hCtrl.stop(); _dCtrl.stop(); }

  void _tap() {
    if (_state == GameState.ready || _state == GameState.gameOver) _start();
    else if (_state == GameState.playing) _drop();
  }

  @override
  void dispose() { _hCtrl.dispose(); _dCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _tap(),
        child: Stack(children: [
          Positioned(top: 40, left: 0, right: 0, child: Center(child: Text('Height: ${_tower.length}', style: const TextStyle(color: Colors.white70, fontSize: 24, fontWeight: FontWeight.bold)))),
          Center(child: SizedBox(width: _areaW, child: Stack(clipBehavior: Clip.none, children: [
            Positioned(bottom: 100, left: 0, right: 0, child: Container(height: 2, color: Colors.white24)),
            ..._tower.asMap().entries.map((e) => Positioned(
              bottom: 100 + e.key * _blockH,
              left: _areaW / 2 + e.value.x - e.value.width / 2,
              child: Container(width: e.value.width, height: _blockH, decoration: BoxDecoration(color: e.value.color, border: Border.all(color: Colors.white24))),
            )),
            if (_state == GameState.playing) Positioned(
              top: _dropping ? _dropY : 80,
              left: _areaW / 2 + _blockX - _blockW / 2,
              child: Container(width: _blockW, height: _blockH, decoration: BoxDecoration(color: _colors[_colorIdx % _colors.length], border: Border.all(color: Colors.white24))),
            ),
          ]))),
          if (_state == GameState.ready) Center(child: Column(mainAxisSize: MainAxisSize.min, children: const [
            Text('TOWER', style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold, letterSpacing: 8)),
            SizedBox(height: 30),
            Text('Tap to start', style: TextStyle(color: Colors.white54, fontSize: 20)),
          ])),
          if (_state == GameState.gameOver) Center(child: Container(
            padding: const EdgeInsets.all(40),
            decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(20)),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Text('GAME OVER', style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Text('Final Height: ${_tower.length}', style: const TextStyle(color: Colors.white70, fontSize: 24)),
              const SizedBox(height: 30),
              const Text('Tap to retry', style: TextStyle(color: Colors.white54, fontSize: 18)),
            ]),
          )),
        ]),
      ),
    );
  }
}
