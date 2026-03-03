import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/article.dart';

class DetailScreen extends StatelessWidget {
  final Article article;
  final String formattedDate;

  const DetailScreen({
    super.key,
    required this.article,
    required this.formattedDate,
  });

  String _cleanContent(String raw) {
    // NewsAPI cắt content tại [+N chars] — bỏ phần đó đi
    final idx = raw.indexOf('[+');
    return idx != -1 ? raw.substring(0, idx).trim() : raw.trim();
  }

  Future<void> _openUrl(BuildContext context) async {
    if (article.url == null || article.url!.isEmpty) return;
    final uri = Uri.parse(article.url!);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Không thể mở đường link bài viết.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final hasImage =
        article.urlToImage != null && article.urlToImage!.isNotEmpty;
    final hasContent =
        article.content != null && article.content!.isNotEmpty;
    final hasDescription =
        article.description != null && article.description!.isNotEmpty;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ── Collapsible AppBar với ảnh ──────────────────────────────────────
          SliverAppBar(
            expandedHeight: hasImage ? 240 : 0,
            pinned: true,
            backgroundColor: colorScheme.inversePrimary,
            flexibleSpace: hasImage
                ? FlexibleSpaceBar(
                    background: Hero(
                      tag: article.urlToImage!,
                      child: Image.network(
                        article.urlToImage!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          child: const Icon(
                            Icons.image_not_supported_outlined,
                            size: 64,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  )
                : null,
          ),

          // ── Nội dung chi tiết ───────────────────────────────────────────────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nguồn + ngày
                  Row(
                    children: [
                      Icon(
                        Icons.newspaper_rounded,
                        size: 14,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          article.sourceName,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: Colors.grey.shade500,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        formattedDate,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Tiêu đề
                  Text(
                    article.title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                  ),

                  const SizedBox(height: 14),
                  Divider(color: Colors.grey.shade300),
                  const SizedBox(height: 14),

                  // Mô tả
                  if (hasDescription) ...[
                    Text(
                      article.description!,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: colorScheme.onSurface.withAlpha(200),
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Nội dung
                  if (hasContent) ...[
                    Text(
                      _cleanContent(article.content!),
                      style: TextStyle(
                        fontSize: 14,
                        color: colorScheme.onSurface.withAlpha(180),
                        height: 1.7,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '(Nội dung bị giới hạn bởi NewsAPI — nhấn nút bên dưới để đọc toàn bộ)',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade400,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Nút đọc bài gốc
                  if (article.url != null && article.url!.isNotEmpty)
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () => _openUrl(context),
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('Đọc bài gốc'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
