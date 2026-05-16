import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'dart:async';
import 'dart:math' as math;

class FocusScreen extends StatefulWidget {
  const FocusScreen({super.key});

  @override
  State<FocusScreen> createState() => _FocusScreenState();
}

class _FocusScreenState extends State<FocusScreen> with TickerProviderStateMixin {
  static const List<Map<String, dynamic>> _modes = [
    {'label': 'Focus', 'minutes': 25, 'color': Color(0xFF6366F1), 'icon': LucideIcons.brain},
    {'label': 'Short Break', 'minutes': 5, 'color': Color(0xFF10B981), 'icon': LucideIcons.coffee},
    {'label': 'Long Break', 'minutes': 15, 'color': Color(0xFF3B82F6), 'icon': LucideIcons.sunset},
  ];

  int _modeIndex = 0;
  late int _secondsRemaining;
  Timer? _timer;
  bool _isRunning = false;
  int _completedSessions = 0;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = _modes[0]['minutes'] * 60;
    _pulseController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _setMode(int index) {
    _timer?.cancel();
    setState(() {
      _modeIndex = index;
      _isRunning = false;
      _secondsRemaining = _modes[index]['minutes'] * 60;
    });
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        setState(() {
          if (_secondsRemaining > 0) {
            _secondsRemaining--;
          } else {
            t.cancel();
            _isRunning = false;
            if (_modeIndex == 0) _completedSessions++;
          }
        });
      });
    }
    setState(() => _isRunning = !_isRunning);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _secondsRemaining = _modes[_modeIndex]['minutes'] * 60;
      _isRunning = false;
    });
  }

  String _formatTime(int seconds) {
    final m = (seconds ~/ 60).toString().padLeft(2, '0');
    final s = (seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  double get _progress {
    final total = _modes[_modeIndex]['minutes'] * 60;
    return 1 - (_secondsRemaining / total);
  }

  @override
  Widget build(BuildContext context) {
    final mode = _modes[_modeIndex];
    final color = mode['color'] as Color;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('YFocus', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -1, fontSize: 28, color: Color(0xFF1E293B))),
                    Text('${_completedSessions} sessions today', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.grey.shade400)),
                  ]),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(14)),
                    child: Icon(mode['icon'] as IconData, color: color, size: 22),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Mode selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: List.generate(_modes.length, (i) {
                  final selected = _modeIndex == i;
                  final c = _modes[i]['color'] as Color;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _setMode(i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: selected ? c : Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(_modes[i]['label'] as String,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: selected ? Colors.white : Colors.grey.shade400)),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 48),
            // Timer circle
            SizedBox(
              width: 260, height: 260,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _pulseController,
                    builder: (ctx, child) => Transform.scale(
                      scale: _isRunning ? (1 + _pulseController.value * 0.02) : 1.0,
                      child: child,
                    ),
                    child: CustomPaint(
                      size: const Size(260, 260),
                      painter: _TimerPainter(progress: _progress, color: color),
                    ),
                  ),
                  Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(_formatTime(_secondsRemaining),
                      style: const TextStyle(fontSize: 58, fontWeight: FontWeight.w900, letterSpacing: -2, color: Color(0xFF1E293B))),
                    Text(mode['label'] as String,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color, letterSpacing: 1.5)),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 48),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: _reset,
                  icon: const Icon(LucideIcons.refreshCw),
                  color: Colors.grey.shade400,
                  iconSize: 22,
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: _toggleTimer,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: color.withOpacity(0.35), blurRadius: 24, offset: const Offset(0, 8))],
                    ),
                    child: Icon(_isRunning ? LucideIcons.pause : LucideIcons.play, color: Colors.white, size: 32),
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  onPressed: () => _setMode((_modeIndex + 1) % _modes.length),
                  icon: const Icon(LucideIcons.skipForward),
                  color: Colors.grey.shade400,
                  iconSize: 22,
                ),
              ],
            ),
            const SizedBox(height: 40),
            // Session dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(4, (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i < _completedSessions % 4 ? 24 : 10,
                height: 10,
                decoration: BoxDecoration(
                  color: i < _completedSessions % 4 ? color : Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(5),
                ),
              )),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerPainter extends CustomPainter {
  final double progress;
  final Color color;
  _TimerPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    final bgPaint = Paint()..color = Colors.grey.shade100..style = PaintingStyle.stroke..strokeWidth = 12..strokeCap = StrokeCap.round;
    canvas.drawCircle(center, radius, bgPaint);

    final fgPaint = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 12..strokeCap = StrokeCap.round;
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), -math.pi / 2, 2 * math.pi * progress, false, fgPaint);
  }

  @override
  bool shouldRepaint(_TimerPainter old) => old.progress != progress || old.color != color;
}
