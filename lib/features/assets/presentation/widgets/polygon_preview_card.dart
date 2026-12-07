import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smart_drone_inspection/features/assets/domain/airspace_zones.dart';

class PolygonPreviewCard extends StatelessWidget {
  const PolygonPreviewCard({
    required this.points,
    this.isBlocked = false,
    super.key,
  });

  final List<GeoPointDto> points;
  final bool isBlocked;

  @override
  Widget build(BuildContext context) {
    if (points.length < 3) return const SizedBox.shrink();
    final metrics = computePolygonCentroidAndArea(points);
    final accent = isBlocked
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.4)),
        color: accent.withValues(alpha: 0.05),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            height: 64,
            child: CustomPaint(
              painter: _PolygonPainter(points: points, color: accent),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${points.length} vertices',
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(fontWeight: FontWeight.w700, color: accent),
                ),
                if (metrics != null)
                  Text(
                    '${metrics.areaSquareMeters.round()} m² · '
                    '${metrics.centroidLatitude.toStringAsFixed(5)}, '
                    '${metrics.centroidLongitude.toStringAsFixed(5)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PolygonPainter extends CustomPainter {
  _PolygonPainter({required this.points, required this.color});

  final List<GeoPointDto> points;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLon = points.first.longitude;
    var maxLon = points.first.longitude;
    for (final p in points) {
      minLat = math.min(minLat, p.latitude);
      maxLat = math.max(maxLat, p.latitude);
      minLon = math.min(minLon, p.longitude);
      maxLon = math.max(maxLon, p.longitude);
    }
    final latSpan = math.max(1e-6, maxLat - minLat);
    final lonSpan = math.max(1e-6, maxLon - minLon);
    final pad = 6.0;
    final drawW = size.width - pad * 2;
    final drawH = size.height - pad * 2;

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final p = points[i];
      final x = pad + ((p.longitude - minLon) / lonSpan) * drawW;
      final y = pad + (1.0 - (p.latitude - minLat) / latSpan) * drawH;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.22)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _PolygonPainter oldDelegate) =>
      oldDelegate.points != points || oldDelegate.color != color;
}
