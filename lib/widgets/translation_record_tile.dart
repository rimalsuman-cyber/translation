import 'package:flutter/material.dart';

import '../models/translation_record.dart';
import '../theme/app_colors.dart';
import 'glass_panel.dart';

class TranslationRecordTile extends StatelessWidget {
  const TranslationRecordTile({
    required this.record,
    required this.onDelete,
    required this.onFavorite,
    required this.onPin,
    super.key,
  });

  final TranslationRecord record;
  final VoidCallback onDelete;
  final VoidCallback onFavorite;
  final VoidCallback onPin;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(
            record.isPinned ? Icons.push_pin_rounded : Icons.history_rounded,
            color: record.isPinned ? AppColors.secondary : AppColors.mutedText,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(record.sourceText, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 5),
                Text(
                  record.translatedText,
                  style: Theme.of(context)
                      .textTheme
                      .bodyLarge
                      ?.copyWith(color: AppColors.accentGreen),
                ),
                const SizedBox(height: 6),
                Text(
                  '${record.sourceLanguageCode} -> ${record.targetLanguageCode}',
                  style: Theme.of(context)
                      .textTheme
                      .labelMedium
                      ?.copyWith(color: AppColors.mutedText),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: record.isFavorite ? 'Unfavorite' : 'Favorite',
            onPressed: onFavorite,
            icon: Icon(
              record.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            ),
          ),
          IconButton(
            tooltip: record.isPinned ? 'Unpin' : 'Pin',
            onPressed: onPin,
            icon: Icon(
              record.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_rounded),
          ),
        ],
      ),
    );
  }
}
