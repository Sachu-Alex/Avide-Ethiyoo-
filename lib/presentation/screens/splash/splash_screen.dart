import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_theme.dart';

// ── Entry ─────────────────────────────────────────────────────────────────────

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Controllers
  late final AnimationController _mapCtrl;   // map elements reveal
  late final AnimationController _logoCtrl;  // logo pop-in
  late final AnimationController _textCtrl;  // text entrance
  late final AnimationController _pulseCtrl; // continuous pin pulse

  // Derived animations
  late final Animation<double> _mapReveal;
  late final Animation<double> _roadDraw;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _textFade;

  bool _navigated = false;

  @override
  void initState() {
    super.initState();

    _mapCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200));
    _logoCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1100));
    _textCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 2200))
      ..repeat();

    _mapReveal = CurvedAnimation(parent: _mapCtrl, curve: Curves.easeOut)
        .drive(Tween(begin: 0.0, end: 1.0));

    _roadDraw = CurvedAnimation(
      parent: _mapCtrl,
      curve: const Interval(0.05, 0.75, curve: Curves.easeInOut),
    ).drive(Tween(begin: 0.0, end: 1.0));

    _logoScale = CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut)
        .drive(Tween(begin: 0.0, end: 1.0));

    _logoFade = CurvedAnimation(
      parent: _logoCtrl,
      curve: const Interval(0.0, 0.35),
    ).drive(Tween(begin: 0.0, end: 1.0));

    _textSlide = CurvedAnimation(parent: _textCtrl, curve: Curves.easeOutCubic)
        .drive(Tween(begin: const Offset(0, 0.5), end: Offset.zero));

    _textFade = CurvedAnimation(parent: _textCtrl, curve: Curves.easeOut)
        .drive(Tween(begin: 0.0, end: 1.0));

    // ── Sequence ──────────────────────────────────────────────────
    _mapCtrl.forward();
    _delay(500, () => _logoCtrl.forward());
    _delay(1300, () => _textCtrl.forward());
    _delay(3500, _navigate); // primary nav trigger
    // Safety net: always navigate after 5 s
    _delay(5000, _navigate);
  }

  void _delay(int ms, VoidCallback fn) =>
      Future.delayed(Duration(milliseconds: ms), () {
        if (mounted) fn();
      });

  Future<void> _navigate() async {
    if (!mounted || _navigated) return;
    _navigated = true;

    bool done = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      done = prefs.getBool('onboarding_complete') ?? false;
    } catch (_) {
      done = false;
    }

    if (mounted) context.go(done ? '/home' : '/onboarding');
  }

  @override
  void dispose() {
    _mapCtrl.dispose();
    _logoCtrl.dispose();
    _textCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final logoCy = size.height * 0.40;

    return Scaffold(
      backgroundColor: const Color(0xFF040C1C),
      body: Stack(
        children: [
          // ── 1. Animated map background ───────────────────────────
          AnimatedBuilder(
            animation: Listenable.merge([_mapCtrl, _pulseCtrl]),
            builder: (_, __) => RepaintBoundary(
              child: CustomPaint(
                size: size,
                painter: _MapPainter(
                  mapReveal: _mapReveal.value,
                  roadDraw: _roadDraw.value,
                  pinPulse: _pulseCtrl.value,
                ),
              ),
            ),
          ),

          // ── 2. Radial spotlight under logo ───────────────────────
          AnimatedBuilder(
            animation: _logoFade,
            builder: (_, __) => RepaintBoundary(
              child: CustomPaint(
                size: size,
                painter: _SpotlightPainter(
                  intensity: _logoFade.value,
                  center: Offset(size.width / 2, logoCy),
                ),
              ),
            ),
          ),

          // ── 3. Content ────────────────────────────────────────────
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Spacer(flex: 3),

                // Logo
                AnimatedBuilder(
                  animation: _logoCtrl,
                  builder: (_, __) => Opacity(
                    opacity: _logoFade.value,
                    child: Transform.scale(
                      scale: _logoScale.value,
                      child: const _LogoBadge(),
                    ),
                  ),
                ),

                const SizedBox(height: 52),

                // Text block
                SizedBox(
                  width: double.infinity,
                  child: SlideTransition(
                    position: _textSlide,
                    child: FadeTransition(
                      opacity: _textFade,
                      child: const _TextBlock(),
                    ),
                  ),
                ),

                const Spacer(flex: 3),

                // Loading bar
                FadeTransition(
                  opacity: _textFade,
                  child: const _BottomLoader(),
                ),

                const SizedBox(height: 52),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Logo badge ────────────────────────────────────────────────────────────────

class _LogoBadge extends StatelessWidget {
  const _LogoBadge();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Outer soft glow disc
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                AppColors.primary.withAlpha(50),
                AppColors.secondary.withAlpha(20),
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        ),
        // Thin outer ring
        Container(
          width: 110,
          height: 110,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primary.withAlpha(60),
              width: 1.5,
            ),
          ),
        ),
        // Main gradient circle
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF3B82F6), Color(0xFF7C3AED)],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withAlpha(130),
                blurRadius: 36,
                spreadRadius: 4,
              ),
              BoxShadow(
                color: AppColors.secondary.withAlpha(60),
                blurRadius: 24,
                offset: const Offset(6, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.location_on_rounded,
            color: Colors.white,
            size: 46,
          ),
        ),
      ],
    );
  }
}

// ── Text block ────────────────────────────────────────────────────────────────

class _TextBlock extends StatelessWidget {
  const _TextBlock();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // English name
        Text(
          'Avide Ethiyoo',
          textAlign: TextAlign.center,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: Colors.white,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 18),
        // Pill tagline
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 18, vertical: 7),
          decoration: BoxDecoration(
            color: Colors.white.withAlpha(16),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withAlpha(35)),
          ),
          child: Text(
            'Smart Location Alerts & Auto Check-ins',
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: Colors.white.withAlpha(160),
              letterSpacing: 0.3,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Bottom loader ─────────────────────────────────────────────────────────────

class _BottomLoader extends StatelessWidget {
  const _BottomLoader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 48,
          child: LinearProgressIndicator(
            backgroundColor: Colors.white.withAlpha(25),
            valueColor:
                const AlwaysStoppedAnimation(AppColors.primary),
            borderRadius: BorderRadius.circular(4),
            minHeight: 3,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Loading…',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: Colors.white.withAlpha(70),
          ),
        ),
      ],
    );
  }
}

// ── Map CustomPainter ─────────────────────────────────────────────────────────

class _MapPainter extends CustomPainter {
  final double mapReveal;
  final double roadDraw;
  final double pinPulse;

  const _MapPainter({
    required this.mapReveal,
    required this.roadDraw,
    required this.pinPulse,
  });

  // (relX, relY) pin positions
  static const _pins = [
    (0.13, 0.13),
    (0.82, 0.10),
    (0.07, 0.52),
    (0.88, 0.46),
    (0.60, 0.73),
    (0.18, 0.78),
    (0.85, 0.75),
    (0.45, 0.18),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    _drawGrid(canvas, size);
    _drawBlocks(canvas, size);
    _drawRoads(canvas, size);
    _drawPins(canvas, size);
  }

  // ── Grid ────────────────────────────────────────────────────────
  void _drawGrid(Canvas canvas, Size size) {
    final alpha = (mapReveal * 55).round().clamp(0, 55);
    if (alpha == 0) return;
    final p = Paint()
      ..color = Color.fromARGB(alpha, 18, 40, 74)
      ..strokeWidth = 0.7;
    const step = 56.0;
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
  }

  // ── City blocks ─────────────────────────────────────────────────
  void _drawBlocks(Canvas canvas, Size size) {
    if (mapReveal < 0.1) return;
    final t = ((mapReveal - 0.1) / 0.45).clamp(0.0, 1.0);
    final alpha = (t * 90).round().clamp(0, 90);
    if (alpha == 0) return;

    final p = Paint()
      ..color = Color.fromARGB(alpha, 7, 20, 42)
      ..style = PaintingStyle.fill;

    // [l, t, w, h] fractions
    const blocks = [
      [0.04, 0.07, 0.09, 0.05],
      [0.15, 0.05, 0.07, 0.04],
      [0.70, 0.05, 0.12, 0.06],
      [0.86, 0.10, 0.10, 0.07],
      [0.03, 0.54, 0.07, 0.06],
      [0.04, 0.68, 0.11, 0.05],
      [0.82, 0.60, 0.13, 0.06],
      [0.72, 0.74, 0.10, 0.07],
      [0.56, 0.79, 0.11, 0.06],
      [0.19, 0.82, 0.09, 0.06],
    ];

    for (final b in blocks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(b[0] * size.width, b[1] * size.height,
              b[2] * size.width, b[3] * size.height),
          const Radius.circular(3),
        ),
        p,
      );
    }
  }

  // ── Roads ────────────────────────────────────────────────────────
  void _drawRoads(Canvas canvas, Size size) {
    if (roadDraw <= 0) return;

    final major = Paint()
      ..color = const Color(0xFF0D2040)
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final minor = Paint()
      ..color = const Color(0xFF0A1830)
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Road 1 – horizontal sweep
    _drawCurve(canvas, major, roadDraw, [
      Offset(0, size.height * 0.30),
      Offset(size.width * 0.28, size.height * 0.27),
      Offset(size.width * 0.58, size.height * 0.34),
      Offset(size.width, size.height * 0.31),
    ]);

    // Road 2 – diagonal left
    _drawCurve(canvas, minor, math.min(1, roadDraw * 1.2), [
      Offset(size.width * 0.10, 0),
      Offset(size.width * 0.17, size.height * 0.32),
      Offset(size.width * 0.22, size.height * 0.52),
      Offset(size.width * 0.28, size.height * 0.78),
    ]);

    // Road 3 – right side
    _drawCurve(canvas, minor, math.min(1, roadDraw * 1.3), [
      Offset(size.width * 0.76, 0),
      Offset(size.width * 0.80, size.height * 0.28),
      Offset(size.width * 0.74, size.height * 0.52),
      Offset(size.width * 0.82, size.height * 0.78),
    ]);

    // Road 4 – lower horizontal
    _drawCurve(canvas, major, math.min(1, roadDraw * 1.1), [
      Offset(0, size.height * 0.73),
      Offset(size.width * 0.32, size.height * 0.71),
      Offset(size.width * 0.62, size.height * 0.76),
      Offset(size.width, size.height * 0.74),
    ]);

    // Road 5 – mid connector
    _drawCurve(canvas, minor, math.min(1, roadDraw * 0.9), [
      Offset(size.width * 0.28, size.height * 0.78),
      Offset(size.width * 0.40, size.height * 0.75),
      Offset(size.width * 0.55, size.height * 0.73),
      Offset(size.width * 0.82, size.height * 0.78),
    ]);
  }

  void _drawCurve(
      Canvas canvas, Paint paint, double progress, List<Offset> pts) {
    if (pts.length < 2 || progress <= 0) return;
    final path = Path()..moveTo(pts[0].dx, pts[0].dy);
    if (pts.length == 4) {
      path.cubicTo(
          pts[1].dx, pts[1].dy, pts[2].dx, pts[2].dy, pts[3].dx, pts[3].dy);
    } else {
      path.lineTo(pts[1].dx, pts[1].dy);
    }
    for (final m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * progress.clamp(0, 1)), paint);
    }
  }

  // ── Pins ─────────────────────────────────────────────────────────
  void _drawPins(Canvas canvas, Size size) {
    if (mapReveal < 0.2) return;

    for (int i = 0; i < _pins.length; i++) {
      final delay = 0.20 + i * 0.05;
      final reveal = ((mapReveal - delay) / 0.12).clamp(0.0, 1.0);
      if (reveal <= 0) continue;

      final p = _pins[i];
      _drawPin(canvas, Offset(p.$1 * size.width, p.$2 * size.height),
          reveal, i);
    }
  }

  void _drawPin(Canvas canvas, Offset pos, double reveal, int index) {
    final phase = ((pinPulse + index * 0.14) % 1.0);

    // Outer pulse ring
    final ringAlpha = ((1 - phase) * 0.28 * reveal * 255).round().clamp(0, 255);
    if (ringAlpha > 0) {
      canvas.drawCircle(
        pos,
        (10 + phase * 38) * reveal,
        Paint()
          ..color = Color.fromARGB(ringAlpha, 37, 99, 235)
          ..strokeWidth = 1.2
          ..style = PaintingStyle.stroke,
      );
    }

    // Inner ring (offset phase)
    final phase2 = ((pinPulse + index * 0.14 + 0.5) % 1.0);
    final ringAlpha2 =
        ((1 - phase2) * 0.18 * reveal * 255).round().clamp(0, 255);
    if (ringAlpha2 > 0) {
      canvas.drawCircle(
        pos,
        (8 + phase2 * 28) * reveal,
        Paint()
          ..color = Color.fromARGB(ringAlpha2, 124, 58, 237)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke,
      );
    }

    // Dot fill
    final dotAlpha = (0.55 * reveal * 255).round().clamp(0, 255);
    canvas.drawCircle(
      pos,
      4.5 * reveal,
      Paint()
        ..color = Color.fromARGB(dotAlpha, 59, 130, 246)
        ..style = PaintingStyle.fill,
    );

    // White centre
    final wAlpha = (0.85 * reveal * 255).round().clamp(0, 255);
    canvas.drawCircle(
      pos,
      1.8 * reveal,
      Paint()
        ..color = Color.fromARGB(wAlpha, 255, 255, 255)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.mapReveal != mapReveal ||
      old.roadDraw != roadDraw ||
      old.pinPulse != pinPulse;
}

// ── Spotlight CustomPainter ───────────────────────────────────────────────────

class _SpotlightPainter extends CustomPainter {
  final double intensity;
  final Offset center;

  const _SpotlightPainter({required this.intensity, required this.center});

  @override
  void paint(Canvas canvas, Size size) {
    if (intensity <= 0) return;

    // Blue spotlight
    final rect = Rect.fromCenter(center: center, width: 380, height: 380);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Color.fromRGBO(37, 99, 235, 0.09 * intensity),
            Color.fromRGBO(124, 58, 237, 0.05 * intensity),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_SpotlightPainter old) =>
      old.intensity != intensity || old.center != center;
}
