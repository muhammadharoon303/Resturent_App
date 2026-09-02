import 'package:flutter/material.dart';
import '../theme.dart';

class InteractiveMapWidget extends StatefulWidget {
  final double riderLat;
  final double riderLng;
  final String statusText;
  final String estTimeText;

  const InteractiveMapWidget({
    super.key,
    required this.riderLat,
    required this.riderLng,
    required this.statusText,
    required this.estTimeText,
  });

  @override
  State<InteractiveMapWidget> createState() => _InteractiveMapWidgetState();
}

class _InteractiveMapWidgetState extends State<InteractiveMapWidget> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Calculate progress fraction based on rider latitude relative to fixed points
    const restLat = 31.5250;
    const destLat = 31.5204;

    final diffTotal = (destLat - restLat).abs();
    final currentDiff = (widget.riderLat - restLat).abs();
    final progress = diffTotal == 0 ? 0.0 : (currentDiff / diffTotal).clamp(0.0, 1.0);

    return Container(
      height: 240,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFE8ECEF),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, _) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: _CityMapPainter(
                    progress: progress,
                    pulseValue: _pulseController.value,
                  ),
                );
              },
            ),
            // Floating Status Banner Overlay
            Positioned(
              top: 14,
              left: 14,
              right: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryPinkLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.two_wheeler, color: AppColors.primaryPink, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.statusText,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            'ETA: ${widget.estTimeText}',
                            style: const TextStyle(color: AppColors.accentTeal, fontWeight: FontWeight.w600, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.accentTeal,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.circle, color: Colors.white, size: 8),
                          SizedBox(width: 4),
                          Text(
                            'LIVE GPS',
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CityMapPainter extends CustomPainter {
  final double progress;
  final double pulseValue;

  _CityMapPainter({required this.progress, required this.pulseValue});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Map Background Blocks
    final bgPaint = Paint()..color = const Color(0xFFE5E9EC);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final greenBlockPaint = Paint()..color = const Color(0xFFD4E6D5);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(20, 30, 80, 60), const Radius.circular(8)), greenBlockPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(size.width - 110, 140, 90, 70), const Radius.circular(8)), greenBlockPaint);

    final waterPaint = Paint()..color = const Color(0xFFC7E0F4);
    final waterPath = Path()
      ..moveTo(0, size.height * 0.8)
      ..cubicTo(size.width * 0.3, size.height * 0.75, size.width * 0.6, size.height * 0.9, size.width, size.height * 0.85)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(waterPath, waterPaint);

    // 2. Draw Road Network
    final roadPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final mainRoad = Path()
      ..moveTo(30, size.height * 0.4)
      ..lineTo(size.width * 0.4, size.height * 0.4)
      ..lineTo(size.width * 0.7, size.height * 0.7)
      ..lineTo(size.width - 30, size.height * 0.7);

    canvas.drawPath(mainRoad, roadPaint);

    final crossRoad = Path()
      ..moveTo(size.width * 0.4, 0)
      ..lineTo(size.width * 0.4, size.height);
    canvas.drawPath(crossRoad, roadPaint);

    // 3. Delivery Route (Restaurant -> Customer)
    final restPoint = Offset(40, size.height * 0.4);
    final destPoint = Offset(size.width - 50, size.height * 0.7);

    final routePath = Path()
      ..moveTo(restPoint.dx, restPoint.dy)
      ..lineTo(size.width * 0.4, size.height * 0.4)
      ..lineTo(size.width * 0.7, size.height * 0.7)
      ..lineTo(destPoint.dx, destPoint.dy);

    final routePaint = Paint()
      ..color = AppColors.primaryPink.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(routePath, routePaint);

    // Active progress route highlight
    final metrics = routePath.computeMetrics().first;
    final extractPath = metrics.extractPath(0, metrics.length * progress);
    final activeRoutePaint = Paint()
      ..color = AppColors.primaryPink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(extractPath, activeRoutePaint);

    // 4. Draw Restaurant Pin
    final restPaint = Paint()..color = const Color(0xFF1F2937);
    canvas.drawCircle(restPoint, 12, restPaint);
    _drawIconText(canvas, restPoint, Icons.restaurant, Colors.white, 14);

    // 5. Draw Customer Destination Pin
    final destPaint = Paint()..color = AppColors.accentTeal;
    canvas.drawCircle(destPoint, 14, destPaint);
    // Pulsing outer ring around destination
    final pulsePaint = Paint()
      ..color = AppColors.accentTeal.withValues(alpha: (1.0 - pulseValue).clamp(0.0, 1.0))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(destPoint, 14 + (pulseValue * 12), pulsePaint);
    _drawIconText(canvas, destPoint, Icons.home, Colors.white, 16);

    // 6. Draw Rider Position Pin along path
    final tangent = metrics.getTangentForOffset(metrics.length * progress);
    final riderPos = tangent?.position ?? restPoint;

    // Pulse behind rider
    final riderPulse = Paint()
      ..color = AppColors.primaryPink.withValues(alpha: (1.0 - pulseValue).clamp(0.0, 1.0))
      ..style = PaintingStyle.fill;
    canvas.drawCircle(riderPos, 16 + (pulseValue * 10), riderPulse);

    final riderCircle = Paint()..color = AppColors.primaryPink;
    canvas.drawCircle(riderPos, 16, riderCircle);
    final riderBorder = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    canvas.drawCircle(riderPos, 16, riderBorder);

    _drawIconText(canvas, riderPos, Icons.two_wheeler, Colors.white, 18);
  }

  void _drawIconText(Canvas canvas, Offset center, IconData icon, Color color, double size) {
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontSize: size,
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        color: color,
      ),
    );
    textPainter.layout();
    textPainter.paint(canvas, center - Offset(textPainter.width / 2, textPainter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _CityMapPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.pulseValue != pulseValue;
  }
}
