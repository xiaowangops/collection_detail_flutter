import 'package:flutter/material.dart';

import '../models/detail_content.dart';
import '../models/detail_data.dart';
import '../models/detail_models.dart';
import '../theme.dart';
import 'common.dart';

/// 顶部养殖场信息区：名称 + 三个标记 + 电话 + 地址
class FarmHeader extends StatelessWidget {
  const FarmHeader({
    super.key,
    required this.data,
    required this.onEditRow,
    required this.onCall,
  });

  final DetailData data;
  final ValueChanged<InfoRow> onEditRow;
  final ValueChanged<String> onCall;

  InfoRow _rowFor(String key) =>
      DetailContent.farmRows.firstWhere((r) => r.valueKey == key);

  @override
  Widget build(BuildContext context) {
    final name = data.value(DetailContent.keyFarmName);
    final contact = data.value(DetailContent.keyFarmContact);
    final phone = data.value(DetailContent.keyFarmPhone);

    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 第一行：名称 + 三个标记
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        onEditRow(_rowFor(DetailContent.keyFarmName)),
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: valueBlack,
                      ),
                    ),
                  ),
                ),
                HeaderChip(
                  text: data.value(DetailContent.keyTagGuarantee),
                  style: ChipStyle.filled,
                  onTap: () =>
                      onEditRow(_rowFor(DetailContent.keyTagGuarantee)),
                ),
                const SizedBox(width: 3),
                HeaderChip(
                  text: data.value(DetailContent.keyTagGuaranteeSecond),
                  style: ChipStyle.filled,
                  onTap: () => onEditRow(
                      _rowFor(DetailContent.keyTagGuaranteeSecond)),
                ),
                const SizedBox(width: 6),
                HeaderChip(
                  text: data.value(DetailContent.keyTagReportCount),
                  style: ChipStyle.red,
                  onTap: () =>
                      onEditRow(_rowFor(DetailContent.keyTagReportCount)),
                ),
                const SizedBox(width: 6),
                HeaderChip(
                  text: data.value(DetailContent.keyTagReceiveCount),
                  style: ChipStyle.green,
                  onTap: () =>
                      onEditRow(_rowFor(DetailContent.keyTagReceiveCount)),
                ),
              ],
            ),
          ),
          // 第二行：联系人 + 电话
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () =>
                        onEditRow(_rowFor(DetailContent.keyFarmContact)),
                    child: Text(
                      contact,
                      style: const TextStyle(fontSize: 16, color: valueBlack),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => onCall(phone),
                  child: Text(
                    phone,
                    style: const TextStyle(
                      fontSize: 16,
                      color: linkTeal,
                      decoration: TextDecoration.underline,
                      decorationColor: linkTeal,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 第三行：地址
          GestureDetector(
            onTap: () => onEditRow(_rowFor(DetailContent.keyFarmAddress)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Text(
                data.value(DetailContent.keyFarmAddress),
                style: const TextStyle(fontSize: 16, color: valueBlack),
              ),
            ),
          ),
          // 灰色分隔条
          Container(height: 10, color: bandGray),
        ],
      ),
    );
  }
}
