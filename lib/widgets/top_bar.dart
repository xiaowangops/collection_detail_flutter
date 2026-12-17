import 'package:flutter/material.dart';

import '../theme.dart';

/// 顶部导航栏：左侧返回、居中标题、右侧「⋯ / ✕」胶囊按钮
class TopBar extends StatelessWidget {
  const TopBar({
    super.key,
    required this.onBack,
    required this.onMore,
    this.title = '收集详情',
  });

  final VoidCallback onBack;
  final VoidCallback onMore;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      height: 50,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 100),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: valueBlack,
              ),
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: onBack,
                behavior: HitTestBehavior.opaque,
                child: const SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: Text('‹',
                        style: TextStyle(fontSize: 30, color: valueBlack)),
                  ),
                ),
              ),
              const Spacer(),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F5F6),
                  borderRadius: BorderRadius.circular(18),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: onMore,
                      behavior: HitTestBehavior.opaque,
                      child: const SizedBox(
                        width: 38,
                        height: 38,
                        child: Center(
                          child: Text('⋯',
                              style: TextStyle(fontSize: 18, color: valueBlack)),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: onBack,
                      behavior: HitTestBehavior.opaque,
                      child: const SizedBox(
                        width: 38,
                        height: 38,
                        child: Center(
                          child: Text('✕',
                              style: TextStyle(fontSize: 17, color: valueBlack)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
        ],
      ),
    );
  }
}
