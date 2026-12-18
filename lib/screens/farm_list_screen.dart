import 'package:flutter/material.dart';

import '../models/farm.dart';
import '../state/farm_list_controller.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/extra_dialogs.dart';
import '../widgets/farm_form_dialog.dart';
import '../widgets/farm_tile.dart';
import 'farm_detail_page.dart';

/// 养殖场列表页（应用首页）
///
/// 点击某个养殖场 -> 进入该养殖场的「收集详情」页
/// 支持新增 / 删除养殖场
class FarmListScreen extends StatefulWidget {
  const FarmListScreen({super.key, required this.controller});

  final FarmListController controller;

  @override
  State<FarmListScreen> createState() => _FarmListScreenState();
}

class _FarmListScreenState extends State<FarmListScreen> {
  late final FarmListController _controller = widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (!mounted) return;
    final message = _controller.toast;
    if (message != null && message.isNotEmpty) {
      _toast(message);
      _controller.consumeToast();
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _addFarm() async {
    final result = await showDialog<FarmFormResult>(
      context: context,
      builder: (dialogContext) => const FarmFormDialog(
        title: '添加养殖场',
        name: '',
        contact: '',
        phone: '',
        address: '',
      ),
    );
    if (result == null || !mounted) return;

    final farm = _controller.addFarm(
      name: result.name,
      contact: result.contact,
      phone: result.phone,
      address: result.address,
    );
    _toast('已添加「${farm.name}」');
  }

  Future<void> _editFarm(Farm farm) async {
    final result = await showDialog<FarmFormResult>(
      context: context,
      builder: (dialogContext) => FarmFormDialog(
        title: '编辑养殖场',
        name: farm.name,
        contact: farm.contact,
        phone: farm.phone,
        address: farm.address,
      ),
    );
    if (result == null || !mounted) return;

    _controller.updateFarmInfo(
      farm.id,
      name: result.name,
      contact: result.contact,
      phone: result.phone,
      address: result.address,
    );
    _toast('已保存');
  }

  Future<void> _deleteFarm(Farm farm) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => ConfirmDialog(
        title: '删除养殖场',
        message: '确定删除「${farm.name}」吗？该养殖场的收集信息也会一并删除。',
        onDismiss: () => Navigator.pop(dialogContext, false),
        onConfirm: () => Navigator.pop(dialogContext, true),
      ),
    );
    if (ok == true) {
      _controller.removeFarm(farm.id);
    }
  }

  void _openFarm(Farm farm) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => FarmDetailPage(
          farmId: farm.id,
          controller: _controller,
        ),
      ),
    );
  }
  // PLACEHOLDER_MORE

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
            _menuItem('导出全部数据 (JSON)', () {
              Navigator.pop(sheetContext);
              _openExport();
            }),
            _menuItem('导入数据 (JSON)', () {
              Navigator.pop(sheetContext);
              _openImport();
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _openExport() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => JsonTextDialog(
        title: '导出全部数据 (JSON)',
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

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final farms = _controller.farms;
        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                Container(
                  color: Colors.white,
                  height: 50,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Text(
                        '养殖场',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w500,
                          color: valueBlack,
                        ),
                      ),
                      Row(
                        children: [
                          const Spacer(),
                          GestureDetector(
                            onTap: _showMoreMenu,
                            behavior: HitTestBehavior.opaque,
                            child: const SizedBox(
                              width: 40,
                              height: 44,
                              child: Center(
                                child: Text('⋯',
                                    style:
                                        TextStyle(fontSize: 18, color: valueBlack)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                        ],
                      ),
                    ],
                  ),
                ),
                const ThinDivider(),
                Expanded(
                  child: farms.isEmpty
                      ? _emptyView()
                      : ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: farms.length,
                          separatorBuilder: (_, __) =>
                              const ThinDivider(color: hairLineGray),
                          itemBuilder: (context, index) {
                            final farm = farms[index];
                            return FarmTile(
                              farm: farm,
                              onTap: () => _openFarm(farm),
                              onEdit: () => _editFarm(farm),
                              onDelete: () => _deleteFarm(farm),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _addFarm,
            backgroundColor: accentRed,
            foregroundColor: Colors.white,
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }

  Widget _emptyView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.inbox_outlined, size: 56, color: Color(0xFFD8D8D8)),
          const SizedBox(height: 12),
          const Text('还没有养殖场',
              style: TextStyle(fontSize: 15, color: labelGray)),
          const SizedBox(height: 4),
          const Text('点击右下角 + 添加',
              style: TextStyle(fontSize: 13, color: labelGray)),
        ],
      ),
    );
  }
}
