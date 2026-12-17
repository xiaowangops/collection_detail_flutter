import 'package:flutter/material.dart';

import '../theme.dart';
import 'local_image.dart';

/// 缩略图边长
const double thumbSize = 96;

/// 自绘「死畜照片」占位图
class PigPlaceholder extends StatelessWidget {
  const PigPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _PigPainter(), size: Size.infinite);
  }
}

class _PigPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFE8E2DC));
    canvas.drawRect(
      Rect.fromLTWH(0, h * 0.55, w, h * 0.45),
      Paint()..color = const Color(0xFFCFC6BC),
    );

    // 猪身体
    canvas.drawOval(
      Rect.fromLTWH(w * 0.12, h * 0.32, w * 0.62, h * 0.42),
      Paint()..color = const Color(0xFFE7C9C2),
    );
    // 猪头
    canvas.drawOval(
      Rect.fromLTWH(w * 0.58, h * 0.36, w * 0.3, h * 0.3),
      Paint()..color = const Color(0xFFEED2CC),
    );
    // 耳朵
    canvas.drawOval(
      Rect.fromLTWH(w * 0.66, h * 0.28, w * 0.14, h * 0.12),
      Paint()..color = const Color(0xFFDDB4AB),
    );
    // 眼睛
    canvas.drawCircle(
      Offset(w * 0.76, h * 0.46),
      w * 0.025,
      Paint()..color = const Color(0xFF4A4A4A),
    );
    // 鼻
    canvas.drawOval(
      Rect.fromLTWH(w * 0.78, h * 0.52, w * 0.09, h * 0.07),
      Paint()..color = const Color(0xFFD98E8E),
    );
    // 腿
    canvas.drawRect(
      Rect.fromLTWH(w * 0.2, h * 0.68, w * 0.07, h * 0.2),
      Paint()..color = const Color(0xFFD9B0A8),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.42, h * 0.68, w * 0.07, h * 0.2),
      Paint()..color = const Color(0xFFD9B0A8),
    );
    // 栏杆
    canvas.drawLine(
      Offset(w * 0.05, h * 0.22),
      Offset(w * 0.05, h * 0.55),
      Paint()
        ..color = const Color(0xFF8C8C8C)
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 自绘「签名」占位图
class SignaturePlaceholder extends StatelessWidget {
  const SignaturePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _SignPainter(), size: Size.infinite);
  }
}

class _SignPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);

    // 红色抬头信息（示意）
    var y = h * 0.08;
    for (var i = 0; i < 4; i++) {
      canvas.drawRect(
        Rect.fromLTWH(w * 0.04, y, w * (0.5 - i * 0.06), h * 0.035),
        Paint()..color = const Color(0xFFB33A3A).withValues(alpha: 0.75 - i * 0.12),
      );
      y += h * 0.06;
    }

    // 手写笔迹
    final path = Path()
      ..moveTo(w * 0.12, h * 0.68)
      ..cubicTo(w * 0.2, h * 0.4, w * 0.28, h * 0.9, w * 0.36, h * 0.55)
      ..cubicTo(w * 0.42, h * 0.35, w * 0.48, h * 0.8, w * 0.56, h * 0.6)
      ..cubicTo(w * 0.62, h * 0.45, w * 0.68, h * 0.75, w * 0.78, h * 0.5);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF1A1A1A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    // 底部红字
    canvas.drawRect(
      Rect.fromLTWH(w * 0.04, h * 0.9, w * 0.4, h * 0.04),
      Paint()..color = const Color(0xFFB33A3A).withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 照片缩略图：真实图片显示图片本身，builtin: 前缀显示自绘占位图
class PhotoThumb extends StatelessWidget {
  const PhotoThumb({
    super.key,
    required this.source,
    this.size = thumbSize,
    this.onTap,
  });

  final String source;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isBuiltin = source.startsWith('builtin:');

    Widget child;
    if (!isBuiltin) {
      child = LocalImage(
        source: source,
        fit: BoxFit.cover,
        width: size,
        height: size,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    } else if (source.contains('pig')) {
      child = const PigPlaceholder();
    } else if (source.contains('sign')) {
      child = const SignaturePlaceholder();
    } else {
      child = _fallback();
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: const Color(0xFFF0F1F2),
          border: Border.all(color: const Color(0xFFE2E3E5), width: 0.5),
        ),
        child: child,
      ),
    );
  }

  Widget _fallback() => Container(
        color: const Color(0xFFF0F1F2),
        alignment: Alignment.center,
        child: const Text('图片',
            style: TextStyle(fontSize: 12, color: labelGray)),
      );
}

/// 签名图片：宽度自适应，高度固定
class SignatureImage extends StatelessWidget {
  const SignatureImage({
    super.key,
    required this.source,
    this.onTap,
    this.height = 96,
  });

  final String source;
  final VoidCallback? onTap;
  final double height;

  @override
  Widget build(BuildContext context) {
    final isBuiltin = source.startsWith('builtin:');

    Widget child;
    if (!isBuiltin) {
      child = LocalImage(
        source: source,
        fit: BoxFit.contain,
        height: height,
        width: double.infinity,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    } else if (source.contains('sign')) {
      child = const SignaturePlaceholder();
    } else {
      child = _fallback();
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE6E7E9), width: 0.5),
        ),
        child: child,
      ),
    );
  }

  Widget _fallback() => Container(
        color: Colors.white,
        alignment: Alignment.center,
        child: const Text('签名',
            style: TextStyle(fontSize: 13, color: labelGray)),
      );
}
