import 'package:flutter/material.dart';

import '../models/farm.dart';
import '../theme.dart';

/// 养殖场列表项
class FarmTile extends StatelessWidget {
  const FarmTile({
    super.key,
    required this.farm,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final Farm farm;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            farm.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                              color: valueBlack,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (farm.reportCount.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          _CountTag(
                            text: '报${farm.reportCount}',
                            color: accentRed,
                          ),
                        ],
                        if (farm.receiveCount.isNotEmpty) ...[
                          const SizedBox(width: 4),
                          _CountTag(
                            text: '收${farm.receiveCount}',
                            color: accentGreen,
                          ),
                        ],
                      ],
                    ),
                    if (farm.contact.isNotEmpty || farm.phone.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (farm.contact.isNotEmpty)
                            Flexible(
                              child: Text(
                                farm.contact,
                                style: const TextStyle(
                                    fontSize: 13, color: valueBlack),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          if (farm.contact.isNotEmpty && farm.phone.isNotEmpty)
                            const SizedBox(width: 10),
                          if (farm.phone.isNotEmpty)
                            Text(
                              farm.phone,
                              style: const TextStyle(
                                  fontSize: 13, color: linkTeal),
                            ),
                        ],
                      ),
                    ],
                    if (farm.address.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        farm.address,
                        style: const TextStyle(fontSize: 13, color: labelGray),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              // 编辑
              _TileIcon(
                icon: Icons.edit_outlined,
                tooltip: '编辑',
                onPressed: onEdit,
              ),
              // 删除
              _TileIcon(
                icon: Icons.delete_outline,
                tooltip: '删除',
                onPressed: onDelete,
              ),
              const Icon(Icons.chevron_right,
                  size: 18, color: Color(0xFFC8C8C8)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 列表项上的小图标按钮
class _TileIcon extends StatelessWidget {
  const _TileIcon({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Icon(icon, size: 19, color: labelGray),
        ),
      ),
    );
  }
}

/// 报/收 数量小标签
class _CountTag extends StatelessWidget {
  const _CountTag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(text, style: TextStyle(fontSize: 12, color: color)),
    );
  }
}
