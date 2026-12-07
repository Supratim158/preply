import 'dart:math' as math;
import 'package:flutter/material.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget? child;
  final List<Color>? baseColors;
  final List<Color>? blobColors;
  final List<Color>? lineColors;
  final int blobCount;
  final double? blobOpacity;
  final double blur;
  final int speed;
  final double? lineOpacity;
  final bool touchLines;
  final bool? isLight;

  const AnimatedBackground({
    super.key,
    this.child,
    this.baseColors,
    this.blobColors,
    this.lineColors,
    this.blobCount = 1,
    this.blobOpacity,
    this.blur = 85,
    this.speed = 1,
    this.lineOpacity,
    this.touchLines = true,
    this.isLight,
  });

  /// Dedicated constructor for explicit light mode styling
  const AnimatedBackground.light({
    super.key,
    this.child,
    this.baseColors = const [
      Color(0xFFE2E8F0),
      Color(0xFFD9E2EC),
      Color(0xFFE2E8F0),
    ],
    this.blobColors = const [
      Color(0xFF6366F1),
      Color(0xFF7C3AED),
    ],
    this.lineColors = const [
      Color(0xFF6366F1),
      Color(0xFF8B5CF6),
      Color(0xFF7C3AED),
    ],
    this.blobCount = 1,
    this.blobOpacity = 0.38,
    this.blur = 80,
    this.speed = 1,
    this.lineOpacity = 0.16,
    this.touchLines = true,
  }) : isLight = true;

  /// Dedicated constructor for explicit dark mode styling
  const AnimatedBackground.dark({
    super.key,
    this.child,
    this.baseColors = const [
      Color(0xFF000000),
      Color(0xFF000000),
      Color(0xFF000000),
    ],
    this.blobColors = const [
      Color(0xFFFFF1C2),
    ],
    this.lineColors = const [
      Color(0xFFFFD98A),
      Color(0xFFFFE7AD),
      Color(0xFFFFF1C2),
    ],
    this.blobCount = 1,
    this.blobOpacity = 0.13,
    this.blur = 85,
    this.speed = 1,
    this.lineOpacity = 0.16,
    this.touchLines = true,
  }) : isLight = false;

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  final Stopwatch _clock = Stopwatch()..start();
  final math.Random _rnd = math.Random();

  late List<_Blob> _blobs;

  final List<_Line> _lines = [];
  final Map<int, Offset> _lastSpawn = {};

  int _colorIndex = 0;

  static const int _maxLines = 60;
  static const int _lifeMs = 1300;

  bool? _cachedIsDark;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60),
    )
      ..addListener(_prune)
      ..repeat();

    _generate(true);
  }

  void _generate(bool isDark) {
    final rnd = math.Random(7);

    final colors = widget.blobColors ??
        (isDark
            ? const [Color(0xFFFFF1C2)]
            : const [Color(0xFF6366F1), Color(0xFF7C3AED)]);

    _blobs = List.generate(widget.blobCount, (i) {
      return _Blob(
        color: colors[i % colors.length],
        centerX: 0.5,
        centerY: 0.5,
        radiusX: 0.20 + rnd.nextDouble() * 0.10,
        radiusY: 0.20 + rnd.nextDouble() * 0.10,
        size: 0.35 + rnd.nextDouble() * 0.10,
        phase: rnd.nextDouble() * math.pi * 2,
        cycles: 1,
      );
    });
  }

  void _prune() {
    final now = _clock.elapsedMilliseconds;

    _lines.removeWhere(
      (line) => now - line.birthMs > _lifeMs,
    );
  }

  bool get _reduceMotion => false;

  void _addLine(
    Offset position,
    Offset direction, {
    double extraSpeed = 0,
    required List<Color> colors,
  }) {
    if (_lines.length >= _maxLines) {
      _lines.removeAt(0);
    }

    final color = colors[_colorIndex % colors.length];
    _colorIndex++;

    final speed = (60.0 + _rnd.nextDouble() * 80.0) + extraSpeed;
    final length = 40.0 + _rnd.nextDouble() * 50.0;
    final width = 1.0 + _rnd.nextDouble() * 1.0;

    _lines.add(
      _Line(
        origin: position,
        dir: direction,
        speed: speed,
        length: length,
        width: width,
        birthMs: _clock.elapsedMilliseconds,
        color: color,
      ),
    );
  }

  void _onDown(PointerDownEvent event, List<Color> colors) {
    if (!widget.touchLines || _reduceMotion) return;

    _lastSpawn[event.pointer] = event.localPosition;

    for (int i = 0; i < 3; i++) {
      final angle = _rnd.nextDouble() * math.pi * 2;

      final dir = Offset(
        math.cos(angle),
        math.sin(angle),
      );

      _addLine(
        event.localPosition,
        dir,
        extraSpeed: 40,
        colors: colors,
      );
    }
  }

  void _onMove(PointerMoveEvent event, List<Color> colors) {
    if (!widget.touchLines || _reduceMotion) return;

    final last = _lastSpawn[event.pointer] ?? event.localPosition;

    final delta = event.localPosition - last;
    final distance = delta.distance;

    if (distance < 14) return;

    final direction = delta / distance;

    _addLine(
      event.localPosition,
      direction,
      extraSpeed: distance * 6,
      colors: colors,
    );

    _lastSpawn[event.pointer] = event.localPosition;
  }

  void _onUp(PointerEvent event) {
    _lastSpawn.remove(event.pointer);
  }

  @override
  void dispose() {
    _controller.dispose();
    _clock.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    if (reduceMotion && _controller.isAnimating) {
      _controller.stop();
    } else if (!reduceMotion && !_controller.isAnimating) {
      _controller.repeat();
    }

    final isDark = widget.isLight == true
        ? false
        : (widget.isLight == false
            ? true
            : Theme.of(context).brightness == Brightness.dark);

    if (_cachedIsDark != isDark) {
      _cachedIsDark = isDark;
      _generate(isDark);
    }

    final resolvedBaseColors = widget.baseColors ??
        (isDark
            ? const [
                Color(0xFF000000),
                Color(0xFF000000),
                Color(0xFF000000),
              ]
            : const [
                Color(0xFFE2E8F0),
                Color(0xFFD9E2EC),
                Color(0xFFE2E8F0),
              ]);

    final resolvedLineColors = widget.lineColors ??
        (isDark
            ? const [
                Color(0xFFFFD98A),
                Color(0xFFFFE7AD),
                Color(0xFFFFF1C2),
              ]
            : const [
                Color(0xFF6366F1),
                Color(0xFF0EA5E9),
                Color(0xFF8B5CF6),
              ]);

    final resolvedBlobOpacity =
        widget.blobOpacity ?? (isDark ? 0.13 : 0.38);
    final resolvedLineOpacity =
        widget.lineOpacity ?? (isDark ? 0.16 : 0.16);

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (e) => _onDown(e, resolvedLineColors),
      onPointerMove: (e) => _onMove(e, resolvedLineColors),
      onPointerUp: _onUp,
      onPointerCancel: _onUp,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                return CustomPaint(
                  painter: _BackgroundPainter(
                    t: _controller.value,
                    speed: widget.speed.clamp(1, 8),
                    baseColors: resolvedBaseColors,
                    blobs: _blobs,
                    blobOpacity: resolvedBlobOpacity,
                    blur: widget.blur,
                    lines: _lines,
                    lineOpacity: resolvedLineOpacity,
                    nowMs: _clock.elapsedMilliseconds,
                    lifeMs: _lifeMs,
                    isDark: isDark,
                  ),
                );
              },
            ),
          ),
          if (widget.child != null) widget.child!,
        ],
      ),
    );
  }
}

// --------------------------------------------------
// BLOB MODEL
// --------------------------------------------------

class _Blob {
  _Blob({
    required this.color,
    required this.centerX,
    required this.centerY,
    required this.radiusX,
    required this.radiusY,
    required this.size,
    required this.phase,
    required this.cycles,
  });

  final Color color;
  final double centerX;
  final double centerY;
  final double radiusX;
  final double radiusY;
  final double size;
  final double phase;
  final int cycles;
}

// --------------------------------------------------
// TOUCH LINE MODEL
// --------------------------------------------------

class _Line {
  _Line({
    required this.origin,
    required this.dir,
    required this.speed,
    required this.length,
    required this.width,
    required this.birthMs,
    required this.color,
  });

  final Offset origin;
  final Offset dir;
  final double speed;
  final double length;
  final double width;
  final int birthMs;
  final Color color;
}

// --------------------------------------------------
// BACKGROUND PAINTER
// --------------------------------------------------

class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter({
    required this.t,
    required this.speed,
    required this.baseColors,
    required this.blobs,
    required this.blobOpacity,
    required this.blur,
    required this.lines,
    required this.lineOpacity,
    required this.nowMs,
    required this.lifeMs,
    required this.isDark,
  });

  final double t;
  final int speed;
  final List<Color> baseColors;
  final List<_Blob> blobs;
  final double blobOpacity;
  final double blur;
  final List<_Line> lines;
  final double lineOpacity;
  final int nowMs;
  final int lifeMs;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    // 1. Base gradient
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: baseColors,
        ).createShader(rect),
    );

    // 2. Animated glowing blobs
    final angle = t * math.pi * 2 * speed;
    final shortest = size.shortestSide;

    for (final blob in blobs) {
      final a = angle * blob.cycles + blob.phase;

      final dx =
          (blob.centerX + math.cos(a) * blob.radiusX) * size.width;
      final dy =
          (blob.centerY + math.sin(a * 0.8) * blob.radiusY) * size.height;

      final center = Offset(dx, dy);
      final radius = blob.size * shortest * 1.4;

      // Soft outer glow
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..color = blob.color.withOpacity(blobOpacity * (isDark ? 0.45 : 0.65))
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            blur,
          ),
      );

      // Inner glow
      canvas.drawCircle(
        center,
        radius * 0.65,
        Paint()
          ..color = blob.color.withOpacity(blobOpacity * (isDark ? 0.30 : 0.45))
          ..maskFilter = MaskFilter.blur(
            BlurStyle.normal,
            blur * 0.55,
          ),
      );
    }

    // 3. Touch interaction lines
    for (final line in lines) {
      final ageMs = nowMs - line.birthMs;

      if (ageMs < 0 || ageMs > lifeMs) continue;

      final life = ageMs / lifeMs;
      final head = line.origin + line.dir * (line.speed * ageMs / 1000.0);
      final tail = head - line.dir * line.length;
      final fade = (1 - life) * (1 - life);
      final peak = (lineOpacity * fade).clamp(0.0, 1.0);
      final lineRect = Rect.fromPoints(tail, head);

      // Outer glow line
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..color = line.color.withOpacity(peak * 0.35)
          ..strokeWidth = line.width * 5
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(
            BlurStyle.normal,
            6,
          ),
      );

      // Thin crisp line
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..strokeWidth = line.width
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke
          ..blendMode = isDark ? BlendMode.plus : BlendMode.srcOver
          ..shader = LinearGradient(
            colors: [
              line.color.withOpacity(0),
              line.color.withOpacity(peak),
            ],
          ).createShader(lineRect),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BackgroundPainter oldDelegate) {
    return true;
  }
}
