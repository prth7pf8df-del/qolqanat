import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../ds/components.dart';
import '../../../ds/tokens.dart';
import '../../../l10n/l10n.dart';

/// Compact row for a specialist suggested by the AI.
class AiProRow extends StatelessWidget {
  const AiProRow({required this.data});
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final c = QColors.light;
    final name = (data['display_name'] ?? context.l10n.roleProvider).toString();
    final rating = double.tryParse('${data['rating_avg'] ?? 0}') ?? 0;
    final count = int.tryParse('${data['reviews_count'] ?? 0}') ?? 0;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: QCard(
        onTap: () => context.push('/provider/${data['id']}'),
        padding: const EdgeInsets.all(10),
        shadow: false,
        color: c.surface50,
        child: Row(
          children: [
            QAvatar(name: name, url: data['avatar']?.toString(), size: 40),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: QType.titleS,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      QRating(rating: rating, count: count),
                      if ('${data['city'] ?? ''}'.isNotEmpty)
                        Flexible(
                          child: Text(
                            ' · ${data['city']}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: QType.caption.copyWith(color: c.inkMuted),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(LucideIcons.chevronRight, size: 18, color: c.inkSubtle),
          ],
        ),
      ),
    );
  }
}

/// A titled list of short points with check marks.
class AiPoints extends StatelessWidget {
  const AiPoints({
    super.key,
    required this.title,
    required this.items,
    this.icon = LucideIcons.check,
  });
  final String title;
  final List<dynamic> items;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    final c = QColors.light;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: QType.titleS),
        const SizedBox(height: 4),
        for (final e in items)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Icon(icon, size: 15, color: c.brand),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('$e', style: QType.body.copyWith(color: c.ink)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
