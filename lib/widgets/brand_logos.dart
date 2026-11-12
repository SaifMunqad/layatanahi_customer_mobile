import 'package:flutter/material.dart';
export 'layatanahi_logo.dart';

/// Crisp vector painters for Google and Facebook logos.
class GoogleLogo extends StatelessWidget {
  final double size;

  const GoogleLogo({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GoogleLogoPainter(),
      ),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double strokeW = w * 0.22;
    final center = Offset(w / 2, h / 2);
    final radius = (w - strokeW) / 2;

    final paintRed = Paint()
      ..color = const Color(0xFFEA4335)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW;

    final paintYellow = Paint()
      ..color = const Color(0xFFFBBC05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW;

    final paintGreen = Paint()
      ..color = const Color(0xFF34A853)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW;

    final paintBlue = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeW;

    final rect = Rect.fromCircle(center: center, radius: radius);

    // Red arc (top)
    canvas.drawArc(rect, -2.356, 1.57, false, paintRed);
    // Yellow arc (left)
    canvas.drawArc(rect, 2.356, 1.57, false, paintYellow);
    // Green arc (bottom)
    canvas.drawArc(rect, 0.785, 1.57, false, paintGreen);
    // Blue arc (right)
    canvas.drawArc(rect, -0.785, 1.57, false, paintBlue);

    // Blue horizontal bar
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    final barRect = Rect.fromLTWH(
      w * 0.45,
      (h - strokeW) / 2,
      w * 0.55,
      strokeW,
    );
    canvas.drawRect(barRect, barPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Official Facebook Blue 'f' logo inside circle.
class FacebookLogo extends StatelessWidget {
  final double size;

  const FacebookLogo({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFF1877F2),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          'f',
          style: TextStyle(
            color: Colors.white,
            fontSize: size * 0.75,
            fontWeight: FontWeight.w900,
            fontFamily: 'sans-serif',
            height: 1.15,
          ),
        ),
      ),
    );
  }
}
