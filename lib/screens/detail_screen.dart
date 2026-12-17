import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/detail_content.dart';
import '../models/detail_models.dart';
import '../state/detail_controller.dart';
import '../theme.dart';
import '../widgets/batch_edit_sheet.dart';
import '../widgets/bottom_action_bar.dart';
import '../widgets/common.dart';
import '../widgets/date_time_dialog.dart';
import '../widgets/detail_blocks.dart';
import '../widgets/edit_dialogs.dart';
import '../widgets/extra_dialogs.dart';
import '../widgets/farm_header.dart';
import '../widgets/signature_pad.dart';
import '../widgets/top_bar.dart';

/// 收集详情页（某个养殖场）
class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.controller,
    this.onBackToList,
  });

  /// 详情页的状态控制器
  final DetailController controller;

  /// 返回列表页的回调（可选）
  final VoidCallback? onBackToList;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final ImagePicker _picker = ImagePicker();

  DetailController get _controller => widget.controller;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(message, style: const TextStyle(fontSize: 14)),
        duration: const Duration(seconds: 2),
      ));
  }

  // ---------- 交互 ----------

  Future<void> _pickPhotos(String groupKey) async {
    if (kIsWeb) {
      _toast('Web 预览不支持相册选图');
      return;
    }
    try {
      final files = await _picker.pickMultiImage(limit: 9);
      if (files.isEmpty) return;
      await _controller.addPhotos(groupKey, files.map((f) => f.path).toList());
    } catch (_) {
      _toast('无法打开相册');
    }
  }

  Future<void> _call(String number) async {
    if (number.trim().isEmpty) return;
    if (kIsWeb) {
      _toast('Web 预览不支持拨号');
      return;
    }
    final uri = Uri(scheme: 'tel', path: number.trim());
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        _toast('无法调起拨号');
      }
    } catch (_) {
      _toast('无法调起拨号');
    }
  }

  /// 打开行编辑弹窗
  void _openRowEditor(InfoRow row) {
    final key = row.valueKey;
    if (row.type == ValueType.dateTime) {
      showDialog<void>(
        context: context,
        builder: (dialogContext) => DateTimeDialog(
          title: _trimColon(row.label),
          initialValue: _controller.data.value(key),
          onDismiss: () => Navigator.pop(dialogContext),
          onConfirm: (value) {
            _controller.updateValue(key, value);
            Navigator.pop(dialogContext);
          },
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) => EditTextDialog(
        title: _trimColon(row.label),
        initialValue: _controller.data.value(key),
        valueType: row.type,
        onDismiss: () => Navigator.pop(dialogContext),
        onConfirm: (value) {
          _controller.updateValue(key, value);
          Navigator.pop(dialogContext);
        },
      ),
    );
  }

  /// 签名：相册 or 手写
  Future<void> _openSignature(String key) async {
    final choice = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SignatureOptionsDialog(
        onDismiss: () => Navigator.pop(dialogContext),
        onPickFromGallery: () => Navigator.pop(dialogContext, 'gallery'),
        onHandwrite: () => Navigator.pop(dialogContext, 'handwrite'),
      ),
    );
    if (!mounted || choice == null) return;

    if (choice == 'gallery') {
      if (kIsWeb) {
        _toast('Web 预览不支持相册选图');
        return;
      }
      try {
        final file = await _picker.pickImage(source: ImageSource.gallery);
        if (file == null) return;
        await _controller.setSignatureFromFile(key, file.path);
      } catch (_) {
        _toast('无法打开相册');
      }
      return;
    }

    // 手写
    final bytes = await showDialog<Uint8List>(
      context: context,
      builder: (dialogContext) => SignaturePadDialog(
        title: '手写签名',
        onDismiss: () => Navigator.pop(dialogContext),
        onConfirm: (data) => Navigator.pop(dialogContext, data),
      ),
    );
    if (bytes != null) {
      await _controller.setSignatureBytes(key, bytes);
    }
  }
  /// 删除照片确认
  Future<void> _confirmDeletePhoto(String groupKey, String path) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => ConfirmDialog(
        title: '删除照片',
        message: '确定删除这张照片吗？',
        onDismiss: () => Navigator.pop(dialogContext, false),
        onConfirm: () => Navigator.pop(dialogContext, true),
      ),
    );
    if (ok == true) {
      await _controller.removePhoto(groupKey, path);
    }
  }

  /// 反审核确认
  Future<void> _confirmReAudit() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => ConfirmDialog(
        title: '反审核',
        message: '确认对该收集单发起反审核？本操作仅在本机记录，不会联网。',
        onDismiss: () => Navigator.pop(dialogContext, false),
        onConfirm: () => Navigator.pop(dialogContext, true),
      ),
    );
    if (ok == true) {
      _toast('已提交反审核');
    }
  }

  /// 右上角菜单
  void _showMoreMenu() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _menuItem('批量填写表单', () {
              Navigator.pop(sheetContext);
              _openBatchForm();
            }),
            _menuItem('导出数据 (JSON)', () {
              Navigator.pop(sheetContext);
              _openExport();
            }),
            _menuItem('导入数据 (JSON)', () {
              Navigator.pop(sheetContext);
              _openImport();
            }),
            _menuItem('恢复默认示例数据', () {
              Navigator.pop(sheetContext);
              _controller.resetToDefault();
              _toast('已恢复默认示例数据');
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _menuItem(String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(text,
              style: const TextStyle(fontSize: 15, color: valueBlack)),
        ),
      ),
    );
  }

  void _openBatchForm() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BatchEditSheet(
          data: _controller.data,
          onDismiss: () => Navigator.of(context).pop(),
          onSave: (values) {
            _controller.applyAll(values);
            Navigator.of(context).pop();
            _toast('已保存');
          },
        ),
      ),
    );
  }

  void _openExport() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => JsonTextDialog(
        title: '导出数据 (JSON)',
        text: _controller.exportJson(),
        readOnly: true,
        onDismiss: () => Navigator.pop(dialogContext),
        onConfirm: (_) => Navigator.pop(dialogContext),
      ),
    );
  }

  void _openImport() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => JsonTextDialog(
        title: '导入数据 (JSON)',
        text: '',
        readOnly: false,
        onDismiss: () => Navigator.pop(dialogContext),
        onConfirm: (text) {
          _controller.importJson(text);
          Navigator.pop(dialogContext);
        },
      ),
    );
  }

  String _trimColon(String label) {
    if (label.endsWith('：')) return label.substring(0, label.length - 1);
    if (label.endsWith(':')) return label.substring(0, label.length - 1);
    return label;
  }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final data = _controller.data;
        final expanded = _controller.expandedSections;

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                TopBar(
                  // 标题固定为「收集详情」
                  title: '收集详情',
                  onBack: () {
                    if (widget.onBackToList != null) {
                      widget.onBackToList!();
                    } else {
                      Navigator.of(context).maybePop();
                    }
                  },
                  onMore: _showMoreMenu,
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      FarmHeader(
                        data: data,
                        onEditRow: _openRowEditor,
                        onCall: _call,
                      ),
                      for (final section in DetailContent.sections()) ...[
                        SectionHeader(
                          title: section.title,
                          expanded: expanded.contains(section.id),
                          onTap: () => _controller.toggleSection(section.id),
                        ),
                        if (expanded.contains(section.id))
                          for (final block in section.blocks)
                            BlockContent(
                              block: block,
                              data: data,
                              onRowClick: _openRowEditor,
                              onPhotoGroupClick: _pickPhotos,
                              onPhotoRemove: _confirmDeletePhoto,
                              onSignatureClick: _openSignature,
                            ),
                      ],
                      const SizedBox(height: 8),
                      // 「反审核」按钮在页面内容末尾，随页面一起滚动
                      BottomActionBar(onReAudit: _confirmReAudit),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
