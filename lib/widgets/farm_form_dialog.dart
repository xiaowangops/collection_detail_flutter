import 'package:flutter/material.dart';

import '../theme.dart';

/// 养殖场表单结果
class FarmFormResult {
  const FarmFormResult({
    required this.name,
    this.contact = '',
    required this.phone,
    required this.address,
  });

  /// 公司 / 养殖场名称
  final String name;

  /// 联系人（与 [name] 独立）
  final String contact;

  final String phone;
  final String address;
}

/// 添加 / 编辑养殖场弹窗
class FarmFormDialog extends StatefulWidget {
  const FarmFormDialog({
    super.key,
    required this.title,
    required this.name,
    this.contact = '',
    required this.phone,
    required this.address,
  });

  final String title;
  final String name;
  final String contact;
  final String phone;
  final String address;

  @override
  State<FarmFormDialog> createState() => _FarmFormDialogState();
}

class _FarmFormDialogState extends State<FarmFormDialog> {
  late final TextEditingController _name =
      TextEditingController(text: widget.name);
  late final TextEditingController _contact =
      TextEditingController(text: widget.contact);
  late final TextEditingController _phone =
      TextEditingController(text: widget.phone);
  late final TextEditingController _address =
      TextEditingController(text: widget.address);

  @override
  void dispose() {
    _name.dispose();
    _contact.dispose();
    _phone.dispose();
    _address.dispose();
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
        constraints: const BoxConstraints(maxWidth: 320),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(_name, '公司/养殖场名称'),
              const SizedBox(height: 10),
              _field(_contact, '联系人'),
              const SizedBox(height: 10),
              _field(_phone, '联系电话', keyboard: TextInputType.phone),
              const SizedBox(height: 10),
              _field(_address, '养殖场地址'),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消',
              style: TextStyle(fontSize: 15, color: labelGray)),
        ),
        TextButton(
          onPressed: () {
            if (_name.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('请填写公司/养殖场名称')),
              );
              return;
            }
            Navigator.pop(
              context,
              FarmFormResult(
                name: _name.text.trim(),
                contact: _contact.text.trim(),
                phone: _phone.text.trim(),
                address: _address.text.trim(),
              ),
            );
          },
          child: const Text('保存',
              style: TextStyle(fontSize: 15, color: accentRed)),
        ),
      ],
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      style: const TextStyle(fontSize: 15, color: valueBlack),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 13, color: labelGray),
        floatingLabelStyle: const TextStyle(fontSize: 13, color: accentRed),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: Color(0xFFD5D5D5)),
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: accentRed),
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
    );
  }
}
