import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// Custom Nepal-inspired Trophy & Mountain Esports Logo.
class TnLogo extends StatelessWidget {
  final double size;
  final bool showText;

  const TnLogo({super.key, this.size = 44, this.showText = true});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.28),
            gradient: const LinearGradient(
              colors: [Color(0xFF281038), Color(0xFF141826)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: AppColors.gold.withOpacity(0.6), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.neonRed.withOpacity(0.35),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: CustomPaint(
            painter: _TnEmblemPainter(),
          ),
        ),
        if (showText) ...[
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => AppColors.goldGradient.createShader(bounds),
                child: Text(
                  'TOURNAMENT',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                        height: 1.0,
                      ),
                ),
              ),
              Row(
                children: [
                  Text(
                    'NEPAL',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.neonRed,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                          height: 1.1,
                        ),
                  ),
                  const SizedBox(width: 4),
                  // Subtle Nepal double-triangle flag motif
                  CustomPaint(
                    size: const Size(11, 13),
                    painter: _NepalFlagPainter(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TnEmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Himalayan mountain silhouette at bottom
    final mountainPaint = Paint()
      ..color = AppColors.neonRed.withOpacity(0.85)
      ..style = PaintingStyle.fill;
    final mPath = Path()
      ..moveTo(w * 0.14, h * 0.78)
      ..lineTo(w * 0.36, h * 0.45)
      ..lineTo(w * 0.50, h * 0.62)
      ..lineTo(w * 0.66, h * 0.38)
      ..lineTo(w * 0.86, h * 0.78)
      ..close();
    canvas.drawPath(mPath, mountainPaint);

    // Gold Trophy cup overlay
    final trophyPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFE066), Color(0xFFFFA000)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h))
      ..style = PaintingStyle.fill;

    final cup = Path()
      ..moveTo(w * 0.30, h * 0.22)
      ..lineTo(w * 0.70, h * 0.22)
      ..lineTo(w * 0.63, h * 0.52)
      ..quadraticBezierTo(w * 0.50, h * 0.62, w * 0.37, h * 0.52)
      ..close();
    canvas.drawPath(cup, trophyPaint);

    // Trophy stem & base
    canvas.drawRect(
      Rect.fromLTWH(w * 0.46, h * 0.56, w * 0.08, h * 0.15),
      trophyPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.34, h * 0.70, w * 0.32, h * 0.08),
        const Radius.circular(3),
      ),
      trophyPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NepalFlagPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = AppColors.neonRed;
    final border = Paint()
      ..color = const Color(0xFF1D4ED8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height * 0.45)
      ..lineTo(size.width * 0.35, size.height * 0.45)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, fill);
    canvas.drawPath(path, border);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
