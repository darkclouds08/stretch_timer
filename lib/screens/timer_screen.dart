import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'settings_screen.dart';

enum Phase { idle, stretch, switching }

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen>
    with SingleTickerProviderStateMixin {
  Phase _phase = Phase.idle;
  int _stretchDuration = 10;
  int _switchDuration = 3;
  int _remaining = 10;
  int _stretchCount = 0;
  Timer? _timer;
  late AnimationController _progressController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  static const Color _stretchColor = Color(0xFF4ADE80);
  static const Color _switchColor = Color(0xFFFB923C);

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: Duration(seconds: _stretchDuration),
    )..value = 1.0;
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _stretchDuration = prefs.getInt('stretch') ?? 10;
      _switchDuration = prefs.getInt('switch') ?? 3;
      _remaining = _stretchDuration;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _progressController.dispose();
    _audioPlayer.dispose();
    WakelockPlus.disable();
    super.dispose();
  }

  Color get _accentColor =>
      _phase == Phase.switching ? _switchColor : _stretchColor;

  String get _phaseLabel {
    switch (_phase) {
      case Phase.idle:
        return 'READY';
      case Phase.stretch:
        return 'STRETCH';
      case Phase.switching:
        return 'SWITCH';
    }
  }

  void _start() {
    WakelockPlus.enable();
    setState(() {
      _phase = Phase.stretch;
      _stretchCount = 1;
      _remaining = _stretchDuration;
    });
    _progressController.duration = Duration(seconds: _stretchDuration);
    _progressController.value = 0.0;
    _progressController.forward();
    _startTick();
  }

  void _stop() {
    _timer?.cancel();
    _progressController.stop();
    _progressController.value = 1.0;
    WakelockPlus.disable();
    setState(() {
      _phase = Phase.idle;
      _remaining = _stretchDuration;
      _stretchCount = 0;
    });
  }

  void _startTick() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (_remaining <= 0) return;

    setState(() {
      _remaining--;
    });

    if (_phase == Phase.switching && _remaining > 0) {
      _playBeep();
    }

    if (_remaining == 0) {
      _timer?.cancel();
      Future.delayed(const Duration(milliseconds: 100), _nextPhase);
    }
  }

  void _nextPhase() {
    if (_phase == Phase.stretch) {
      setState(() {
        _phase = Phase.switching;
        _remaining = _switchDuration;
      });
      _progressController.duration = Duration(seconds: _switchDuration);
      _progressController.value = 0.0;
      _progressController.forward();
      _playBeep();
      _startTick();
    } else if (_phase == Phase.switching) {
      setState(() {
        _phase = Phase.stretch;
        _stretchCount++;
        _remaining = _stretchDuration;
      });
      _progressController.duration = Duration(seconds: _stretchDuration);
      _progressController.value = 0.0;
      _progressController.forward();
      _startTick();
    }
  }

  Future<void> _playBeep() async {
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource('beep.wav'));
  }

  void _openSettings() async {
    final result = await Navigator.push<Map<String, int>>(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SettingsScreen(
          stretchDuration: _stretchDuration,
          switchDuration: _switchDuration,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 1),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            )),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
    if (result != null) {
      setState(() {
        _stretchDuration = result['stretch']!;
        _switchDuration = result['switch']!;
        if (_phase == Phase.idle) {
          _remaining = _stretchDuration;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              // Top bar
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'stretch timer',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.3),
                        fontSize: 13,
                        letterSpacing: 3,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    if (_phase == Phase.idle)
                      GestureDetector(
                        onTap: _openSettings,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            Icons.tune_rounded,
                            color: Colors.white.withOpacity(0.3),
                            size: 20,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const Spacer(flex: 2),

              // Stretch counter
              AnimatedOpacity(
                opacity: _phase != Phase.idle ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 300),
                child: Text(
                  '# $_stretchCount',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.25),
                    fontSize: 15,
                    letterSpacing: 4,
                    fontWeight: FontWeight.w300,
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Circular timer
              AnimatedBuilder(
                animation: _progressController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _ArcPainter(
                      progress: 1.0 - _progressController.value,
                      color: _accentColor,
                    ),
                    child: SizedBox(
                      width: 240,
                      height: 240,
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 300),
                          style: TextStyle(
                            color: _phase == Phase.idle
                                ? Colors.white.withOpacity(0.15)
                                : _accentColor,
                            fontSize: 80,
                            fontWeight: FontWeight.w100,
                            letterSpacing: -2,
                          ),
                          child: Text(
                            _remaining.toString().padLeft(2, '0'),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 28),

              // Phase label
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  color: _phase == Phase.idle
                      ? Colors.white.withOpacity(0.15)
                      : _accentColor,
                  fontSize: 11,
                  letterSpacing: 6,
                  fontWeight: FontWeight.w600,
                ),
                child: Text(_phaseLabel),
              ),

              const Spacer(flex: 3),

              // Start/Stop button
              GestureDetector(
                onTap: _phase == Phase.idle ? _start : _stop,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  width: double.infinity,
                  height: 60,
                  decoration: BoxDecoration(
                    color: _phase == Phase.idle
                        ? _stretchColor
                        : Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(16),
                    border: _phase != Phase.idle
                        ? Border.all(
                            color: Colors.white.withOpacity(0.08),
                            width: 1,
                          )
                        : null,
                  ),
                  child: Center(
                    child: Text(
                      _phase == Phase.idle ? 'START' : 'STOP',
                      style: TextStyle(
                        color: _phase == Phase.idle
                            ? const Color(0xFF0A0A0A)
                            : Colors.white.withOpacity(0.5),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 5,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final double progress;
  final Color color;

  _ArcPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    // Background track
    final trackPaint = Paint()
      ..color = color.withOpacity(0.08)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // Progress arc
    if (progress > 0) {
      final arcPaint = Paint()
        ..color = color
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      const startAngle = -math.pi / 2;
      final sweepAngle = 2 * math.pi * progress;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.progress != progress || old.color != color;
}
