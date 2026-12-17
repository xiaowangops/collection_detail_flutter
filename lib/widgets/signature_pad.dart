import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme.dart';

/// 一笔（一串点）
class StrokePoints {
  StrokePoints(this.points);

  List<Offset> points;
}

/// 手写签名板：采集笔迹，导出 PNG 字节
class SignaturePadDialog extends StatefulWidget {
  const SignaturePadDialog({
    super.key,
    required this.title,
    required this.onDismiss,
    required this.onConfirm,
  });

  final String title;
  final VoidCallback onDismiss;
  final ValueChanged<Uint8List> onConfirm;

  @override
  State<SignaturePadDialog> createState() => _SignaturePadDialogState();
}

class _SignaturePadDialogState extends State<SignaturePadDialog> {
  final List<StrokePoints> _strokes = [];
  StrokePoints? _current;

  Future<void> _save() async {
    final bytes = await strokesToPng(
      _strokes.map((s) => s.points).toList(),
    );
    if (bytes != null) widget.onConfirm(bytes);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(widget.title,
          style: const TextStyle(fontSize: 17, color: valueBlack)),
      content: SizedBox(
        width: double.infinity,
        height: 220,
        child: Column(
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: const Color(0xFFE0E2E5)),
                ),
                child: GestureDetector(
                  onPanStart: (details) {
                    setState(() {
                      final stroke = StrokePoints([details.localPosition]);
                      _strokes.add(stroke);
                      _current = stroke;
                    });
                  },
                  onPanUpdate: (details) {
                    setState(() {
                      _current?.points.add(details.localPosition);
                    });
                  },
                  onPanEnd: (_) => _current = null,
                  child: CustomPaint(
                    painter: _SignaturePainter(_strokes),
                    size: Size.infinite,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => setState(() => _strokes.clear()),
                child: const Text('清空',
                    style: TextStyle(fontSize: 15, color: labelGray)),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: widget.onDismiss,
          child: const Text('取消',
              style: TextStyle(fontSize: 15, color: labelGray)),
        ),
        TextButton(
          onPressed: _save,
          child: const Text('保存签名',
              style: TextStyle(fontSize: 15, color: accentRed)),
        ),
      ],
    );
  }
}

class _SignaturePainter extends CustomPainter {
  _SignaturePainter(this.strokes);

  final List<StrokePoints> strokes;

  @override
  void paint(Canvas canvas, Size size) {
    // 底部参考线
    final guide = Paint()
      ..color = const Color(0xFFDDDDDD)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, size.height - 24),
      Offset(size.width, size.height - 24),
      guide,
    );

    final paint = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final path = Path()..moveTo(stroke.points.first.dx, stroke.points.first.dy);
      for (var i = 1; i < stroke.points.length; i++) {
        path.lineTo(stroke.points[i].dx, stroke.points[i].dy);
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}

/// 把采集到的笔画导出为 PNG 字节
Future<Uint8List?> strokesToPng(List<List<Offset>> strokes) async {
  try {
    const width = 800;
    const height = 400;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 800, 400),
      Paint()..color = const Color(0xFFFFFFFF),
    );

    final paint = Paint()
      ..color = const Color(0xFF1A1A1A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final points in strokes) {
      if (points.isEmpty) continue;
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (var i = 1; i < points.length; i++) {
        path.lineTo(points[i].dx, points[i].dy);
      }
      canvas.drawPath(path, paint);
    }

    final picture = recorder.endRecording();
    final image = await picture.toImage(width, height);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data?.buffer.asUint8List();
  } catch (_) {
    return null;
  }
}
