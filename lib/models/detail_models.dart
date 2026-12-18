/// 可编辑值的类型，决定编辑弹窗的交互方式
enum ValueType {
  /// 普通单行文本
  text,

  /// 数字
  number,

  /// 多行文本
  longText,

  /// 号码（青色下划线，点击可拨号）
  phone,

  /// 日期 + 时间
  dateTime,
}

/// 一行「标签 : 值」，值为空时显示占位符
class InfoRow extends Block {
  const InfoRow({
    required this.id,
    required this.label,
    required this.valueKey,
    this.type = ValueType.text,
    this.link = false,
    this.placeholder = '',
  });

  final String id;
  final String label;
  final String valueKey;
  final ValueType type;
  final bool link;
  final String placeholder;
}

/// 一行显示两个值：主值在左、链接值靠右对齐。
/// 例如「收集人：祝文平                    18973509892」
class InfoRowDual extends Block {
  const InfoRowDual({
    required this.id,
    required this.label,
    required this.valueKey,
    required this.linkKey,
    this.linkLabel = '',
  });

  final String id;
  final String label;

  /// 主值的键（如收集人姓名）
  final String valueKey;

  /// 右侧链接值的键（如收集人电话）
  final String linkKey;

  /// 右侧链接在编辑弹窗里的标题
  final String linkLabel;
}

/// 小标题，例如「明细↓」
class SubTitle extends Block {
  const SubTitle(this.text);
  final String text;
}

/// 说明文字，例如监管照片提示
class NoticeText extends Block {
  const NoticeText(this.text);
  final String text;
}

/// 照片分组，例如死畜照片下的小于50cm / 大于50cm / 其它
class PhotoGroup {
  const PhotoGroup(this.label, this.photoKey);
  final String label;
  final String photoKey;
}

/// 照片块
class PhotoBlock extends Block {
  const PhotoBlock({required this.label, required this.groups});
  final String label;
  final List<PhotoGroup> groups;
}

/// 签名块：显示签名图片，点击可重新签名
class SignatureBlock extends Block {
  const SignatureBlock({required this.label, required this.valueKey});
  final String label;
  final String valueKey;
}

/// 页面区块的抽象
sealed class Block {
  const Block();
}

/// 可展开/收起的分组
class DetailSection {
  const DetailSection({
    required this.id,
    required this.title,
    required this.expandedByDefault,
    required this.blocks,
  });

  final String id;
  final String title;
  final bool expandedByDefault;
  final List<Block> blocks;
}
