import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/detail_models.dart';
import '../theme.dart';

/// 通用编辑弹窗：文本 / 数字 / 多行文本
class EditTextDialog extends StatefulWidget {
  const EditTextDialog({
    super.key,
    required this.title,
    required this.initialValue,
    required this.valueType,
    required this.onDismiss,
    required this.onConfirm,
  });

  final String title;
  final String initialValue;
  final ValueType valueType;
  final VoidCallback onDismiss;
  final ValueChanged<String> onConfirm;

  @override
  State<EditTextDialog> createState() => _EditTextDialogState();
}

class _EditTextDialogState extends State<EditTextDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final singleLine = widget.valueType != ValueType.longText;

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(widget.title,
          style: const TextStyle(fontSize: 17, color: valueBlack)),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320, maxHeight: 260),
        child: TextField(
          controller: _controller,
          autofocus: true,
          maxLines: singleLine ? 1 : 5,
          keyboardType: widget.valueType == ValueType.number
              ? TextInputType.number
              : TextInputType.text,
          inputFormatters: widget.valueType == ValueType.number
              ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))]
              : null,
          style: const TextStyle(fontSize: 15, color: valueBlack),
          decoration: const InputDecoration(
            isDense: true,
            contentPadding:
                EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFFD5D5D5)),
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: accentRed),
              borderRadius: BorderRadius.all(Radius.circular(4)),
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: widget.onDismiss,
          child: const Text('取消',
              style: TextStyle(fontSize: 15, color: labelGray)),
        ),
        TextButton(
          onPressed: () => widget.onConfirm(_controller.text.trim()),
          child: const Text('保存',
              style: TextStyle(fontSize: 15, color: accentRed)),
        ),
      ],
    );
  }
}

/// 日期时间解析结果
class DateTimeParts {
  const DateTimeParts(this.year, this.month, this.day, this.hour, this.minute,
      this.second);

  final int year;
  final int month;
  final int day;
  final int hour;
  final int minute;
  final int second;
}

/// 解析 "yyyy-MM-dd HH:mm:ss"，失败时返回今天
DateTimeParts parseDateTime(String text) {
  final now = DateTime.now();
  final fallback = DateTimeParts(now.year, now.month, now.day, now.hour,
      now.minute, now.second);
  if (text.trim().isEmpty) return fallback;

  final match = RegExp(
          r'(\d{4})-(\d{1,2})-(\d{1,2})(?:[ T](\d{1,2}):(\d{1,2})(?::(\d{1,2}))?)?')
      .firstMatch(text);
  if (match == null) return fallback;

  int pick(int index, int fallbackValue) =>
      index > 0 && match.group(index) != null
          ? int.tryParse(match.group(index)!) ?? fallbackValue
          : fallbackValue;

  return DateTimeParts(
    pick(1, fallback.year),
    pick(2, fallback.month),
    pick(3, fallback.day),
    pick(4, 0),
    pick(5, 0),
    pick(6, 0),
  );
}
