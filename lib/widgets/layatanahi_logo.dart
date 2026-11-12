import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Official Layatanahi brand logo vector widget.
///
/// Rendered using crisp, anti-aliased native Canvas paths directly matching
/// the brand vector (artboard_13.xml). Scales seamlessly to any size.
class LayatanahiLogo extends StatelessWidget {
  final double? width;
  final double? height;
  final double size;
  final Color? color;

  const LayatanahiLogo({
    super.key,
    this.width,
    this.height,
    this.size = 24.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? const Color(0xFF005F78);
    // Aspect ratio of original vector: 407.78 / 202.6 ≈ 2.0127
    const double aspectRatio = 407.78 / 202.6;
    final double targetWidth = width ?? (height != null ? height! * aspectRatio : size);
    final double targetHeight = height ?? (width != null ? width! / aspectRatio : size / aspectRatio);

    return SizedBox(
      width: targetWidth,
      height: targetHeight,
      child: CustomPaint(
        painter: _LayatanahiLogoPainter(color: effectiveColor),
      ),
    );
  }
}

class _LayatanahiLogoPainter extends CustomPainter {
  final Color color;
  static final Path _logoPath = _createPath();

  _LayatanahiLogoPainter({required this.color});

  static Path _createPath() {
    final path = Path();
    path.moveTo(317.23, 28.82);
    path.cubicTo(312.72, 25.46, 308.16, 22.16, 303.52, 19.04);
    path.cubicTo(320.93, 33.07, 337.38, 48.36, 352.55, 64.76);
    path.cubicTo(371.93, 86.31, 398.32, 118.54, 396.97, 148.78);
    path.cubicTo(396.24, 164.28, 385.75, 175.77, 371.85, 181.60);
    path.cubicTo(348.01, 191.60, 320.46, 185.38, 299.10, 172.01);
    path.cubicTo(284.73, 163.13, 272.23, 150.98, 261.79, 137.65);
    path.cubicTo(260.61, 136.09, 257.51, 132.03, 255.51, 129.43);
    path.cubicTo(276.30, 106.35, 293.17, 79.45, 305.30, 52.56);
    path.cubicTo(286.96, 74.86, 267.09, 96.94, 244.83, 115.79);
    path.cubicTo(233.72, 101.92, 222.07, 88.47, 209.69, 75.64);
    path.cubicTo(179.33, 44.60, 142.34, 13.15, 99.10, 2.70);
    path.cubicTo(67.45, -4.90, 34.71, 3.27, 15.42, 30.82);
    path.cubicTo(-12.24, 70.40, -0.59, 127.65, 33.67, 159.08);
    path.cubicTo(56.92, 180.53, 87.97, 193.77, 119.61, 195.04);
    path.cubicTo(165.81, 196.53, 206.66, 176.09, 239.62, 145.56);
    path.cubicTo(240.40, 146.48, 241.16, 147.40, 241.93, 148.32);
    path.cubicTo(255.28, 164.39, 271.04, 178.52, 289.52, 188.61);
    path.cubicTo(316.01, 203.21, 349.94, 208.39, 377.84, 194.37);
    path.cubicTo(391.97, 187.38, 403.95, 174.48, 406.88, 158.55);
    path.cubicTo(416.10, 109.99, 352.20, 55.32, 317.23, 28.83);
    path.close();
    path.moveTo(180.64, 155.66);
    path.cubicTo(147.75, 168.94, 111.08, 170.21, 79.67, 152.64);
    path.cubicTo(69.23, 146.87, 59.21, 139.71, 51.48, 130.55);
    path.cubicTo(41.01, 118.33, 34.40, 102.78, 33.15, 86.74);
    path.cubicTo(30.76, 56.87, 46.97, 30.12, 78.97, 30.51);
    path.cubicTo(131.31, 31.91, 188.42, 86.89, 226.43, 130.15);
    path.cubicTo(212.20, 140.34, 196.99, 149.07, 180.64, 155.65);
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final double scale = math.min(size.width / 407.78, size.height / 202.6);
    final double offsetX = (size.width - 407.78 * scale) / 2;
    final double offsetY = (size.height - 202.6 * scale) / 2;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    canvas.save();
    canvas.translate(offsetX, offsetY);
    canvas.scale(scale, scale);
    canvas.drawPath(_logoPath, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _LayatanahiLogoPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
