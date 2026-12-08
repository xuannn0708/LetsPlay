import 'package:flutter/material.dart';

class LoginBackground extends StatelessWidget {
  const LoginBackground({super.key, this.isDark = false});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(painter: _LoginBackgroundPainter(isDark: isDark)),
    );
  }
}

class _LoginBackgroundPainter extends CustomPainter {
  const _LoginBackgroundPainter({this.isDark = false});

  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..color = isDark ? const Color(0xFF111019) : const Color(0xFFFFFFFF),
    );

    final accent = Paint()
      ..color = (isDark ? const Color(0xFF382750) : const Color(0xFFE9E0FF))
          .withValues(alpha: isDark ? 0.58 : 0.72);
    canvas.drawCircle(
      Offset(size.width * 0.98, size.height * 0.31),
      size.width * 0.48,
      accent,
    );
    final lower = Paint()
      ..color = (isDark ? const Color(0xFF202B43) : const Color(0xFFDCEBFF))
          .withValues(alpha: isDark ? 0.62 : 0.78);
    canvas.drawCircle(
      Offset(size.width * 0.1, size.height * 0.98),
      size.width * 0.62,
      lower,
    );
    if (!isDark) {
      final upperLeft = Paint()
        ..color = const Color(0xFFE7DEFF).withValues(alpha: 0.82);
      canvas.drawCircle(
        Offset(-size.width * 0.1, size.height * 0.06),
        size.width * 0.34,
        upperLeft,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
