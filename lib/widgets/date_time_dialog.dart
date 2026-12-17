import 'package:flutter/material.dart';

import '../theme.dart';
import 'edit_dialogs.dart';

/// 日期时间编辑弹窗：日期选择 + 时间选择
class DateTimeDialog extends StatefulWidget {
  const DateTimeDialog({
    super.key,
    required this.title,
    required this.initialValue,
    required this.onDismiss,
    required this.onConfirm,
  });

  final String title;
  final String initialValue;
  final VoidCallback onDismiss;
  final ValueChanged<String> onConfirm;

  @override
  State<DateTimeDialog> createState() => _DateTimeDialogState();
}

class _DateTimeDialogState extends State<DateTimeDialog> {
  late DateTimeParts _parts = parseDateTime(widget.initialValue);
  DateTime? _pickedDate;
  TimeOfDay? _pickedTime;

  String get _formatted {
    final p = _parts;
    String two(int v) => v.toString().padLeft(2, '0');
    return '${p.year}-${two(p.month)}-${two(p.day)} '
        '${two(p.hour)}:${two(p.minute)}:${two(p.second)}';
  }

  @override
  Widget build(BuildContext context) {
    final dateText = _pickedDate != null
        ? '${_pickedDate!.year}-${_pickedDate!.month.toString().padLeft(2, '0')}-'
            '${_pickedDate!.day.toString().padLeft(2, '0')}'
        : '${_parts.year}-${_parts.month.toString().padLeft(2, '0')}-'
            '${_parts.day.toString().padLeft(2, '0')}';
    final timeText = _pickedTime != null
        ? '${_pickedTime!.hour.toString().padLeft(2, '0')}:'
            '${_pickedTime!.minute.toString().padLeft(2, '0')}:'
            '${_parts.second.toString().padLeft(2, '0')}'
        : '${_parts.hour.toString().padLeft(2, '0')}:'
            '${_parts.minute.toString().padLeft(2, '0')}:'
            '${_parts.second.toString().padLeft(2, '0')}';

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(widget.title,
          style: const TextStyle(fontSize: 17, color: valueBlack)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('日期', style: TextStyle(fontSize: 13, color: labelGray)),
          const SizedBox(height: 4),
          _ReadOnlyField(text: dateText),
          const SizedBox(height: 10),
          const Text('时间', style: TextStyle(fontSize: 13, color: labelGray)),
          const SizedBox(height: 4),
          _ReadOnlyField(text: timeText),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: _pickDate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentRed,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: const Text('选择日期', style: TextStyle(fontSize: 14)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: _pickTime,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentRed,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: const Text('选择时间', style: TextStyle(fontSize: 14)),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: widget.onDismiss,
          child: const Text('取消',
              style: TextStyle(fontSize: 15, color: labelGray)),
        ),
        TextButton(
          onPressed: () => widget.onConfirm(_formatted),
          child: const Text('保存',
              style: TextStyle(fontSize: 15, color: accentRed)),
        ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final initial = DateTime(
      _parts.year, _parts.month, _parts.day, _parts.hour, _parts.minute);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2099),
      helpText: '选择日期',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked != null) {
      setState(() {
        _pickedDate = picked;
        _parts = DateTimeParts(picked.year, picked.month, picked.day,
            _parts.hour, _parts.minute, _parts.second);
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _parts.hour, minute: _parts.minute),
      helpText: '选择时间',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked != null) {
      setState(() {
        _pickedTime = picked;
        _parts = DateTimeParts(_parts.year, _parts.month, _parts.day,
            picked.hour, picked.minute, _parts.second);
      });
    }
  }
}

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFD5D5D5)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text,
          style: const TextStyle(fontSize: 15, color: valueBlack)),
    );
  }
}
