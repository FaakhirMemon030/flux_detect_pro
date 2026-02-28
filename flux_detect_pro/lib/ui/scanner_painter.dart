import 'package:flutter/material.dart';

class ScannerPainter extends CustomPainter {
  final List<Offset> points;
  final List<double> intensities;

  ScannerPainter({required this.points, required this.intensities});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    for (int i = 0; i < points.length; i++) {
      final intensity = intensities[i];
      final color = _getColorForIntensity(intensity);
      
      final paint = Paint()
        ..color = color.withOpacity(0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 20)
        ..style = PaintingStyle.fill;

      canvas.drawCircle(points[i], 40 + (intensity / 2), paint);
    }
    
    // Draw current scanner indicator
    final activePaint = Paint()
      ..color = Colors.white.withOpacity(0.8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    
    canvas.drawCircle(points.last, 30, activePaint);
  }

  Color _getColorForIntensity(double intensity) {
    if (intensity > 120) return Colors.redAccent; // Danger/Live Wire
    if (intensity > 70) return Colors.orangeAccent; // Neutral/Metal
    return Colors.blueAccent; // Data/Background
  }

  @override
  bool shouldRepaint(covariant ScannerPainter oldDelegate) => true;
}
