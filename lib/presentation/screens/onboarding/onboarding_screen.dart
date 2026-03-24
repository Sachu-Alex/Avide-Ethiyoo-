import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/theme/app_theme.dart';

// ── Data model ────────────────────────────────────────────────────────────────

class _PageData {
  final String titleEn;
  final String descEn;
  final List<Color> gradient;
  final IconData icon;

  const _PageData({
    required this.titleEn,
    required this.descEn,
    required this.gradient,
    required this.icon,
  });
}

const _pages = [
  _PageData(
    titleEn: 'Smart Location Alerts',
    descEn: 'Get notified the moment you arrive at your saved places. Set a radius, and the app does the rest.',
    gradient: [Color(0xFF1E3A8A), Color(0xFF7C3AED)],
    icon: Icons.location_on_rounded,
  ),
  _PageData(
    titleEn: 'Contextual Task Lists',
    descEn: 'Attach a checklist to each location. When you arrive, your tasks are already waiting for you.',
    gradient: [Color(0xFF0E7490), Color(0xFF1D4ED8)],
    icon: Icons.checklist_rounded,
  ),
  _PageData(
    titleEn: 'Auto Check-in Messages',
    descEn: 'Keep loved ones informed. Send an SMS or WhatsApp message automatically when you reach a destination.',
    gradient: [Color(0xFF065F46), Color(0xFF0891B2)],
    icon: Icons.message_rounded,
  ),
];

// ── Screen ────────────────────────────────────────────────────────────────────

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final _pageCtrl = PageController();
  int _current = 0;

  // Per-page illustration controllers
  late final List<AnimationController> _illCtrl;
  late final AnimationController _bgCtrl;

  @override
  void initState() {
    super.initState();

    _bgCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));

    _illCtrl = List.generate(
      _pages.length,
      (i) => AnimationController(
          vsync: this, duration: const Duration(milliseconds: 1800))
        ..repeat(reverse: true),
    );

    // Start first page illustration immediately
    _illCtrl[0].forward();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _bgCtrl.dispose();
    for (final c in _illCtrl) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _next() async {
    if (_current < _pages.length - 1) {
      _pageCtrl.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOutCubic,
      );
    } else {
      await _finish();
    }
  }

  Future<void> _skip() => _finish();

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_complete', true);
    if (mounted) context.go('/home');
  }

  void _onPageChanged(int index) {
    setState(() => _current = index);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final page = _pages[_current];

    return Scaffold(
      backgroundColor: page.gradient.first,
      body: Stack(
        children: [
          // ── Animated gradient background ──────────────────────────
          AnimatedContainer(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOutCubic,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: page.gradient,
              ),
            ),
            width: size.width,
            height: size.height,
          ),

          // ── Background decorative shapes ───────────────────────────
          Positioned(
            top: -60,
            right: -60,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withAlpha(15),
              ),
            ),
          ),
          Positioned(
            bottom: size.height * 0.35,
            left: -40,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withAlpha(10),
              ),
            ),
          ),

          // ── Skip button ────────────────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Align(
                alignment: Alignment.topRight,
                child: AnimatedOpacity(
                  opacity: _current < _pages.length - 1 ? 1 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: TextButton(
                    onPressed: _skip,
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white.withAlpha(200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                    ),
                    child: Text(
                      'Skip',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Illustration (top half) ────────────────────────────────
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.50,
            child: SafeArea(
              child: PageView.builder(
                controller: _pageCtrl,
                onPageChanged: _onPageChanged,
                itemCount: _pages.length,
                itemBuilder: (_, i) => _PageIllustration(
                  data: _pages[i],
                  controller: _illCtrl[i],
                ),
              ),
            ),
          ),

          // ── Bottom content sheet ───────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.fromLTRB(
                28,
                32,
                28,
                MediaQuery.of(context).padding.bottom + 28,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(36)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(40),
                    blurRadius: 40,
                    offset: const Offset(0, -8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Page dots
                  Row(
                    children: List.generate(_pages.length, (i) {
                      final active = i == _current;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.only(right: 6),
                        width: active ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? _pages[_current].gradient.first
                              : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),

                  // English title
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    transitionBuilder: (child, anim) => FadeTransition(
                      opacity: anim,
                      child: SlideTransition(
                        position: Tween(
                                begin: const Offset(0.1, 0),
                                end: Offset.zero)
                            .animate(anim),
                        child: child,
                      ),
                    ),
                    child: Align(
                      key: ValueKey('title_$_current'),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _pages[_current].titleEn,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.5,
                          height: 1.2,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  const SizedBox(height: 16),

                  // English description
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: Text(
                      _pages[_current].descEn,
                      key: ValueKey('desc_$_current'),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textSecondary,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // CTA button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: _pages[_current].gradient,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: _pages[_current].gradient.first.withAlpha(100),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _next,
                          borderRadius: BorderRadius.circular(18),
                          child: Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _current < _pages.length - 1
                                      ? 'Continue'
                                      : 'Get Started',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Page illustration widget ───────────────────────────────────────────────────

class _PageIllustration extends StatelessWidget {
  final _PageData data;
  final AnimationController controller;

  const _PageIllustration({required this.data, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        final t = controller.value;
        return Center(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow ring 1
              Transform.scale(
                scale: 1.0 + math.sin(t * math.pi) * 0.12,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(18),
                  ),
                ),
              ),
              // Outer glow ring 2
              Transform.scale(
                scale: 1.0 + math.sin(t * math.pi + 0.5) * 0.08,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(28),
                  ),
                ),
              ),
              // Icon container
              Transform.translate(
                offset: Offset(0, math.sin(t * math.pi * 2) * 8),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(40),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Icon(
                    data.icon,
                    size: 50,
                    color: data.gradient.first,
                  ),
                ),
              ),
              // Orbiting dot
              Transform.translate(
                offset: Offset(
                  math.cos(t * math.pi * 2) * 90,
                  math.sin(t * math.pi * 2) * 40,
                ),
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(30),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
              // Second orbiting dot (offset phase)
              Transform.translate(
                offset: Offset(
                  math.cos(t * math.pi * 2 + math.pi) * 70,
                  math.sin(t * math.pi * 2 + math.pi) * 30,
                ),
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withAlpha(180),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
