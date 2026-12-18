import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/detail_content.dart';
import '../models/detail_data.dart';
import '../models/detail_models.dart';
import '../theme.dart';

/// 批量填写表单：一次填完全部可编辑字段。
class BatchEditSheet extends StatefulWidget {
  const BatchEditSheet({
    super.key,
    required this.data,
    required this.onDismiss,
    required this.onSave,
  });

  final DetailData data;
  final VoidCallback onDismiss;
  final ValueChanged<Map<String, String>> onSave;

  @override
  State<BatchEditSheet> createState() => _BatchEditSheetState();
}

class _BatchEditSheetState extends State<BatchEditSheet> {
  final Map<String, TextEditingController> _controllers = {};

  /// 收集人：姓名与电话是两个独立字段，在页面上同一行显示
  List<InfoRow> get _collectorFields => [
        InfoRow(
          id: 'r_collector',
          label: '收集人：',
          valueKey: DetailContent.keyCollector,
        ),
        InfoRow(
          id: 'r_collector_phone',
          label: '收集人电话：',
          valueKey: DetailContent.keyCollectorPhone,
          type: ValueType.phone,
          link: true,
        ),
      ];

  List<InfoRow> get _rows => [
        ...DetailContent.farmRows,
        ...DetailContent.editableRows,
        ...DetailContent.detailRows,
        ...DetailContent.tailRows,
        ..._collectorFields,
        ...DetailContent.auditRows,
      ];

  @override
  void initState() {
    super.initState();
    for (final row in _rows) {
      _controllers[row.valueKey] =
          TextEditingController(text: widget.data.value(row.valueKey));
    }
  }

  @override
  void dispose() {
    _controllers.forEach((_, c) => c.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        title: const Text('批量填写表单',
            style: TextStyle(fontSize: 17, color: valueBlack)),
        titleTextStyle: const TextStyle(fontSize: 17, color: valueBlack),
        actions: [
          TextButton(
            onPressed: widget.onDismiss,
            child: const Text('取消',
                style: TextStyle(fontSize: 15, color: labelGray)),
          ),
        ],
      ),
      body: Column(
        children: [
          const ThinDivider(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                _groupTitle('养殖场信息', DetailContent.farmRows.length),
                ...DetailContent.farmRows.map(_field),
                _groupTitle('收集详情', DetailContent.editableRows.length +
                    DetailContent.detailRows.length +
                    DetailContent.tailRows.length +
                    2),
                ...DetailContent.editableRows.map(_field),
                ...DetailContent.detailRows.map(_field),
                ..._collectorFields.map(_field),
                ...DetailContent.tailRows.map(_field),
                _groupTitle('审核信息', DetailContent.auditRows.length),
                ...DetailContent.auditRows.map(_field),
                const SizedBox(height: 16),
              ],
            ),
          ),
          const ThinDivider(),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: SafeArea(
              top: false,
              child: SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentRed,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  child: const Text('保存全部',
                      style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _save() {
    final values = <String, String>{};
    _controllers.forEach((key, controller) {
      values[key] = controller.text;
    });
    widget.onSave(values);
  }

  Widget _groupTitle(String text, int count) {
    return Container(
      width: double.infinity,
      color: bandGray,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Text('$text（$count 项）',
          style: const TextStyle(fontSize: 14, color: labelGray)),
    );
  }

  Widget _field(InfoRow row) {
    final controller = _controllers[row.valueKey]!;
    final label = row.label.endsWith('：')
        ? row.label.substring(0, row.label.length - 1)
        : row.label;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: TextField(
        controller: controller,
        maxLines: row.type == ValueType.longText ? 3 : 1,
        keyboardType:
            row.type == ValueType.number ? TextInputType.number : TextInputType.text,
        inputFormatters: row.type == ValueType.number
            ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))]
            : null,
        style: const TextStyle(fontSize: 15, color: valueBlack),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 13, color: labelGray),
          floatingLabelStyle: const TextStyle(fontSize: 13, color: accentRed),
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFD5D5D5)),
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: accentRed),
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
        ),
      ),
    );
  }
}

/// 细分隔线
class ThinDivider extends StatelessWidget {
  const ThinDivider({super.key, this.color = hairLineGray});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: color);
  }
}
