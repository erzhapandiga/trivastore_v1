import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';

/// Paints the dark charcoal-to-black gradient with organic topographic contour lines.
class TopographicBackgroundPainter extends CustomPainter {
  const TopographicBackgroundPainter({this.lineOpacity = 0.08});

  final double lineOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.headerDarkStart, AppColors.headerDarkEnd],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    final contourPaint = Paint()
      ..color = Colors.white.withValues(alpha: lineOpacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15;

    // Draw layered organic topographic rings & wave contours
    final centers = [
      Offset(size.width * 0.22, size.height * 0.28),
      Offset(size.width * 0.84, size.height * 0.20),
      Offset(size.width * 0.56, size.height * 0.68),
    ];

    for (final center in centers) {
      for (int ring = 1; ring <= 6; ring++) {
        final rx = ring * (size.width * 0.11);
        final ry = ring * (size.height * 0.10);
        final path = Path();
        const steps = 36;
        for (int i = 0; i <= steps; i++) {
          final theta = (i / steps) * math.pi * 2;
          final wobble =
              1.0 + 0.14 * math.sin(theta * 3 + ring) + 0.08 * math.cos(theta * 2);
          final x = center.dx + math.cos(theta) * rx * wobble;
          final y = center.dy + math.sin(theta) * ry * wobble;
          if (i == 0) {
            path.moveTo(x, y);
          } else {
            path.lineTo(x, y);
          }
        }
        path.close();
        canvas.drawPath(path, contourPaint);
      }
    }

    // Sweeping ridge curves across the canvas
    for (int i = 0; i < 4; i++) {
      final yOffset = size.height * (0.18 + i * 0.2);
      final ridge = Path()
        ..moveTo(-20, yOffset)
        ..cubicTo(
          size.width * 0.30,
          yOffset - 36,
          size.width * 0.65,
          yOffset + 42,
          size.width + 20,
          yOffset - 12,
        );
      canvas.drawPath(ridge, contourPaint);
    }
  }

  @override
  bool shouldRepaint(covariant TopographicBackgroundPainter oldDelegate) =>
      oldDelegate.lineOpacity != lineOpacity;
}

/// Clips the curved bottom edge of a header for the S-wave transition.
class WaveHeaderClipper extends CustomClipper<Path> {
  const WaveHeaderClipper({this.waveDepth = 36});

  final double waveDepth;

  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - waveDepth * 0.9);
    path.cubicTo(
      size.width * 0.28,
      size.height - waveDepth * 1.9,
      size.width * 0.68,
      size.height + waveDepth * 0.55,
      size.width,
      size.height - waveDepth * 0.75,
    );
    path
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant WaveHeaderClipper oldClipper) =>
      oldClipper.waveDepth != waveDepth;
}

/// Paints the metallic silver-to-white curved ribbon underneath the dark wave.
class SilverWaveRibbonPainter extends CustomPainter {
  const SilverWaveRibbonPainter({this.waveDepth = 36});

  final double waveDepth;

  @override
  void paint(Canvas canvas, Size size) {
    final ribbonPath = Path()
      ..moveTo(0, size.height - waveDepth * 0.9 - 14)
      ..cubicTo(
        size.width * 0.28,
        size.height - waveDepth * 1.9 - 14,
        size.width * 0.68,
        size.height + waveDepth * 0.55 - 14,
        size.width,
        size.height - waveDepth * 0.75 - 14,
      )
      ..lineTo(size.width, size.height - waveDepth * 0.75 + 28)
      ..cubicTo(
        size.width * 0.68,
        size.height + waveDepth * 0.55 + 28,
        size.width * 0.28,
        size.height - waveDepth * 1.9 + 28,
        0,
        size.height - waveDepth * 0.9 + 28,
      )
      ..close();

    final rect = Offset.zero & size;
    final ribbonPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.silverDark,
          AppColors.silverMid,
          AppColors.silverLight,
          AppColors.background,
        ],
        stops: [0.0, 0.45, 0.8, 1.0],
      ).createShader(rect);

    canvas.drawPath(ribbonPath, ribbonPaint);
  }

  @override
  bool shouldRepaint(covariant SilverWaveRibbonPainter oldDelegate) =>
      oldDelegate.waveDepth != waveDepth;
}

/// Reusable dark topographic wave header used across Auth, Home, Catalog, Cart, and Account.
class TopographicWaveHeader extends StatelessWidget {
  const TopographicWaveHeader({
    super.key,
    required this.height,
    required this.child,
    this.waveDepth = 32,
    this.showSilverRibbon = true,
  });

  final double height;
  final Widget child;
  final double waveDepth;
  final bool showSilverRibbon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height + (showSilverRibbon ? 18 : 0),
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (showSilverRibbon)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: height + 18,
              child: CustomPaint(
                painter: SilverWaveRibbonPainter(waveDepth: waveDepth),
              ),
            ),
          ClipPath(
            clipper: WaveHeaderClipper(waveDepth: waveDepth),
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: CustomPaint(
                painter: const TopographicBackgroundPainter(),
                child: SafeArea(
                  bottom: false,
                  child: child,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Circular metallic-rimmed TRIVA STORE emblem from the Onboarding & Header mockups.
class TrivaEmblem extends StatelessWidget {
  const TrivaEmblem({super.key, this.size = 132, this.compact = false});

  final double size;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFFFFF),
            Color(0xFF9EA0A6),
            Color(0xFF3E3F44),
            Color(0xFFE0E1E5),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: EdgeInsets.all(compact ? 1.8 : 3.2),
      child: Container(
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: Alignment(-0.2, -0.3),
            radius: 0.95,
            colors: [Color(0xFF232326), Color(0xFF0A0A0B)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'T',
                  style: GoogleFonts.plusJakartaSans(
                    color: Colors.white,
                    fontSize: size * 0.31,
                    fontWeight: FontWeight.w900,
                    height: 0.95,
                  ),
                ),
                Container(
                  margin: EdgeInsets.only(left: size * 0.02),
                  padding: EdgeInsets.all(size * 0.028),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(size * 0.05),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.9),
                      width: compact ? 1.0 : 1.8,
                    ),
                    color: Colors.black,
                  ),
                  child: Icon(
                    Icons.phone_iphone_rounded,
                    color: Colors.white,
                    size: size * 0.16,
                  ),
                ),
              ],
            ),
            if (!compact) ...[
              SizedBox(height: size * 0.03),
              Text(
                'TRIVA',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontSize: size * 0.135,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                  height: 1.0,
                ),
              ),
              SizedBox(height: size * 0.015),
              Text(
                '— STORE —',
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white70,
                  fontSize: size * 0.058,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.8,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Compact brand lockup ("Emblem + TRIVASTORE") used in headers.
class TrivaBrandLockup extends StatelessWidget {
  const TrivaBrandLockup({super.key, this.fontSize = 18});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        TrivaEmblem(size: fontSize * 1.9, compact: true),
        const SizedBox(width: 8),
        Text(
          'TRIVASTORE',
          style: GoogleFonts.plusJakartaSans(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.8,
          ),
        ),
      ],
    );
  }
}
