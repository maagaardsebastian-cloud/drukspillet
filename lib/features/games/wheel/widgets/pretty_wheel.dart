import 'dart:math';
import 'package:flutter/material.dart';

/// Seam‑fri premium‑hjul:
/// - Én global SweepGradient (samme første/sidste farve => ingen seam)
/// - Per‑wedge overlay (lys/mørk) for tydelig adskillelse
/// - Separatorer i én pass
/// - Vandrette labels
class PrettyWheel extends StatelessWidget {
  final List<String> items;

  /// Vinkel i radianer (0 = opad).
  final double angle;

  /// Kvadratisk størrelse.
  final double size;

  /// Ny: highlight-ring (lys bue) der kan animeres rundt om kanten
  final bool showHighlight;

  /// 0..1 fremdrift for highlight-rotation (styr den udefra via AnimationController)
  final double highlightProgress;

  const PrettyWheel({
    super.key,
    required this.items,
    required this.angle,
    required this.size,
    this.showHighlight = false,
    this.highlightProgress = 0.0,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Blød ydre glød
          Container(
            width: size * 0.98,
            height: size * 0.98,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: cs.primary.withOpacity(0.35),
                  blurRadius: 28,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),
          // Selve hjulet
          CustomPaint(
            size: Size.square(size),
            painter: _WheelPainter(
              items: items,
              angle: angle,
              primary: cs.primary,
              onSurface: cs.onSurface,
              surface: Theme.of(context).scaffoldBackgroundColor,
            ),
          ),

          // Ny: Highlight ring (tegnes ovenpå hjulet)
          if (showHighlight)
            CustomPaint(
              size: Size.square(size),
              painter: _HighlightRingPainter(
                progress: highlightProgress,
                color: cs.primary,
              ),
            ),

          // Center hub (poleret knap)
          Container(
            width: size * 0.12,
            height: size * 0.12,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                colors: [Color(0xD9000000), Color(0xB3000000)],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
              border: Border.all(color: Colors.white24, width: 3),
            ),
          ),
          // Pointer i toppen
          Positioned(
            top: 6,
            child: _Pointer(
              color: Colors.white,
              shadow: cs.primary.withOpacity(0.35),
              stroke: cs.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Lysende ring som en blød swept highlight, der kører rundt langs kanten.
/// Tegner en kort bue med gradvis fade i enderne. Rotationen = progress*revolutions*2π.
class _HighlightRingPainter extends CustomPainter {
  final double progress; // 0..1
  final Color color;

  _HighlightRingPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final center = size.center(Offset.zero);
    // Match med hjulets indre ring-kant (radius - 12 i wheel painter)
    final radius = size.width / 2 - 12;

    // Hvor mange omgange på én animation: 2 runder giver “premium” feel.
    const revolutions = 2.0;

    // Start vinkel (0 peger opad)
    final startAngle = -pi / 2 + (progress * revolutions * 2 * pi);

    // Hvor bred bue-lysningen er (i radianer). 30–40° fungerer flot.
    const sweepSpan = pi / 5; // 36°

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Opbyg en sweep-gradient der kun dækker et lille interval,
    // med fade i enderne. Vi udnytter, at første/sidste farve er transparente
    // så vi undgår seams.
    final Shader shader = SweepGradient(
      startAngle: startAngle,
      endAngle: startAngle + sweepSpan,
      colors: [
        Colors.transparent,
        color.withOpacity(0.85),
        Colors.white.withOpacity(0.70),
        color.withOpacity(0.30),
        Colors.transparent,
      ],
      stops: const [0.00, 0.35, 0.55, 0.80, 1.00],
    ).createShader(rect);

    // Overordnet opacitet der falder ud mod slutningen af animationen
    final double globalAlpha = Curves.easeOut.transform(1.0 - progress);

    // Primær lys-bue
    final paint = Paint()
      ..shader = shader
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round
      ..blendMode = BlendMode.plus
      ..colorFilter = ColorFilter.mode(
        Colors.white.withOpacity(0.85 * globalAlpha),
        BlendMode.modulate,
      );
    canvas.drawArc(rect, -pi, 2 * pi, false, paint); // hele cirklen m. shader

    // Ekstra subtil ydre glød
    final glowPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round
      ..color = color.withOpacity(0.10 * globalAlpha)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawCircle(center, radius, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _HighlightRingPainter old) =>
      old.progress != progress || old.color != color;
}

class _Pointer extends StatelessWidget {
  final Color color;
  final Color shadow;
  final Color stroke;
  const _Pointer(
      {required this.color, required this.shadow, required this.stroke});

  @override
  Widget build(BuildContext context) {
    return Transform.translate(
      offset: const Offset(0, -1),
      child: CustomPaint(
        size: const Size(26, 16),
        painter: _PointerPainter(color: color, shadow: shadow, stroke: stroke),
      ),
    );
  }
}

class _PointerPainter extends CustomPainter {
  final Color color;
  final Color shadow;
  final Color stroke;
  const _PointerPainter(
      {required this.color, required this.shadow, required this.stroke});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    // skygge
    final shadowPaint = Paint()
      ..color = shadow
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawPath(path.shift(const Offset(0, 1.2)), shadowPaint);

    // fyld + outline
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = stroke.withOpacity(0.9),
    );
  }

  @override
  bool shouldRepaint(covariant _PointerPainter old) =>
      old.color != color || old.shadow != shadow || old.stroke != stroke;
}

class _WheelPainter extends CustomPainter {
  final List<String> items;
  final double angle;
  final Color primary;
  final Color onSurface;
  final Color surface;

  _WheelPainter({
    required this.items,
    required this.angle,
    required this.primary,
    required this.onSurface,
    required this.surface,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;

    // Yderrim (metal)
    final rimOuter = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..shader = const SweepGradient(
        colors: [Color(0xE6FFFFFF), Color(0x8CFFFFFF), Color(0xE6FFFFFF)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius - 2, rimOuter);

    // Indre ring
    canvas.drawCircle(
      center,
      radius - 9,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = primary.withOpacity(0.50),
    );

    final innerRadius = radius - 12;

    // 0) Base radial blå
    final Shader baseShader = RadialGradient(
      colors: [primary.withOpacity(0.08), primary.withOpacity(0.13)],
    ).createShader(Rect.fromCircle(center: center, radius: innerRadius));
    canvas.drawCircle(center, innerRadius, Paint()..shader = baseShader);

    if (items.isEmpty) return;

    // 1) Global sweep-gradient (samme første/sidste farve => ingen seam)
    // Rotér gradienten med vinkel, så highlight følger rotationen
    final Shader globalSweep = SweepGradient(
      transform: GradientRotation(angle),
      colors: [
        Colors.white.withOpacity(0.06), // 0.0
        Colors.transparent, // 0.25
        Colors.white.withOpacity(0.10), // 0.50 (lysest)
        Colors.transparent, // 0.75
        Colors.white.withOpacity(0.06), // 1.0 (samme som 0.0)
      ],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: innerRadius));
    canvas.drawCircle(center, innerRadius, Paint()..shader = globalSweep);

    // 2) Per‑wedge overlay (alternerende lys/mørk)
    final slice = 2 * pi / items.length;
    for (int i = 0; i < items.length; i++) {
      final start = -pi / 2 + angle + i * slice;

      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..arcTo(
          Rect.fromCircle(center: center, radius: innerRadius),
          start,
          slice,
          false,
        )
        ..close();

      final overlay = Paint()
        ..style = PaintingStyle.fill
        ..color = i.isEven
            ? Colors.white.withOpacity(0.06) // lys overlay
            : Colors.black.withOpacity(0.06); // mørk overlay
      canvas.drawPath(path, overlay);
    }

    // 3) Indre blød skygge mod kanter
    final Shader innerShadow = RadialGradient(
      colors: [Colors.black.withOpacity(0.12), Colors.transparent],
      stops: const [0.0, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: innerRadius - 8));
    canvas.drawCircle(center, innerRadius - 4, Paint()..shader = innerShadow);

    // 4) Separatorer: én pass (radiale linjer)
    final sep = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = Colors.white.withOpacity(0.22);
    for (int i = 1; i < items.length; i++) {
      final a = -pi / 2 + angle + i * slice;
      final p1 = Offset(
        center.dx + cos(a) * (innerRadius - 1),
        center.dy + sin(a) * (innerRadius - 1),
      );
      final p2 = Offset(
        center.dx + cos(a) * 8, // lille hul rundt om centerknappen
        center.dy + sin(a) * 8,
      );
      canvas.drawLine(p1, p2, sep);
    }

    // 5) Labels (vandret, centreret i wedge)
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    for (int i = 0; i < items.length; i++) {
      final start = -pi / 2 + angle + i * slice;
      final mid = start + slice / 2;

      textPainter.text = TextSpan(
        text: items[i],
        style: TextStyle(
          fontSize: _fitFontSize(items[i], radius),
          color: onSurface.withOpacity(0.95),
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      );
      textPainter.layout(maxWidth: radius * 0.95);

      final textCenter = Offset(
        center.dx + cos(mid) * (radius * 0.58) - textPainter.width / 2,
        center.dy + sin(mid) * (radius * 0.58) - textPainter.height / 2,
      );
      textPainter.paint(canvas, textCenter);
    }
  }

  double _fitFontSize(String s, double radius) {
    if (s.length <= 10) return max(16, radius * 0.082);
    if (s.length <= 18) return max(14, radius * 0.070);
    return max(12, radius * 0.060);
  }

  @override
  bool shouldRepaint(covariant _WheelPainter old) =>
      old.items != items ||
      old.angle != angle ||
      old.primary != primary ||
      old.onSurface != onSurface ||
      old.surface != surface;
}
