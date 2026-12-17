import 'package:flutter/material.dart';

import '../theme.dart';

/// 签名方式选择
class SignatureOptionsDialog extends StatelessWidget {
  const SignatureOptionsDialog({
    super.key,
    required this.onDismiss,
    required this.onPickFromGallery,
    required this.onHandwrite,
  });

  final VoidCallback onDismiss;
  final VoidCallback onPickFromGallery;
  final VoidCallback onHandwrite;

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text('添加签名',
          style: TextStyle(fontSize: 17, color: valueBlack)),
      children: [
        SimpleDialogOption(
          onPressed: onPickFromGallery,
          child: const Text('从相册选择图片',
              style: TextStyle(fontSize: 15, color: valueBlack)),
        ),
        SimpleDialogOption(
          onPressed: onHandwrite,
          child: const Text('手写签名',
              style: TextStyle(fontSize: 15, color: valueBlack)),
        ),
        SimpleDialogOption(
          onPressed: onDismiss,
          child: const Text('取消',
              style: TextStyle(fontSize: 15, color: labelGray)),
        ),
      ],
    );
  }
}

/// JSON 文本展示 / 输入
class JsonTextDialog extends StatefulWidget {
  const JsonTextDialog({
    super.key,
    required this.title,
    required this.text,
    required this.readOnly,
    required this.onDismiss,
    required this.onConfirm,
  });

  final String title;
  final String text;
  final bool readOnly;
  final VoidCallback onDismiss;
  final ValueChanged<String> onConfirm;

  @override
  State<JsonTextDialog> createState() => _JsonTextDialogState();
}

class _JsonTextDialogState extends State<JsonTextDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.text);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(widget.title,
          style: const TextStyle(fontSize: 17, color: valueBlack)),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340, maxHeight: 320),
        child: TextField(
          controller: _controller,
          readOnly: widget.readOnly,
          maxLines: null,
          expands: true,
          style: const TextStyle(
              fontSize: 12, color: valueBlack, fontFamily: 'monospace'),
          decoration: const InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.all(12),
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
        if (!widget.readOnly)
          TextButton(
            onPressed: widget.onDismiss,
            child: const Text('取消',
                style: TextStyle(fontSize: 15, color: labelGray)),
          ),
        TextButton(
          onPressed: () => widget.onConfirm(_controller.text),
          child: Text(widget.readOnly ? '关闭' : '导入',
              style: const TextStyle(fontSize: 15, color: accentRed)),
        ),
      ],
    );
  }
}

/// 通用确认弹窗
class ConfirmDialog extends StatelessWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.message,
    required this.onDismiss,
    required this.onConfirm,
  });

  final String title;
  final String message;
  final VoidCallback onDismiss;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(title, style: const TextStyle(fontSize: 17, color: valueBlack)),
      content: Text(message,
          style: const TextStyle(fontSize: 14, height: 1.4, color: valueBlack)),
      actions: [
        TextButton(
          onPressed: onDismiss,
          child: const Text('取消',
              style: TextStyle(fontSize: 15, color: labelGray)),
        ),
        TextButton(
          onPressed: onConfirm,
          child: const Text('确定',
              style: TextStyle(fontSize: 15, color: accentRed)),
        ),
      ],
    );
  }
}
