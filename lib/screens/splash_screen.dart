import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme/colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulse;
  late final AnimationController _merge;
  late final AnimationController _morph;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _merge = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _morph = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _start();
  }

  Future<void> _start() async {
    await _pulse.forward();
    await _merge.forward();
    await _morph.forward();
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    context.read<AppState>().completeSplash();
  }

  @override
  void dispose() {
    _pulse.dispose();
    _merge.dispose();
    _morph.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = dark ? AppPalette.paperDark : AppPalette.paper;
    final ink = dark ? AppPalette.inkOnDark : AppPalette.ink;
    final inkLight = dark ? AppPalette.inkOnDarkMuted : AppPalette.inkLight;

    return Scaffold(
      backgroundColor: bg,
      body: Center(
        child: AnimatedBuilder(
          animation: Listenable.merge([_pulse, _merge, _morph]),
          builder: (context, _) {
            return SizedBox(
              width: 200,
              height: 200,
              child: CustomPaint(
                painter: _SplashPainter(
                  pulse: _pulse.value,
                  merge: _merge.value,
                  morph: _morph.value,
                  ink: ink,
                  inkLight: inkLight,
                  bg: bg,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SplashPainter extends CustomPainter {
  final double pulse;
  final double merge;
  final double morph;
  final Color ink;
  final Color inkLight;
  final Color bg;

  _SplashPainter({
    required this.pulse,
    required this.merge,
    required this.morph,
    required this.ink,
    required this.inkLight,
    required this.bg,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final spread = size.width * 0.24;
    final basePositions = [
      Offset(center.dx - spread, center.dy),
      Offset(center.dx, center.dy),
      Offset(center.dx + spread, center.dy),
    ];
    final dotPositions = basePositions
        .map((p) => Offset.lerp(p, center, merge)!)
        .toList();

    final bubbleSize = _lerp(0, size.width * 0.46, merge);
    final logoSize = size.width * 0.46;
    final shapeWidth = _lerp(bubbleSize, logoSize, morph);
    final shapeHeight = _lerp(bubbleSize, logoSize * 0.86, morph);
    final shapeRadius = _lerp(bubbleSize / 2, logoSize * 0.28, morph);
    final shapeOpacity = _lerp(merge.clamp(0.0, 1.0), 1.0, morph);

    // Shape (bubble morphing into a slightly rounded rectangle)
    if (merge > 0.05) {
      final shape = Paint()..color = ink.withValues(alpha: shapeOpacity);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: center, width: shapeWidth, height: shapeHeight),
          Radius.circular(shapeRadius),
        ),
        shape,
      );

      // Speech-bubble tail (fades as morph completes)
      final tailFade = (1 - morph).clamp(0.0, 1.0);
      if (tailFade > 0.05 && bubbleSize > 4) {
        final tail = Path()
          ..moveTo(center.dx - bubbleSize * 0.18, center.dy + bubbleSize * 0.40)
          ..lineTo(center.dx - bubbleSize * 0.05, center.dy + bubbleSize * 0.58)
          ..lineTo(center.dx + bubbleSize * 0.05, center.dy + bubbleSize * 0.40)
          ..close();
        canvas.drawPath(tail, Paint()..color = ink.withValues(alpha: tailFade));
      }

      // Three dots reveal inside the logo as morph completes
      if (morph > 0.4) {
        final glyphOpacity = ((morph - 0.4) / 0.6).clamp(0.0, 1.0);
        final p = Paint()..color = bg.withValues(alpha: glyphOpacity);
        const dotR = 4.5;
        canvas.drawCircle(Offset(center.dx - 12, center.dy), dotR, p);
        canvas.drawCircle(Offset(center.dx, center.dy), dotR, p);
        canvas.drawCircle(Offset(center.dx + 12, center.dy), dotR, p);
      }
    }

    // Three dots (ink + two muted tones) pulsing, fading as they merge
    final dotOpacity = (1 - merge).clamp(0.0, 1.0);
    if (dotOpacity > 0.02) {
      final pulseScale = 0.85 + sin(pulse * pi * 2) * 0.15;
      final palette = [ink, inkLight, ink];
      for (var i = 0; i < dotPositions.length; i++) {
        final r = 11.0 * pulseScale;
        final p = Paint()..color = palette[i].withValues(alpha: dotOpacity);
        canvas.drawCircle(dotPositions[i], r, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SplashPainter old) =>
      old.pulse != pulse ||
      old.merge != merge ||
      old.morph != morph ||
      old.ink != ink;
}

double _lerp(num a, num b, double t) => a + (b - a) * t;
