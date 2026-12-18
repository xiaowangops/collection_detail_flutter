import 'package:flutter/material.dart';

import '../models/detail_data.dart';
import '../models/detail_models.dart';
import '../theme.dart';
import 'common.dart';
import 'image_blocks.dart';

/// 渲染一个区块
class BlockContent extends StatelessWidget {
  const BlockContent({
    super.key,
    required this.block,
    required this.data,
    required this.onRowClick,
    required this.onPhotoGroupClick,
    required this.onPhotoRemove,
    required this.onSignatureClick,
  });

  final Block block;
  final DetailData data;
  final ValueChanged<InfoRow> onRowClick;
  final ValueChanged<String> onPhotoGroupClick;
  final void Function(String groupKey, String path) onPhotoRemove;
  final ValueChanged<String> onSignatureClick;

  @override
  Widget build(BuildContext context) {
    if (block is InfoRow) {
      final row = block as InfoRow;
      return DetailInfoRow(
        label: row.label,
        value: data.value(row.valueKey),
        type: row.type,
        link: row.link,
        placeholder: row.placeholder,
        onValueClick: () => onRowClick(row),
      );
    }

    if (block is InfoRowDual) {
      final dual = block as InfoRowDual;
      return DetailInfoRowDual(
        label: dual.label,
        value: data.value(dual.valueKey),
        linkValue: data.value(dual.linkKey),
        onValueClick: () => onRowClick(
          InfoRow(
            id: dual.id,
            label: dual.label,
            valueKey: dual.valueKey,
          ),
        ),
        onLinkClick: () => onRowClick(
          InfoRow(
            id: '${dual.id}_link',
            label: dual.linkLabel.isEmpty ? '联系电话' : dual.linkLabel,
            valueKey: dual.linkKey,
            type: ValueType.phone,
            link: true,
          ),
        ),
      );
    }

    if (block is SubTitle) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 2),
        child: Text(
          (block as SubTitle).text,
          style: const TextStyle(fontSize: 15, color: labelGray),
        ),
      );
    }

    if (block is NoticeText) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
        child: Text(
          (block as NoticeText).text,
          style: const TextStyle(fontSize: 14, height: 1.4, color: labelGray),
        ),
      );
    }

    if (block is PhotoBlock) {
      return PhotoBlockContent(
        block: block as PhotoBlock,
        data: data,
        onGroupClick: onPhotoGroupClick,
        onPhotoRemove: onPhotoRemove,
      );
    }

    if (block is SignatureBlock) {
      final signature = block as SignatureBlock;
      return SignatureBlockContent(
        label: signature.label,
        value: data.value(signature.valueKey),
        onTap: () => onSignatureClick(signature.valueKey),
      );
    }

    return const SizedBox.shrink();
  }
}

/// 照片分组：每组一行「名称(数量)」+ 缩略图网格
class PhotoBlockContent extends StatelessWidget {
  const PhotoBlockContent({
    super.key,
    required this.block,
    required this.data,
    required this.onGroupClick,
    required this.onPhotoRemove,
  });

  final PhotoBlock block;
  final DetailData data;
  final ValueChanged<String> onGroupClick;
  final void Function(String groupKey, String path) onPhotoRemove;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(block.label,
              style: const TextStyle(fontSize: 15, color: valueBlack)),
          for (final group in block.groups) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Text.rich(
                  TextSpan(
                    text: '${group.label}(',
                    style: const TextStyle(fontSize: 15, color: labelGray),
                    children: [
                      TextSpan(
                        text: '${data.photoList(group.photoKey).length}',
                        style: const TextStyle(fontSize: 15, color: countBlue),
                      ),
                      const TextSpan(
                        text: '):',
                        style: TextStyle(fontSize: 15, color: labelGray),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () => onGroupClick(group.photoKey),
                  behavior: HitTestBehavior.opaque,
                  child: const SizedBox(
                    width: 20,
                    height: 20,
                    child: Center(
                      child: Text('+',
                          style: TextStyle(
                              fontSize: 17, color: countBlue, height: 1)),
                    ),
                  ),
                ),
              ],
            ),
            _PhotoGrid(
              photos: data.photoList(group.photoKey),
              onRemove: (path) => onPhotoRemove(group.photoKey, path),
            ),
          ],
        ],
      ),
    );
  }
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid({required this.photos, required this.onRemove});

  final List<String> photos;
  final ValueChanged<String> onRemove;

  @override
  Widget build(BuildContext context) {
    final rows = <List<String>>[];
    for (var i = 0; i < photos.length; i += 2) {
      final end = i + 2 > photos.length ? photos.length : i + 2;
      rows.add(photos.sublist(i, end));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                for (final photo in row)
                  GestureDetector(
                    onTap: () => onRemove(photo),
                    child: PhotoThumb(source: photo),
                  ),
                // 补齐空位，保持两列对齐
                for (var i = row.length; i < 2; i++)
                  const SizedBox(width: thumbSize),
                if (row.length == 1) const SizedBox(width: 6),
              ],
            ),
          ),
      ],
    );
  }
}

/// 签名块：标签 + 签名图片
class SignatureBlockContent extends StatelessWidget {
  const SignatureBlockContent({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(fontSize: 15, color: labelGray)),
          const SizedBox(height: 4),
          if (value.trim().isEmpty)
            GestureDetector(
              onTap: onTap,
              child: Container(
                height: 96,
                width: 150,
                color: const Color(0xFFF7F7F7),
                alignment: Alignment.center,
                child: const Text('点击签名',
                    style: TextStyle(fontSize: 13, color: labelGray)),
              ),
            )
          else
            GestureDetector(
              onTap: onTap,
              child: SignatureImage(source: value),
            ),
        ],
      ),
    );
  }
}

