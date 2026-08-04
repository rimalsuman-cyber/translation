import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/translation_record_filter.dart';
import '../../providers/translation_memory_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_screen_scaffold.dart';
import '../../widgets/feature_action_button.dart';
import '../../widgets/glass_panel.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/translation_record_tile.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(translationMemoryViewModelProvider);
    final viewModel = ref.read(translationMemoryViewModelProvider.notifier);
    final records = state.visibleRecords;

    return AppScreenScaffold(
      title: 'History',
      subtitle: 'Recent translations, search, import, and export',
      actions: [
        IconButton.filledTonal(
          tooltip: 'Import',
          onPressed: viewModel.importJson,
          icon: const Icon(Icons.upload_file_rounded),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'Export',
          onPressed: viewModel.exportJson,
          icon: const Icon(Icons.download_rounded),
        ),
      ],
      child: Column(
        children: [
          GlassPanel(
            padding: const EdgeInsets.all(14),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 280,
                  child: TextField(
                    onChanged: viewModel.updateSearch,
                    decoration: const InputDecoration(
                      hintText: 'Search history',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ),
                DropdownButton<TranslationRecordSort>(
                  value: state.sort,
                  underline: const SizedBox.shrink(),
                  items: TranslationRecordSort.values
                      .map(
                        (sort) => DropdownMenuItem(
                          value: sort,
                          child: Text(sort.label),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (sort) {
                    if (sort != null) {
                      viewModel.updateSort(sort);
                    }
                  },
                ),
                DropdownButton<TranslationRecordFilter>(
                  value: state.filter,
                  underline: const SizedBox.shrink(),
                  items: TranslationRecordFilter.values
                      .map(
                        (filter) => DropdownMenuItem(
                          value: filter,
                          child: Text(filter.label),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: (filter) {
                    if (filter != null) {
                      viewModel.updateFilter(filter);
                    }
                  },
                ),
                FeatureActionButton(
                  icon: Icons.clear_rounded,
                  label: 'Clear',
                  onPressed: viewModel.clear,
                ),
              ],
            ),
          ),
          if (state.message != null) ...[
            const SizedBox(height: 10),
            Text(
              state.message!,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.accentGreen),
            ),
          ],
          const SizedBox(height: 16),
          Expanded(
            child: state.isLoading
                ? ListView.separated(
                    itemCount: 5,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (_, __) => const ShimmerLoading(height: 104),
                  )
                : records.isEmpty
                ? Center(
                    child: Text(
                      'No translations yet.',
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(color: AppColors.mutedText),
                    ),
                  )
                : ListView.separated(
                    itemCount: records.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final record = records[index];
                      return TranslationRecordTile(
                        record: record,
                        onDelete: () => viewModel.delete(record.id),
                        onFavorite: () => viewModel.toggleFavorite(record),
                        onPin: () => viewModel.togglePinned(record),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
