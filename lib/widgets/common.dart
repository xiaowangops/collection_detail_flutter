import 'package:flutter/material.dart';

import '../models/detail_models.dart';
import '../theme.dart';

/// 一行「标签：值」，点击值可编辑。
/// 排版与截图一致：值紧跟在标签后面（各行值的起始位置略有不同）。
class DetailInfoRow extends StatelessWidget {
  const DetailInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.type = ValueType.text,
    this.link = false,
    this.placeholder = '',
    this.onValueClick,
  });

  final String label;
  final String value;
  final ValueType type;
  final bool link;
  final String placeholder;
  final VoidCallback? onValueClick;

  @override
  Widget build(BuildContext context) {
    final isBlank = value.trim().isEmpty;
    final textColor = isBlank ? labelGray : valueBlack;

    Widget valueWidget;
    if (type == ValueType.longText) {
      valueWidget = Text(
        isBlank ? placeholder : value,
        style: TextStyle(fontSize: 15, height: 1.45, color: textColor),
      );
    } else {
      valueWidget = Text(
        isBlank ? (placeholder.isEmpty ? '—' : placeholder) : value,
        style: TextStyle(
          fontSize: 15,
          height: 1.45,
          color: isBlank ? labelGray : (link ? linkTeal : valueBlack),
          decoration: link && !isBlank ? TextDecoration.underline : null,
          decorationColor: linkTeal,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 15, height: 1.45, color: labelGray),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: InkWell(
              onTap: onValueClick,
              child: valueWidget,
            ),
          ),
        ],
      ),
    );
  }
}

/// 一行「标签：主值 ... 右侧链接值」。
/// 例如「收集人：祝文平                    18973509892」。
/// 两个值各自可点击编辑，右侧链接可点击拨号。
class DetailInfoRowDual extends StatelessWidget {
  const DetailInfoRowDual({
    super.key,
    required this.label,
    required this.value,
    required this.linkValue,
    required this.onValueClick,
    required this.onLinkClick,
  });

  final String label;
  final String value;
  final String linkValue;
  final VoidCallback onValueClick;
  final VoidCallback onLinkClick;

  @override
  Widget build(BuildContext context) {
    final isBlank = value.trim().isEmpty;
    final linkBlank = linkValue.trim().isEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 15, height: 1.45, color: labelGray),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: InkWell(
              onTap: onValueClick,
              child: Text(
                isBlank ? '—' : value,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  color: isBlank ? labelGray : valueBlack,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: onLinkClick,
            child: Text(
              linkBlank ? '—' : linkValue,
              style: TextStyle(
                fontSize: 15,
                height: 1.45,
                color: linkBlank ? labelGray : linkTeal,
                decoration: linkBlank ? null : TextDecoration.underline,
                decorationColor: linkTeal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 徽章样式
enum ChipStyle {
  /// 实心灰底方块（保 / 证）
  filled,

  /// 红框圆角胶囊（报12）
  red,

  /// 绿框圆角胶囊（收12）
  green
}

/// 顶部徽章：保证 / 报12 / 收12
class HeaderChip extends StatelessWidget {
  const HeaderChip({
    super.key,
    required this.text,
    required this.style,
    this.onTap,
  });

  final String text;
  final ChipStyle style;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    late Color borderColor;
    late Color textColor;
    late Color background;
    late double radius;
    switch (style) {
      case ChipStyle.filled:
        // 「保」「证」是分开的两个实心灰底方块
        borderColor = chipGray;
        textColor = Colors.white;
        background = chipGray;
        radius = 3;
        break;
      case ChipStyle.red:
        // 「报12」是红色椭圆边框
        borderColor = accentRed;
        textColor = accentRed;
        background = Colors.white;
        radius = 999;
        break;
      case ChipStyle.green:
        // 「收12」是绿色椭圆边框
        borderColor = accentGreen;
        textColor = accentGreen;
        background = Colors.white;
        radius = 999;
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: style == ChipStyle.filled ? 6 : 10,
          vertical: style == ChipStyle.filled ? 1 : 2,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: style == ChipStyle.filled ? 16 : 15,
            color: textColor,
            height: 1.15,
          ),
        ),
      ),
    );
  }
}

/// 可展开的分组标题栏
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    required this.expanded,
    required this.onTap,
  });

  final String title;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        color: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 16, color: valueBlack),
              ),
            ),
            SizedBox(
              width: 16,
              height: 10,
              child: CustomPaint(painter: _ArrowPainter(expanded)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.expanded);

  final bool expanded;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFBFBFBF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final path = Path();
    if (expanded) {
      // 展开时箭头朝上（∧）
      path.moveTo(0, size.height);
      path.lineTo(size.width / 2, 0);
      path.lineTo(size.width, size.height);
    } else {
      // 收起时箭头朝下（∨）
      path.moveTo(0, 0);
      path.lineTo(size.width / 2, size.height);
      path.lineTo(size.width, 0);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter oldDelegate) =>
      oldDelegate.expanded != expanded;
}

/// 细分隔线
class ThinDivider extends StatelessWidget {
  const ThinDivider({super.key, this.color = hairLineGray, this.height = 1});

  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(height: height, color: color);
  }
}
