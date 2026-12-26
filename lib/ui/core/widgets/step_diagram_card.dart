import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StepDiagramCard extends StatelessWidget {
  const StepDiagramCard({
    super.key,
    required this.stepNumber,
    required this.title,
    required this.description,
    required this.diagramCaption,
  });

  final int stepNumber;
  final String title;
  final String description;
  final String diagramCaption;

  @override
  Widget build(BuildContext context) {
    final kind = _detectDiagramKind(
      '$title $description $diagramCaption'.toLowerCase(),
    );
    final visual = _visualSpec(kind);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.primaryGreen, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: AppColors.primaryGreen,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$stepNumber',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // High-contrast offline visual schematic card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: visual.bgColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: visual.accentColor, width: 1.8),
            ),
            child: Row(
              children: [
                Semantics(
                  image: true,
                  label: diagramCaption.isNotEmpty
                      ? 'Chizma: $diagramCaption'
                      : visual.badge,
                  child: Container(
                    width: 88,
                    height: 88,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: visual.accentColor, width: 1.8),
                    ),
                    child: CustomPaint(
                      painter: _AgronomSchematicPainter(
                        kind: kind,
                        accent: visual.accentColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: visual.accentColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          visual.badge,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        diagramCaption.isNotEmpty
                            ? diagramCaption
                            : visual.badge,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w500,
              color: AppColors.textPrimary,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  _DiagramKind _detectDiagramKind(String text) {
    if (text.contains('45') ||
        text.contains('kes') ||
        text.contains('sekator') ||
        text.contains('arral')) {
      return _DiagramKind.pruning45;
    }
    if (text.contains('payvand') ||
        text.contains('chuqur') ||
        text.contains('60x60') ||
        text.contains('ekish')) {
      return _DiagramKind.plantingPit;
    }
    if (text.contains('suv') || text.contains('yaxob') || text.contains('litr')) {
      return _DiagramKind.watering;
    }
    if (text.contains('dori') ||
        text.contains('purk') ||
        text.contains('bordo') ||
        text.contains('taqiq') ||
        text.contains('asalari')) {
      return _DiagramKind.protection;
    }
    if (text.contains('tirgak') || text.contains("bog'la")) {
      return _DiagramKind.staking;
    }
    return _DiagramKind.harvest;
  }

  _DiagramVisualSpec _visualSpec(_DiagramKind kind) {
    switch (kind) {
      case _DiagramKind.pruning45:
        return const _DiagramVisualSpec(
          badge: "45° TO'G'RI KESISH",
          bgColor: Color(0xFFE8F5E9),
          accentColor: Color(0xFF14532D),
        );
      case _DiagramKind.plantingPit:
        return const _DiagramVisualSpec(
          badge: '60×60 SM • PAYVAND +5-10 SM',
          bgColor: Color(0xFFECFDF5),
          accentColor: Color(0xFF065F46),
        );
      case _DiagramKind.watering:
        return const _DiagramVisualSpec(
          badge: "SUG'ORISH CHIZMASI",
          bgColor: Color(0xFFE0F2FE),
          accentColor: Color(0xFF0369A1),
        );
      case _DiagramKind.protection:
        return const _DiagramVisualSpec(
          badge: 'XAVFSIZ HIMOYA',
          bgColor: Color(0xFFFEE2E2),
          accentColor: Color(0xFF991B1B),
        );
      case _DiagramKind.staking:
        return const _DiagramVisualSpec(
          badge: '8-SHAKLIDA TIRGAK',
          bgColor: Color(0xFFFEF3C7),
          accentColor: Color(0xFF92400E),
        );
      case _DiagramKind.harvest:
        return const _DiagramVisualSpec(
          badge: 'MO\'L HOSIL SXEMASI',
          bgColor: Color(0xFFFFF7ED),
          accentColor: Color(0xFFC2410C),
        );
    }
  }
}

enum _DiagramKind {
  pruning45,
  plantingPit,
  watering,
  protection,
  staking,
  harvest,
}

class _DiagramVisualSpec {
  const _DiagramVisualSpec({
    required this.badge,
    required this.bgColor,
    required this.accentColor,
  });

  final String badge;
  final Color bgColor;
  final Color accentColor;
}

class _AgronomSchematicPainter extends CustomPainter {
  const _AgronomSchematicPainter({required this.kind, required this.accent});

  final _DiagramKind kind;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = accent
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    switch (kind) {
      case _DiagramKind.pruning45:
        // Branch stem
        canvas.drawLine(Offset(w * 0.42, h * 0.88), Offset(w * 0.42, h * 0.30), stroke..strokeWidth = 5);
        // Outer bud
        final budPaint = Paint()..color = const Color(0xFF15803D);
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.56, h * 0.46), width: 14, height: 10),
          budPaint,
        );
        // 45-degree red cut line above bud
        final cutPaint = Paint()
          ..color = const Color(0xFFDC2626)
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(w * 0.24, h * 0.38), Offset(w * 0.62, h * 0.20), cutPaint);
        // 45° angle arc
        canvas.drawArc(
          Rect.fromCircle(center: Offset(w * 0.42, h * 0.30), radius: 14),
          -math.pi / 2,
          math.pi / 4,
          false,
          Paint()
            ..color = const Color(0xFFDC2626)
            ..strokeWidth = 2
            ..style = PaintingStyle.stroke,
        );
        break;

      case _DiagramKind.plantingPit:
        // Ground line
        final soilPaint = Paint()
          ..color = const Color(0xFF78350F)
          ..strokeWidth = 3;
        canvas.drawLine(Offset(w * 0.08, h * 0.52), Offset(w * 0.92, h * 0.52), soilPaint);
        // 60x60 pit rectangle
        canvas.drawRect(
          Rect.fromLTRB(w * 0.22, h * 0.52, w * 0.78, h * 0.88),
          Paint()
            ..color = const Color(0xFF78350F)
            ..strokeWidth = 2.4
            ..style = PaintingStyle.stroke,
        );
        // Sapling trunk + roots
        canvas.drawLine(Offset(w * 0.50, h * 0.14), Offset(w * 0.50, h * 0.72), stroke..strokeWidth = 4);
        canvas.drawLine(Offset(w * 0.50, h * 0.70), Offset(w * 0.34, h * 0.82), stroke..strokeWidth = 2.5);
        canvas.drawLine(Offset(w * 0.50, h * 0.70), Offset(w * 0.66, h * 0.82), stroke..strokeWidth = 2.5);
        // Graft union marker 5-10 cm above soil
        canvas.drawCircle(
          Offset(w * 0.50, h * 0.40),
          5.5,
          Paint()..color = const Color(0xFFDC2626),
        );
        break;

      case _DiagramKind.watering:
        // Tree trunk
        canvas.drawLine(Offset(w * 0.50, h * 0.22), Offset(w * 0.50, h * 0.70), Paint()
          ..color = const Color(0xFF78350F)
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round);
        // Water ring around trunk (30 cm away)
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.50, h * 0.72), width: w * 0.72, height: h * 0.24),
          Paint()
            ..color = const Color(0xFF0284C7)
            ..strokeWidth = 3.5
            ..style = PaintingStyle.stroke,
        );
        // Water droplets
        final dropPaint = Paint()..color = const Color(0xFF0284C7);
        canvas.drawCircle(Offset(w * 0.26, h * 0.36), 5, dropPaint);
        canvas.drawCircle(Offset(w * 0.74, h * 0.36), 5, dropPaint);
        canvas.drawCircle(Offset(w * 0.22, h * 0.52), 4, dropPaint);
        canvas.drawCircle(Offset(w * 0.78, h * 0.52), 4, dropPaint);
        break;

      case _DiagramKind.protection:
        // Shield icon
        final path = Path()
          ..moveTo(w * 0.50, h * 0.14)
          ..lineTo(w * 0.80, h * 0.26)
          ..lineTo(w * 0.76, h * 0.60)
          ..quadraticBezierTo(w * 0.50, h * 0.86, w * 0.50, h * 0.86)
          ..quadraticBezierTo(w * 0.50, h * 0.86, w * 0.24, h * 0.60)
          ..lineTo(w * 0.20, h * 0.26)
          ..close();
        canvas.drawPath(path, stroke..strokeWidth = 3.4);
        // Checkmark inside shield
        canvas.drawLine(Offset(w * 0.37, h * 0.50), Offset(w * 0.47, h * 0.60), stroke..strokeWidth = 3.6);
        canvas.drawLine(Offset(w * 0.47, h * 0.60), Offset(w * 0.65, h * 0.38), stroke..strokeWidth = 3.6);
        break;

      case _DiagramKind.staking:
        // Sapling & wooden stake
        canvas.drawLine(Offset(w * 0.36, h * 0.16), Offset(w * 0.36, h * 0.84), Paint()
          ..color = const Color(0xFF14532D)
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round);
        canvas.drawLine(Offset(w * 0.64, h * 0.20), Offset(w * 0.64, h * 0.84), Paint()
          ..color = const Color(0xFF92400E)
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round);
        // Figure-8 tie
        final tie = Paint()
          ..color = const Color(0xFFD97706)
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke;
        canvas.drawOval(Rect.fromLTRB(w * 0.28, h * 0.44, w * 0.52, h * 0.56), tie);
        canvas.drawOval(Rect.fromLTRB(w * 0.48, h * 0.44, w * 0.72, h * 0.56), tie);
        break;

      case _DiagramKind.harvest:
        // Branch with well-spaced fruits (10-15 cm)
        canvas.drawLine(Offset(w * 0.12, h * 0.34), Offset(w * 0.88, h * 0.34), Paint()
          ..color = const Color(0xFF78350F)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round);
        final fruitPaint = Paint()..color = const Color(0xFFEA580C);
        canvas.drawCircle(Offset(w * 0.30, h * 0.60), 12, fruitPaint);
        canvas.drawCircle(Offset(w * 0.70, h * 0.60), 12, fruitPaint);
        // Spacing arrow between fruits
        canvas.drawLine(Offset(w * 0.43, h * 0.60), Offset(w * 0.57, h * 0.60), stroke..strokeWidth = 2.5);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _AgronomSchematicPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.accent != accent;
}
