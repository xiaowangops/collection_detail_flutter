import 'package:flutter/material.dart';

import '../models/detail_content.dart';
import '../models/detail_data.dart';
import '../state/detail_controller.dart';
import '../state/farm_list_controller.dart';
import 'detail_screen.dart';

/// 把某个养殖场和「收集详情」页绑定起来。
///
/// 详情页里的每次修改都会回传给 [FarmListController]，统一持久化到本地。
class FarmDetailPage extends StatefulWidget {
  const FarmDetailPage({
    super.key,
    required this.farmId,
    required this.controller,
  });

  final String farmId;
  final FarmListController controller;

  @override
  State<FarmDetailPage> createState() => _FarmDetailPageState();
}

class _FarmDetailPageState extends State<FarmDetailPage> {
  late DetailController _detailController;

  @override
  void initState() {
    super.initState();
    final farm = widget.controller.findById(widget.farmId);
    _detailController = DetailController(
      initialData: farm?.data ?? DetailContent.defaultData(),
      onChanged: (data) {
        widget.controller.updateFarmData(widget.farmId, data);
      },
    );
  }

  @override
  void dispose() {
    _detailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScreen(controller: _detailController);
  }
}
