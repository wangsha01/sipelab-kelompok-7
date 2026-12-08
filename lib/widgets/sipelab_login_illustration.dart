import 'package:flutter/material.dart';
import '../theme/sipelab_theme.dart';

class SipelabLoginIllustration extends StatelessWidget {
  final double height;

  const SipelabLoginIllustration({
    super.key,
    this.height = 175,
  });

  @override
  Widget build(BuildContext context) {
    final isCompact = height < 210;

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.fromARGB(255, 9, 136, 143),
            Color.fromARGB(255, 9, 136, 143),
            Color.fromARGB(255, 9, 136, 143),
            Color.fromARGB(255, 9, 136, 143),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: SipelabPalette.primaryNavy.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _LabScenePainter(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.28),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.biotech_rounded,
                          size: 15,
                          color: Colors.white,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Kimia • Fisika • Biologi • Komputer',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Expanded(
                        child: Text(
                          'Sistem Peminjaman & Inventaris Peralatan Laboratorium Terpadu',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Color(0xFFE0F2FE),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: isCompact ? 116 : 168,
                        height: isCompact ? 54 : 74,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          'assets/images/login.png',
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.science_outlined,
                                color: SipelabPalette.primaryNavy,
                                size: 22,
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabScenePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final circlePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width * 0.88, size.height * 0.22),
      size.height * 0.42,
      circlePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.92),
      size.height * 0.35,
      circlePaint,
    );

    final dotPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..style = PaintingStyle.fill;

    const step = 18.0;
    for (double x = size.width * 0.56; x < size.width - 14; x += step) {
      for (double y = 18; y < size.height - 14; y += step) {
        canvas.drawCircle(Offset(x, y), 1.5, dotPaint);
      }
    }

    final flaskStroke = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final liquidPaint = Paint()
      ..color = const Color(0xFF7DD3FC).withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;

    final cx = size.width * 0.84;
    final topY = size.height * 0.14;
    final neckBottomY = size.height * 0.26;
    final baseY = size.height * 0.46;

    canvas.drawRect(
      Rect.fromLTRB(cx - 8, topY, cx + 8, neckBottomY),
      flaskStroke,
    );

    final flaskPath = Path()
      ..moveTo(cx - 8, neckBottomY)
      ..lineTo(cx - 26, baseY)
      ..quadraticBezierTo(cx - 28, baseY + 5, cx - 22, baseY + 5)
      ..lineTo(cx + 22, baseY + 5)
      ..quadraticBezierTo(cx + 28, baseY + 5, cx + 26, baseY)
      ..lineTo(cx + 8, neckBottomY)
      ..close();

    final liquidY = size.height * 0.34;
    final liquidPath = Path()
      ..moveTo(cx - 14, liquidY)
      ..lineTo(cx - 25, baseY)
      ..quadraticBezierTo(cx - 27, baseY + 4, cx - 22, baseY + 4)
      ..lineTo(cx + 22, baseY + 4)
      ..quadraticBezierTo(cx + 27, baseY + 4, cx + 25, baseY)
      ..lineTo(cx + 14, liquidY)
      ..close();

    canvas.drawPath(liquidPath, liquidPaint);
    canvas.drawPath(flaskPath, flaskStroke);

    canvas.drawCircle(
      Offset(cx - 5, topY - 6),
      2.5,
      Paint()..color = const Color(0xFFBAE6FD).withValues(alpha: 0.85),
    );
    canvas.drawCircle(
      Offset(cx + 6, topY - 11),
      3.8,
      Paint()..color = const Color(0xFF7DD3FC).withValues(alpha: 0.75),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}